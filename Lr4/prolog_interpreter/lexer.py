"""Lexer for a mini Prolog subset."""

from __future__ import annotations

import re
from dataclasses import dataclass

_TOKEN_SPEC = [
    ("WS", r"[ \t\r\n]+"),
    ("COMMENT", r"%[^\n]*"),
    ("QUERY", r"\?-"),
    ("RULE", r":-"),
    ("EQNUM", r"=:="),
    ("NENUM", r"=\\="),
    ("LE", r"=<"),
    ("GE", r">="),
    ("NAF", r"\\\+"),
    ("NEQ", r"\\="),
    ("LBRACK", r"\["),
    ("RBRACK", r"\]"),
    ("LPAREN", r"\("),
    ("RPAREN", r"\)"),
    ("COMMA", r","),
    ("DOT", r"\."),
    ("BAR", r"\|"),
    ("CUT", r"!"),
    ("PLUS", r"\+"),
    ("MINUS", r"-"),
    ("MUL", r"\*"),
    ("DIV", r"/"),
    ("LT", r"<"),
    ("GT", r">"),
    ("EQ", r"="),
    ("NUMBER", r"\d+(?:\.\d+)?"),
    ("VAR", r"[A-Z_][A-Za-z0-9_]*"),
    ("ATOM", r"[a-z][A-Za-z0-9_]*"),
]


MASTER_RE = re.compile("|".join(f"(?P<{name}>{pattern})" for name, pattern in _TOKEN_SPEC))


@dataclass(frozen=True)
class Token:
    """A single lexical token."""

    kind: str
    text: str
    pos: int


class LexerError(ValueError):
    """Raised on lexing errors."""


class Lexer:
    """Converts source text to a stream of tokens."""

    def __init__(self, source: str) -> None:
        self.source = source

    def tokenize(self) -> list[Token]:
        tokens: list[Token] = []
        idx = 0
        while idx < len(self.source):
            match = MASTER_RE.match(self.source, idx)
            if match is None:
                raise LexerError(f"Unexpected symbol at position {idx}: {self.source[idx]!r}")
            kind = match.lastgroup
            assert kind is not None
            text = match.group(kind)
            idx = match.end()
            if kind in {"WS", "COMMENT"}:
                continue
            tokens.append(Token(kind=kind, text=text, pos=match.start()))
        tokens.append(Token(kind="EOF", text="", pos=len(self.source)))
        return tokens
