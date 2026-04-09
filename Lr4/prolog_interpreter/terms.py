"""Core term model for a mini Prolog interpreter."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Iterator, Sequence


@dataclass(frozen=True)
class Atom:
    """Represents a Prolog atom."""

    name: str


@dataclass(frozen=True)
class Number:
    """Represents an integer or floating-point number."""

    value: float | int


@dataclass(frozen=True)
class Variable:
    """Represents a logic variable identified by a unique id."""

    name: str
    vid: int


@dataclass(frozen=True)
class Compound:
    """Represents a compound Prolog term: functor(args...)."""

    functor: str
    args: tuple[Term, ...]


Term = Atom | Number | Variable | Compound


@dataclass(frozen=True)
class Clause:
    """Represents a Prolog clause (fact or rule)."""

    head: Compound
    body: tuple[Term, ...]


EMPTY_LIST = Atom("[]")


class VarFactory:
    """Generates unique variables while preserving same-name sharing in a scope."""

    def __init__(self, start: int = 0) -> None:
        self._next_id = start
        self._scope: dict[str, Variable] = {}

    def reset_scope(self) -> None:
        self._scope = {}

    def fresh(self, name: str) -> Variable:
        var = Variable(name=name, vid=self._next_id)
        self._next_id += 1
        return var

    def variable(self, name: str) -> Variable:
        if name == "_":
            return self.fresh(name)
        found = self._scope.get(name)
        if found is not None:
            return found
        var = self.fresh(name)
        self._scope[name] = var
        return var


def is_list(term: Term) -> bool:
    """Returns True when the term has list encoding [] or .(H, T)."""

    if term == EMPTY_LIST:
        return True
    if isinstance(term, Compound) and term.functor == "." and len(term.args) == 2:
        return is_list(term.args[1])
    return False


def build_list(items: Sequence[Term], tail: Term = EMPTY_LIST) -> Term:
    """Build list notation as nested .(Head, Tail)."""

    current: Term = tail
    for item in reversed(items):
        current = Compound(".", (item, current))
    return current


def iter_list(term: Term) -> Iterator[Term]:
    """Iterates over proper list elements."""

    current = term
    while isinstance(current, Compound) and current.functor == "." and len(current.args) == 2:
        head, current = current.args
        yield head
    if current != EMPTY_LIST:
        raise ValueError("Improper list")


def term_to_str(term: Term) -> str:
    """Formats a term in Prolog-like syntax."""

    if isinstance(term, Atom):
        return term.name
    if isinstance(term, Number):
        value = term.value
        if isinstance(value, float) and value.is_integer():
            return str(int(value))
        return str(value)
    if isinstance(term, Variable):
        return term.name
    if term.functor == "." and len(term.args) == 2:
        return _list_to_str(term)
    if term.functor == "\\+" and len(term.args) == 1:
        return f"\\+ {term_to_str(term.args[0])}"
    if (
        term.functor in {"=", "\\=", "is", "<", ">", "=<", ">=", "=:=", "=\\="}
        and len(term.args) == 2
    ):
        return f"{term_to_str(term.args[0])} {term.functor} {term_to_str(term.args[1])}"
    return f"{term.functor}({', '.join(term_to_str(a) for a in term.args)})"


def clause_to_str(clause: Clause) -> str:
    """Formats a clause in Prolog syntax."""

    if not clause.body:
        return f"{term_to_str(clause.head)}."
    return f"{term_to_str(clause.head)} :- {', '.join(term_to_str(g) for g in clause.body)}."


def _list_to_str(term: Compound) -> str:
    items: list[str] = []
    tail: Term = term
    while isinstance(tail, Compound) and tail.functor == "." and len(tail.args) == 2:
        head, tail = tail.args
        items.append(term_to_str(head))
    if tail == EMPTY_LIST:
        return f"[{', '.join(items)}]"
    return f"[{', '.join(items)}|{term_to_str(tail)}]"


def clone_term(term: Term, var_map: dict[int, Variable], var_factory: VarFactory) -> Term:
    """Creates a fresh copy of a term by renaming variables."""

    if isinstance(term, Variable):
        if term.vid not in var_map:
            var_map[term.vid] = var_factory.fresh(term.name)
        return var_map[term.vid]
    if isinstance(term, Compound):
        return Compound(
            term.functor, tuple(clone_term(arg, var_map, var_factory) for arg in term.args)
        )
    return term


def clone_clause(clause: Clause, var_factory: VarFactory) -> Clause:
    """Returns clause with fresh variables (standardize-apart)."""

    var_map: dict[int, Variable] = {}
    head = clone_term(clause.head, var_map, var_factory)
    body = tuple(clone_term(goal, var_map, var_factory) for goal in clause.body)
    assert isinstance(head, Compound)
    return Clause(head=head, body=body)
