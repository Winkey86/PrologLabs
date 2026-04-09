"""Unification unit tests."""

from __future__ import annotations

from prolog_interpreter.terms import Atom, Compound, Number, Variable
from prolog_interpreter.unification import apply_substitution, unify


def test_unify_simple_atoms() -> None:
    assert unify(Atom("a"), Atom("a"), {}) == {}
    assert unify(Atom("a"), Atom("b"), {}) is None


def test_unify_variable_to_atom() -> None:
    x = Variable("X", 1)
    result = unify(x, Atom("test"), {})
    assert result is not None
    assert apply_substitution(x, result) == Atom("test")


def test_unify_compounds() -> None:
    x = Variable("X", 1)
    left = Compound("parent", (Atom("ivan"), x))
    right = Compound("parent", (Atom("ivan"), Atom("maria")))
    result = unify(left, right, {})
    assert result is not None
    assert apply_substitution(x, result) == Atom("maria")


def test_occur_check_blocks_recursive_binding() -> None:
    x = Variable("X", 1)
    recursive = Compound("f", (x,))
    assert unify(x, recursive, {}, occur_check=True) is None


def test_unify_numbers() -> None:
    assert unify(Number(10), Number(10), {}) == {}
    assert unify(Number(10), Number(11), {}) is None
