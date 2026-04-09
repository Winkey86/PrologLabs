"""Recursive descent parser for a compact Prolog subset."""

from __future__ import annotations

from dataclasses import dataclass

from .lexer import Lexer, Token
from .terms import (
    Atom,
    Clause,
    Compound,
    EMPTY_LIST,
    Number,
    Term,
    VarFactory,
    Variable,
    build_list,
)


class ParseError(ValueError):
    """Raised for invalid Prolog syntax."""


@dataclass(frozen=True)
class ParsedQuery:
    """A parsed query and named output variables."""

    goals: tuple[Term, ...]
    variables: dict[str, Variable]


class Parser:
    """Parses clauses and queries."""

    def __init__(self, text: str) -> None:
        self.tokens = Lexer(text).tokenize()
        self.idx = 0
        self.var_factory = VarFactory(start=0)

    def parse_program(self) -> list[Clause]:
        clauses: list[Clause] = []
        while not self._peek("EOF"):
            self.var_factory.reset_scope()
            clause = self._parse_clause()
            clauses.append(clause)
            self._expect("DOT")
        return clauses

    def parse_query(self) -> ParsedQuery:
        self.var_factory.reset_scope()
        if self._peek("QUERY"):
            self._advance()
        goals = self._parse_goal_list(stop_kinds={"DOT", "EOF"})
        if self._peek("DOT"):
            self._advance()
        named = {name: var for name, var in self.var_factory._scope.items() if name != "_"}
        return ParsedQuery(goals=tuple(goals), variables=named)

    def _parse_clause(self) -> Clause:
        head = self._parse_callable_term()
        if self._peek("RULE"):
            self._advance()
            body = tuple(self._parse_goal_list(stop_kinds={"DOT"}))
            return Clause(head=head, body=body)
        return Clause(head=head, body=())

    def _parse_goal_list(self, stop_kinds: set[str]) -> list[Term]:
        goals: list[Term] = [self._parse_goal()]
        while self._peek("COMMA"):
            self._advance()
            if self._current().kind in stop_kinds:
                break
            goals.append(self._parse_goal())
        if self._current().kind not in stop_kinds:
            expected = ", ".join(sorted(stop_kinds))
            token = self._current()
            raise ParseError(
                f"Expected one of {expected}, got {token.kind} at position {token.pos}"
            )
        return goals

    def _parse_goal(self) -> Term:
        if self._peek("CUT"):
            self._advance()
            return Atom("!")
        if self._peek("NAF"):
            self._advance()
            inner = self._parse_goal()
            return Compound("\\+", (inner,))

        left = self._parse_term_expr()
        if self._peek_any({"EQ", "NEQ", "LE", "GE", "LT", "GT", "EQNUM", "NENUM"}):
            op = self._advance().text
            right = self._parse_term_expr()
            return Compound(op, (left, right))
        if self._peek("ATOM") and self._current().text == "is":
            self._advance()
            right = self._parse_arith_expr()
            return Compound("is", (left, right))
        return left

    def _parse_term_expr(self) -> Term:
        if self._peek("VAR"):
            name = self._advance().text
            return self.var_factory.variable(name)
        if self._peek("NUMBER"):
            text = self._advance().text
            if "." in text:
                return Number(float(text))
            return Number(int(text))
        if self._peek("LBRACK"):
            return self._parse_list()
        if self._peek("LPAREN"):
            self._advance()
            inside = self._parse_goal()
            self._expect("RPAREN")
            return inside
        if self._peek("ATOM"):
            atom = self._advance().text
            if self._peek("LPAREN"):
                self._advance()
                args: list[Term] = []
                if not self._peek("RPAREN"):
                    args.append(self._parse_goal())
                    while self._peek("COMMA"):
                        self._advance()
                        args.append(self._parse_goal())
                self._expect("RPAREN")
                return Compound(atom, tuple(args))
            return Atom(atom)
        token = self._current()
        raise ParseError(f"Unexpected token {token.kind} at position {token.pos}")

    def _parse_callable_term(self) -> Compound:
        term = self._parse_term_expr()
        if not isinstance(term, Compound):
            raise ParseError("Clause head must be a compound term")
        return term

    def _parse_list(self) -> Term:
        self._expect("LBRACK")
        if self._peek("RBRACK"):
            self._advance()
            return EMPTY_LIST

        items: list[Term] = [self._parse_goal()]
        tail: Term = EMPTY_LIST
        while self._peek("COMMA"):
            self._advance()
            items.append(self._parse_goal())
        if self._peek("BAR"):
            self._advance()
            tail = self._parse_goal()
        self._expect("RBRACK")
        return build_list(items, tail)

    def _parse_arith_expr(self) -> Term:
        return self._parse_add_sub()

    def _parse_add_sub(self) -> Term:
        node = self._parse_mul_div()
        while self._peek_any({"PLUS", "MINUS"}):
            op = self._advance().text
            right = self._parse_mul_div()
            node = Compound(op, (node, right))
        return node

    def _parse_mul_div(self) -> Term:
        node = self._parse_unary()
        while self._peek_any({"MUL", "DIV"}) or (
            self._peek("ATOM") and self._current().text == "mod"
        ):
            op = self._advance().text
            right = self._parse_unary()
            node = Compound(op, (node, right))
        return node

    def _parse_unary(self) -> Term:
        if self._peek("MINUS"):
            self._advance()
            inner = self._parse_unary()
            return Compound("neg", (inner,))
        return self._parse_term_expr()

    def _peek(self, kind: str) -> bool:
        return self.tokens[self.idx].kind == kind

    def _peek_any(self, kinds: set[str]) -> bool:
        return self.tokens[self.idx].kind in kinds

    def _current(self) -> Token:
        return self.tokens[self.idx]

    def _advance(self) -> Token:
        token = self.tokens[self.idx]
        self.idx += 1
        return token

    def _expect(self, kind: str) -> Token:
        token = self._current()
        if token.kind != kind:
            raise ParseError(f"Expected {kind}, got {token.kind} at position {token.pos}")
        self.idx += 1
        return token


def parse_program(text: str) -> list[Clause]:
    """Parses a whole Prolog program."""

    return Parser(text).parse_program()


def parse_query(text: str) -> ParsedQuery:
    """Parses a query string."""

    return Parser(text).parse_query()
