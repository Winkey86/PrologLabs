"""End-to-end tests for LR4 Prolog interpreter."""

from __future__ import annotations

from pathlib import Path

from prolog_interpreter.engine import PrologInterpreter
from prolog_interpreter.terms import term_to_str

ROOT = Path(__file__).resolve().parents[1]
EXAMPLE = ROOT / "examples" / "genealogy.pl"


def mk_interpreter(trace: bool = False) -> PrologInterpreter:
    interp = PrologInterpreter(trace=trace)
    interp.consult(EXAMPLE)
    return interp


def to_rows(report) -> list[dict[str, str]]:
    rows: list[dict[str, str]] = []
    for solution in report.solutions:
        rows.append({k: term_to_str(v) for k, v in solution.bindings.items()})
    return rows


def test_basic_parent_query_returns_multiple_solutions() -> None:
    report = mk_interpreter().query("?- parent(ivan, X).")
    rows = to_rows(report)
    assert {"X": "maria"} in rows
    assert {"X": "pavel"} in rows
    assert len(rows) == 2


def test_rule_mother_query() -> None:
    report = mk_interpreter().query("?- mother(X, maria).")
    rows = to_rows(report)
    assert rows == [{"X": "elena"}]


def test_grandparent_query() -> None:
    report = mk_interpreter().query("?- grandparent(ivan, X).")
    rows = to_rows(report)
    assert {"X": "olga"} in rows
    assert {"X": "nikita"} in rows
    assert {"X": "roman"} in rows


def test_ancestor_recursive_query() -> None:
    report = mk_interpreter().query("?- ancestor(ivan, roman).")
    assert len(report.solutions) == 1
    assert report.steps > 0
    assert report.max_depth > 0


def test_no_solution_case() -> None:
    report = mk_interpreter().query("?- mother(ivan, X).")
    assert report.solutions == []


def test_list_member_builtin() -> None:
    report = mk_interpreter().query("?- member(X, [a,b,c]).")
    rows = to_rows(report)
    assert rows == [{"X": "a"}, {"X": "b"}, {"X": "c"}]


def test_append_builtin_generation_mode() -> None:
    report = mk_interpreter().query("?- append(X, Y, [a,b]).")
    rows = to_rows(report)
    assert {"X": "[]", "Y": "[a, b]"} in rows
    assert {"X": "[a]", "Y": "[b]"} in rows
    assert {"X": "[a, b]", "Y": "[]"} in rows


def test_length_and_arithmetic_is() -> None:
    report = mk_interpreter().query("?- length([a,b,c], N), M is N + 2.")
    rows = to_rows(report)
    assert rows == [{"M": "5", "N": "3"}]


def test_numeric_comparison() -> None:
    report = mk_interpreter().query("?- X is 10 mod 3, X =:= 1.")
    assert len(report.solutions) == 1


def test_cut_behavior_preferred_parent() -> None:
    report = mk_interpreter().query("?- preferred_parent(X, maria).")
    rows = to_rows(report)
    assert rows == [{"X": "elena"}]


def test_negation_as_failure() -> None:
    report = mk_interpreter().query("?- only_child(roman).")
    assert len(report.solutions) >= 1
    report2 = mk_interpreter().query("?- only_child(olga).")
    assert report2.solutions == []


def test_dynamic_assert_and_retract() -> None:
    interp = mk_interpreter()
    assert interp.query("?- parent(test_parent, child1).").solutions == []
    assert len(interp.query("?- assert(parent(test_parent, child1)).").solutions) == 1
    assert len(interp.query("?- parent(test_parent, child1).").solutions) == 1
    assert len(interp.query("?- retract(parent(test_parent, child1)).").solutions) == 1
    assert interp.query("?- parent(test_parent, child1).").solutions == []


def test_trace_mode_executes() -> None:
    interp = mk_interpreter(trace=True)
    report = interp.query("?- father(X, maria).")
    rows = to_rows(report)
    assert rows == [{"X": "ivan"}]
