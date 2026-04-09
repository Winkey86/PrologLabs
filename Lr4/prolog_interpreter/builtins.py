"""Built-in predicates for the mini Prolog interpreter."""

from __future__ import annotations

from typing import TYPE_CHECKING, Iterator

from .terms import Atom, Clause, Compound, EMPTY_LIST, Number, Term, Variable, build_list, iter_list
from .unification import Substitution, apply_substitution, unify

if TYPE_CHECKING:
    from .resolution import Resolver


COMPARATORS = {"<", ">", "=<", ">=", "=:=", "=\\="}


def is_builtin_goal(goal: Term) -> bool:
    """Returns True if term is supported by builtins."""

    if isinstance(goal, Atom):
        return goal.name in {"true", "fail"}
    if isinstance(goal, Compound):
        if goal.functor in {
            "=",
            "\\=",
            "is",
            "append",
            "member",
            "length",
            "assert",
            "retract",
            "\\+",
        }:
            return True
        return goal.functor in COMPARATORS
    return False


def solve_builtin(
    resolver: "Resolver",
    goal: Term,
    subst: Substitution,
    depth: int,
    frame_call_id: int | None,
) -> Iterator[Substitution]:
    """Executes a builtin goal and yields resulting substitutions."""

    if isinstance(goal, Atom):
        if goal.name == "true":
            yield subst
        return

    assert isinstance(goal, Compound)
    fn = goal.functor
    args = goal.args

    if fn == "=" and len(args) == 2:
        resolver.stats.unifications += 1
        merged = unify(args[0], args[1], subst, occur_check=resolver.occur_check)
        if merged is not None:
            yield merged
        return

    if fn == "\\=" and len(args) == 2:
        resolver.stats.unifications += 1
        merged = unify(args[0], args[1], subst, occur_check=resolver.occur_check)
        if merged is None:
            yield subst
        return

    if fn == "is" and len(args) == 2:
        value = eval_arith(args[1], subst)
        resolver.stats.unifications += 1
        merged = unify(args[0], Number(value), subst, occur_check=resolver.occur_check)
        if merged is not None:
            yield merged
        return

    if fn in COMPARATORS and len(args) == 2:
        left = eval_arith(args[0], subst)
        right = eval_arith(args[1], subst)
        if compare_values(fn, left, right):
            yield subst
        return

    if fn == "\\+" and len(args) == 1:
        inner = args[0]
        found = False
        for _ in resolver._prove([inner], dict(subst), depth + 1, frame_call_id):
            found = True
            break
        if not found:
            yield subst
        return

    if fn == "append" and len(args) == 3:
        yield from builtin_append(resolver, args[0], args[1], args[2], subst)
        return

    if fn == "member" and len(args) == 2:
        yield from builtin_member(resolver, args[0], args[1], subst)
        return

    if fn == "length" and len(args) == 2:
        yield from builtin_length(resolver, args[0], args[1], subst)
        return

    if fn == "assert" and len(args) == 1:
        clause = term_to_clause(args[0])
        resolver.kb.add_clause(clause)
        yield subst
        return

    if fn == "retract" and len(args) == 1:
        pattern = apply_substitution(args[0], subst)
        if not isinstance(pattern, Compound):
            return
        if retract_matching_clause(resolver, pattern):
            yield subst
        return

    return


def eval_arith(term: Term, subst: Substitution) -> int | float:
    """Evaluates arithmetic expression for `is/2` and numeric comparisons."""

    term = apply_substitution(term, subst)
    if isinstance(term, Number):
        return term.value
    if isinstance(term, Variable):
        raise ValueError(f"Unbound variable in arithmetic expression: {term.name}")
    if isinstance(term, Atom):
        raise ValueError(f"Invalid arithmetic atom: {term.name}")
    if term.functor == "neg" and len(term.args) == 1:
        return -eval_arith(term.args[0], subst)
    if len(term.args) != 2:
        raise ValueError(f"Unsupported arithmetic term: {term.functor}/{len(term.args)}")
    left = eval_arith(term.args[0], subst)
    right = eval_arith(term.args[1], subst)
    if term.functor == "+":
        return left + right
    if term.functor == "-":
        return left - right
    if term.functor == "*":
        return left * right
    if term.functor == "/":
        return left / right
    if term.functor == "mod":
        return int(left) % int(right)
    raise ValueError(f"Unsupported arithmetic operator: {term.functor}")


