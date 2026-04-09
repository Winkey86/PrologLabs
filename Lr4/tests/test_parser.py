"""Parser unit tests."""

from __future__ import annotations

from prolog_interpreter.parser import parse_program, parse_query
from prolog_interpreter.terms import Clause, Compound, term_to_str


def test_parse_fact_and_rule() -> None:
    program = "parent(ivan,maria). mother(X,Y) :- parent(X,Y), female(X)."
    clauses = parse_program(program)
    assert len(clauses) == 2
    assert isinstance(clauses[0], Clause)
    assert clauses[0].head.functor == "parent"
    assert clauses[1].head.functor == "mother"
    assert len(clauses[1].body) == 2


def test_parse_list_query() -> None:
    parsed = parse_query("?- member(X, [a,b|T]).")
    assert len(parsed.goals) == 1
    rendered = term_to_str(parsed.goals[0])
    assert rendered.startswith("member(")


def test_parse_arithmetic_query() -> None:
    parsed = parse_query("?- X is 2+3*4, X > 10.")
    assert len(parsed.goals) == 2
    first = parsed.goals[0]
    assert isinstance(first, Compound)
    assert first.functor == "is"
