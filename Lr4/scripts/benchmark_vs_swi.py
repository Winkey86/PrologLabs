"""Benchmark and feature comparison: custom interpreter vs SWI-Prolog."""

from __future__ import annotations

import csv
import subprocess
import time
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from prolog_interpreter.engine import PrologInterpreter  # noqa: E402

EXAMPLE = ROOT / "examples" / "genealogy.pl"
OUT_BENCH = ROOT / "benchmark_results.csv"
OUT_FEATURES = ROOT / "feature_matrix.csv"


QUERIES = [
    "parent(ivan, X)",
    "mother(X, maria)",
    "grandparent(ivan, X)",
    "ancestor(ivan, roman)",
    "member(X, [a,b,c,d,e])",
    "append(X, Y, [a,b,c,d])",
    "length([a,b,c,d,e,f], N)",
    "X is 2+3*7, X > 20",
    "preferred_parent(X, maria)",
    "only_child(roman)",
]


def run_custom(query: str) -> tuple[int, float]:
    interp = PrologInterpreter()
    interp.consult(EXAMPLE)
    started = time.perf_counter()
    report = interp.query(f"?- {query}.")
    elapsed_ms = (time.perf_counter() - started) * 1000.0
    return len(report.solutions), elapsed_ms


def run_swi(query: str) -> tuple[int, float]:
    cmd = [
        "swipl",
        "-q",
        "-s",
        str(EXAMPLE),
        "-g",
        f"findall(_,({query}),L),length(L,N),writeln(N),halt.",
    ]
    started = time.perf_counter()
    proc = subprocess.run(cmd, capture_output=True, text=True, check=True)
    elapsed_ms = (time.perf_counter() - started) * 1000.0
    count = int(proc.stdout.strip().splitlines()[-1])
    return count, elapsed_ms


def write_benchmark() -> None:
    rows: list[dict[str, str]] = []
    for query in QUERIES:
        custom_count, custom_ms = run_custom(query)
        swi_count, swi_ms = run_swi(query)
        rows.append(
            {
                "query": query,
                "custom_count": str(custom_count),
                "swi_count": str(swi_count),
                "custom_time_ms": f"{custom_ms:.3f}",
                "swi_time_ms": f"{swi_ms:.3f}",
            }
        )

    with OUT_BENCH.open("w", encoding="utf-8", newline="") as fh:
        writer = csv.DictWriter(
            fh,
            fieldnames=["query", "custom_count", "swi_count", "custom_time_ms", "swi_time_ms"],
        )
        writer.writeheader()
        writer.writerows(rows)


def write_feature_matrix() -> None:
    rows = [
        {"feature": "Факты и правила", "custom": "yes", "swi": "yes"},
        {"feature": "Унификация", "custom": "yes", "swi": "yes"},
        {"feature": "SLD + backtracking", "custom": "yes", "swi": "yes"},
        {"feature": "Списки", "custom": "yes", "swi": "yes"},
        {"feature": "is/2 и сравнения", "custom": "yes", "swi": "yes"},
        {"feature": "append/member/length", "custom": "yes", "swi": "yes"},
        {"feature": "Cut (!)", "custom": "yes", "swi": "yes"},
        {"feature": "NAF (\\\\+)", "custom": "yes", "swi": "yes"},
        {"feature": "assert/retract", "custom": "facts only", "swi": "yes"},
        {"feature": "Операторы приоритетов", "custom": "partial", "swi": "yes"},
    ]
    with OUT_FEATURES.open("w", encoding="utf-8", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=["feature", "custom", "swi"])
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    write_benchmark()
    write_feature_matrix()
    print(f"Saved: {OUT_BENCH}")
    print(f"Saved: {OUT_FEATURES}")


if __name__ == "__main__":
    main()