def compare_values(op: str, left: int | float, right: int | float) -> bool:
    """Compares arithmetic values according to Prolog operators."""

    if op == "<":
        return left < right
    if op == ">":
        return left > right
    if op == "=<":
        return left <= right
    if op == ">=":
        return left >= right
    if op == "=:=":
        return left == right
    if op == "=\\=":
        return left != right
    return False


def builtin_append(
    resolver: "Resolver", list_a: Term, list_b: Term, list_c: Term, subst: Substitution
) -> Iterator[Substitution]:
    """Relational append/3 with common generation modes."""

    a = apply_substitution(list_a, subst)
    b = apply_substitution(list_b, subst)
    c = apply_substitution(list_c, subst)

    if is_proper_list(a):
        merged = append_term(a, b)
        resolver.stats.unifications += 1
        result = unify(c, merged, subst, occur_check=resolver.occur_check)
        if result is not None:
            yield result
        return

    if is_proper_list(c):
        values = list(iter_list(c))
        for i in range(len(values) + 1):
            left = build_list(values[:i])
            right = build_list(values[i:])
            resolver.stats.unifications += 1
            sub1 = unify(a, left, subst, occur_check=resolver.occur_check)
            if sub1 is None:
                continue
            resolver.stats.unifications += 1
            sub2 = unify(b, right, sub1, occur_check=resolver.occur_check)
            if sub2 is not None:
                yield sub2
        return

    return


def builtin_member(
    resolver: "Resolver", item: Term, source: Term, subst: Substitution
) -> Iterator[Substitution]:
    """Relational member/2 for proper lists."""

    source_resolved = apply_substitution(source, subst)
    if not is_proper_list(source_resolved):
        return
    for element in iter_list(source_resolved):
        resolver.stats.unifications += 1
        merged = unify(item, element, subst, occur_check=resolver.occur_check)
        if merged is not None:
            yield merged


def builtin_length(
    resolver: "Resolver", source: Term, length_term: Term, subst: Substitution
) -> Iterator[Substitution]:
    """Relational length/2 for proper lists and generation by integer length."""

    source_resolved = apply_substitution(source, subst)
    length_resolved = apply_substitution(length_term, subst)

    if is_proper_list(source_resolved):
        n = len(list(iter_list(source_resolved)))
        resolver.stats.unifications += 1
        merged = unify(length_term, Number(n), subst, occur_check=resolver.occur_check)
        if merged is not None:
            yield merged
        return

    if isinstance(length_resolved, Number) and int(length_resolved.value) == length_resolved.value:
        n = int(length_resolved.value)
        if n < 0:
            return
        vars_list = [resolver.var_factory.fresh("_") for _ in range(n)]
        candidate = build_list(vars_list)
        resolver.stats.unifications += 1
        merged = unify(source, candidate, subst, occur_check=resolver.occur_check)
        if merged is not None:
            yield merged


def term_to_clause(term: Term) -> Clause:
    """Converts runtime term to a fact clause."""

    if not isinstance(term, Compound):
        raise ValueError("assert/1 currently supports only fact terms")
    return Clause(head=term, body=())


def retract_matching_clause(resolver: "Resolver", pattern: Compound) -> bool:
    """Retracts first clause whose head unifies with pattern."""

    candidate_idxs = resolver.kb.fetch_candidates(pattern)
    for idx in candidate_idxs:
        clause = resolver.kb.clauses[idx]
        resolver.stats.unifications += 1
        if unify(pattern, clause.head, {}, occur_check=resolver.occur_check) is not None:
            resolver.kb.remove_clause_index(idx)
            return True
    return False


def append_term(left_list: Term, tail: Term) -> Term:
    """Appends tail term to a proper list term."""

    if left_list == EMPTY_LIST:
        return tail
    assert isinstance(left_list, Compound) and left_list.functor == "." and len(left_list.args) == 2
    head, rest = left_list.args
    return Compound(".", (head, append_term(rest, tail)))


def is_proper_list(term: Term) -> bool:
    """Returns True for [] and nested '.' terms ending with []."""

    if term == EMPTY_LIST:
        return True
    if isinstance(term, Compound) and term.functor == "." and len(term.args) == 2:
        return is_proper_list(term.args[1])
    return False
