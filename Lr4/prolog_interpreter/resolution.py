"""SLD resolution with DFS backtracking, cut and NAF support."""

from __future__ import annotations

import itertools
from dataclasses import dataclass
from typing import Iterator

from .builtins import is_builtin_goal, solve_builtin
from .knowledge_base import KnowledgeBase
from .parser import ParsedQuery, parse_query
from .terms import Atom, Compound, Term, VarFactory, clone_clause, term_to_str
from .unification import Substitution, apply_substitution, unify


@dataclass
class ResolutionStats:
    """Runtime counters for diagnostics/tracing."""

    unifications: int = 0
    resolution_steps: int = 0
    max_depth: int = 0


@dataclass
class QueryResult:
    """Single query solution with user-level bindings."""

    bindings: dict[str, Term]


class CutSignal(Exception):
    """Internal control signal for cut scope pruning."""

    def __init__(self, target_call_id: int | None) -> None:
        super().__init__("cut")
        self.target_call_id = target_call_id


class Resolver:
    """Executes Prolog goals over a knowledge base."""

    def __init__(
        self,
        kb: KnowledgeBase,
        trace: bool = False,
        occur_check: bool = False,
        enable_unify_memo: bool = True,
    ) -> None:
        self.kb = kb
        self.trace = trace
        self.occur_check = occur_check
        self.enable_unify_memo = enable_unify_memo
        self.stats = ResolutionStats()
        self.var_factory = VarFactory(start=100000)
        self._call_id_counter = itertools.count(1)
        self._memo: dict[tuple[str, str], bool] = {}

    def reset_stats(self) -> None:
        """Resets statistics and memo cache."""

        self.stats = ResolutionStats()
        self._memo = {}

    def solve_query_text(
        self, query_text: str, max_solutions: int | None = None
    ) -> list[QueryResult]:
        """Parses and solves a query string."""

        parsed = parse_query(query_text)
        return list(self.solve_parsed_query(parsed, max_solutions=max_solutions))

    def solve_parsed_query(
        self, parsed: ParsedQuery, max_solutions: int | None = None
    ) -> Iterator[QueryResult]:
        """Solves an already parsed query."""

        count = 0
        try:
            for subst in self._prove(list(parsed.goals), {}, depth=0, frame_call_id=None):
                bindings: dict[str, Term] = {}
                for name, var in parsed.variables.items():
                    value = apply_substitution(var, subst)
                    bindings[name] = value
                yield QueryResult(bindings=bindings)
                count += 1
                if max_solutions is not None and count >= max_solutions:
                    return
        except CutSignal:
            return

    def _prove(
        self,
        goals: list[Term],
        subst: Substitution,
        depth: int,
        frame_call_id: int | None,
    ) -> Iterator[Substitution]:
        self.stats.max_depth = max(self.stats.max_depth, depth)
        if not goals:
            yield subst
            return

        first, rest = goals[0], goals[1:]

        if isinstance(first, Atom) and first.name == "!":
            if self.trace:
                self._trace_line(depth, "CUT", first, subst)
            try:
                yield from self._prove(rest, subst, depth + 1, frame_call_id)
            except CutSignal:
                raise
            raise CutSignal(frame_call_id)

        for subst_after_first in self._prove_goal(first, subst, depth):
            try:
                yield from self._prove(rest, subst_after_first, depth + 1, frame_call_id)
            except CutSignal as signal:
                raise signal

    def _prove_goal(self, goal: Term, subst: Substitution, depth: int) -> Iterator[Substitution]:
        self.stats.resolution_steps += 1
        goal_eval = apply_substitution(goal, subst)

        if self.trace:
            self._trace_line(depth, "CALL", goal_eval, subst)

        if is_builtin_goal(goal_eval):
            yielded = False
            for result in solve_builtin(self, goal_eval, subst, depth, frame_call_id=None):
                yielded = True
                if self.trace:
                    self._trace_line(depth, "EXIT", goal_eval, result)
                yield result
            if not yielded and self.trace:
                self._trace_line(depth, "FAIL", goal_eval, subst)
            return

        if isinstance(goal_eval, Atom):
            callable_goal = Compound(goal_eval.name, ())
        elif isinstance(goal_eval, Compound):
            callable_goal = goal_eval
        else:
            if self.trace:
                self._trace_line(depth, "FAIL", goal_eval, subst)
            return

        call_id = next(self._call_id_counter)
        any_solution = False
        for idx in self.kb.fetch_candidates(callable_goal):
            clause = clone_clause(self.kb.clauses[idx], self.var_factory)
            maybe_subst = self._unify_with_cache(callable_goal, clause.head, subst)
            self.stats.unifications += 1
            if maybe_subst is None:
                continue
            try:
                for result in self._prove(
                    list(clause.body), maybe_subst, depth + 1, frame_call_id=call_id
                ):
                    any_solution = True
                    if self.trace:
                        self._trace_line(depth, "EXIT", callable_goal, result)
                    yield result
            except CutSignal as signal:
                if signal.target_call_id == call_id:
                    return
                raise signal

        if not any_solution and self.trace:
            self._trace_line(depth, "FAIL", callable_goal, subst)

    def _unify_with_cache(
        self, left: Term, right: Term, subst: Substitution
    ) -> Substitution | None:
        if not self.enable_unify_memo:
            return unify(left, right, subst, occur_check=self.occur_check)
        left_ground = apply_substitution(left, subst)
        right_ground = apply_substitution(right, subst)
        if contains_variable(left_ground) or contains_variable(right_ground):
            return unify(left, right, subst, occur_check=self.occur_check)
        memo_key = (term_to_str(left_ground), term_to_str(right_ground))
        cached = self._memo.get(memo_key)
        if cached is False:
            return None
        merged = unify(left, right, subst, occur_check=self.occur_check)
        self._memo[memo_key] = merged is not None
        return merged

    def _trace_line(self, depth: int, phase: str, goal: Term, subst: Substitution) -> None:
        indent = "  " * depth
        print(f"{indent}{phase}: {term_to_str(goal)} | subst={format_subst(subst)}")


def format_subst(subst: Substitution) -> str:
    """Formats substitution map for debug output."""

    if not subst:
        return "{}"
    chunks = [
        f"{v.name}_{v.vid}={term_to_str(apply_substitution(t, subst))}" for v, t in subst.items()
    ]
    return "{ " + ", ".join(chunks) + " }"


def contains_variable(term: Term) -> bool:
    """Checks whether term has variables."""

    if term.__class__.__name__ == "Variable":
        return True
    if isinstance(term, Compound):
        return any(contains_variable(arg) for arg in term.args)
    return False
