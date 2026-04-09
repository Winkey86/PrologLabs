"""Knowledge base storage with first-argument indexing."""

from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass, field

from .parser import parse_program
from .terms import Atom, Clause, Compound, Number

PredicateKey = tuple[str, int]


@dataclass
class KnowledgeBase:
    """Mutable clause storage used by the resolver."""

    clauses: list[Clause] = field(default_factory=list)

    def __post_init__(self) -> None:
        self._index: dict[PredicateKey, dict[str, list[int]]] = defaultdict(
            lambda: defaultdict(list)
        )
        self.rebuild_index()

    def rebuild_index(self) -> None:
        """Recreates first-argument index from clauses list."""

        self._index = defaultdict(lambda: defaultdict(list))
        for idx, clause in enumerate(self.clauses):
            key = (clause.head.functor, len(clause.head.args))
            arg_key = self._first_arg_key(clause.head)
            self._index[key][arg_key].append(idx)

    def add_clause(self, clause: Clause) -> None:
        """Adds a clause and updates the index."""

        self.clauses.append(clause)
        idx = len(self.clauses) - 1
        key = (clause.head.functor, len(clause.head.args))
        arg_key = self._first_arg_key(clause.head)
        self._index[key][arg_key].append(idx)

    def retract_first(self, pattern: Compound) -> bool:
        """Removes the first clause with same functor/arity and exact first-arg key candidate."""

        candidates = self.fetch_candidates(pattern)
        if not candidates:
            return False
        remove_idx = candidates[0]
        del self.clauses[remove_idx]
        self.rebuild_index()
        return True

    def remove_clause_index(self, idx: int) -> None:
        """Removes clause by index and rebuilds index."""

        del self.clauses[idx]
        self.rebuild_index()

    def fetch_candidates(self, goal: Compound) -> list[int]:
        """Returns likely matching clause indices by functor/arity and first-arg key."""

        key = (goal.functor, len(goal.args))
        if key not in self._index:
            return []
        by_first = self._index[key]
        specific = self._first_arg_key(goal)
        if specific == "*":
            idxs = [idx for bucket in by_first.values() for idx in bucket]
        else:
            idxs = list(by_first.get("*", []))
            idxs.extend(by_first.get(specific, []))
        return sorted(set(idxs))

    @classmethod
    def from_text(cls, text: str) -> "KnowledgeBase":
        """Builds KB from Prolog source text."""

        return cls(clauses=parse_program(text))

    @classmethod
    def from_file(cls, path: str) -> "KnowledgeBase":
        """Builds KB from file path."""

        with open(path, "r", encoding="utf-8") as fh:
            return cls.from_text(fh.read())

    @staticmethod
    def _first_arg_key(term: Compound) -> str:
        if not term.args:
            return "*"
        first = term.args[0]
        if isinstance(first, Atom):
            return f"a:{first.name}"
        if isinstance(first, Number):
            return f"n:{first.value}"
        return "*"
