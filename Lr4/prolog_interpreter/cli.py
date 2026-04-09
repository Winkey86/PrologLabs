"""Command-line entry point for the mini Prolog interpreter."""

from __future__ import annotations

import argparse

from .engine import PrologInterpreter
from .repl import run_repl


def build_parser() -> argparse.ArgumentParser:
    """Creates CLI parser."""

    parser = argparse.ArgumentParser(description="Mini Prolog interpreter on Python")
    parser.add_argument("--program", "-p", required=True, help="Path to .pl program")
    parser.add_argument("--query", "-q", help="Single query to execute, e.g. '?- parent(X,Y).'")
    parser.add_argument("--trace", action="store_true", help="Enable resolution trace")
    parser.add_argument(
        "--max-solutions", type=int, default=None, help="Limit number of returned solutions"
    )
    return parser


def main() -> None:
    """Runs CLI mode."""

    parser = build_parser()
    args = parser.parse_args()

    if args.query:
        interpreter = PrologInterpreter(trace=args.trace)
        interpreter.consult(args.program)
        report = interpreter.query(args.query, max_solutions=args.max_solutions)
        if not report.solutions:
            print("false.")
            return
        for idx, solution in enumerate(report.solutions, start=1):
            print(f"{idx}. {interpreter.format_solution(solution)}")
        print(
            f"solutions={len(report.solutions)} "
            f"time_ms={report.elapsed_ms:.3f} "
            f"steps={report.steps} unifications={report.unifications} depth={report.max_depth}"
        )
        return

    run_repl(args.program, trace=args.trace)


if __name__ == "__main__":
    main()
