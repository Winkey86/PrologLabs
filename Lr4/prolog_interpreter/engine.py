"""High-level API for loading programs and executing queries."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from time import perf_counter

from .knowledge_base import KnowledgeBase
from .parser import parse_query
from .resolution import QueryResult, Resolver
from .terms import term_to_str


@dataclass
class ExecutionReport:
    """Query execution metadata."""

    solutions: list[QueryResult]
    elapsed_ms: float
    unifications: int
    steps: int
    max_depth: int


class PrologInterpreter:
    """Facade for mini Prolog engine functionality."""

    def __init__(self, trace: bool = False, occur_check: bool = False) -> None:
        self.kb = KnowledgeBase()
        self.resolver = Resolver(
            self.kb, trace=trace, occur_check=occur_check, enable_unify_memo=True
        )

    def consult(self, path: str | Path) -> None:
        """Loads clauses from a file and appends them to KB."""

        path = Path(path)
        loaded = KnowledgeBase.from_file(str(path))
        for clause in loaded.clauses:
            self.kb.add_clause(clause)

    def consult_text(self, text: str) -> None:
        """Loads clauses from text into KB."""

        loaded = KnowledgeBase.from_text(text)
        for clause in loaded.clauses:
            self.kb.add_clause(clause)

    def query(self, query_text: str, max_solutions: int | None = None) -> ExecutionReport:
        """Executes a query and returns solutions plus runtime stats."""

        parsed = parse_query(query_text)
        self.resolver.reset_stats()
        started = perf_counter()
        solutions = list(self.resolver.solve_parsed_query(parsed, max_solutions=max_solutions))
        elapsed_ms = (perf_counter() - started) * 1000.0
        return ExecutionReport(
            solutions=solutions,
            elapsed_ms=elapsed_ms,
            unifications=self.resolver.stats.unifications,
            steps=self.resolver.stats.resolution_steps,
            max_depth=self.resolver.stats.max_depth,
        )

    @staticmethod
    def format_solution(solution: QueryResult) -> str:
        """Formats one query result as in Prolog REPL."""

        if not solution.bindings:
            return "true"
        parts = [
            f"{name} = {term_to_str(value)}" for name, value in sorted(solution.bindings.items())
        ]
        return ", ".join(parts)
