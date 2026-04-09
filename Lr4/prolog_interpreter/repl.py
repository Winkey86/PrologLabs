"""Interactive REPL for the mini Prolog interpreter."""

from __future__ import annotations

from pathlib import Path

from .engine import PrologInterpreter


def run_repl(program_path: str, trace: bool = False) -> None:
    """Starts a simple query loop."""

    interpreter = PrologInterpreter(trace=trace)
    interpreter.consult(program_path)
    print(f"Loaded: {Path(program_path).name}")
    print("Enter query like ?- parent(X, Y). Type :quit to exit.")

    while True:
        try:
            raw = input("mini-prolog> ").strip()
        except EOFError:
            print()
            break
        if not raw:
            continue
        if raw in {":quit", "halt.", "quit."}:
            break
        if not raw.endswith("."):
            raw = raw + "."
        try:
            report = interpreter.query(raw)
        except Exception as exc:  # noqa: BLE001
            print(f"error: {exc}")
            continue
        if not report.solutions:
            print("false.")
            continue
        for index, solution in enumerate(report.solutions, start=1):
            print(f"{index}. {interpreter.format_solution(solution)}")
        print(
            f"{len(report.solutions)} solution(s), {report.elapsed_ms:.2f} ms, "
            f"steps={report.steps}, unifications={report.unifications}, depth={report.max_depth}"
        )
