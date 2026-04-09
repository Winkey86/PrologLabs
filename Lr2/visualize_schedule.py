#!/usr/bin/env python3
"""Minimal schedule visualization from CSV to SVG (no external deps)."""

from __future__ import annotations

import csv
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Tuple
from xml.sax.saxutils import escape


DAYS = ["monday", "tuesday", "wednesday", "thursday", "friday"]
DAY_LABELS = {
    "monday": "Mon",
    "tuesday": "Tue",
    "wednesday": "Wed",
    "thursday": "Thu",
    "friday": "Fri",
}
SLOTS = [1, 2, 3, 4, 5, 6]


@dataclass(frozen=True)
class Lesson:
    group: str
    subject: str
    teacher: str
    day: str
    slot: int
    time: str
    room: str


def read_lessons(csv_path: Path) -> List[Lesson]:
    lessons: List[Lesson] = []
    with csv_path.open("r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            lessons.append(
                Lesson(
                    group=row["group"],
                    subject=row["subject"],
                    teacher=row["teacher"],
                    day=row["day"],
                    slot=int(row["slot"]),
                    time=row["time"],
                    room=row["room"],
                )
            )
    return lessons


def build_lookup(lessons: List[Lesson]) -> Dict[Tuple[str, str, int], Lesson]:
    out: Dict[Tuple[str, str, int], Lesson] = {}
    for lesson in lessons:
        out[(lesson.group, lesson.day, lesson.slot)] = lesson
    return out


def generate_svg(lessons: List[Lesson], out_path: Path) -> None:
    groups = sorted({l.group for l in lessons})
    lookup = build_lookup(lessons)

    cell_w = 180
    cell_h = 72
    head_h = 34
    row_label_w = 70
    gap = 18
    group_header_h = 26

    table_w = row_label_w + len(DAYS) * cell_w
    table_h = head_h + len(SLOTS) * cell_h
    content_h = len(groups) * (group_header_h + table_h) + (len(groups) - 1) * gap
    width = table_w + 32
    height = content_h + 32

    bg = "#f6f8fb"
    stroke = "#8da0c0"
    head_bg = "#dbe8ff"
    label_bg = "#eef3ff"
    text = "#1f2a44"
    cell_text = "#0f172a"
    accent = "#2d5bba"

    parts: List[str] = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
        f'<rect x="0" y="0" width="{width}" height="{height}" fill="{bg}"/>',
    ]

    y = 16
    for group in groups:
        parts.append(
            f'<text x="16" y="{y + 19}" font-family="Arial, sans-serif" font-size="18" '
            f'font-weight="700" fill="{accent}">{escape(group.upper())}</text>'
        )
        y += group_header_h

        x0 = 16
        y0 = y
        parts.append(
            f'<rect x="{x0}" y="{y0}" width="{table_w}" height="{table_h}" fill="white" stroke="{stroke}" stroke-width="1.2"/>'
        )

        parts.append(
            f'<rect x="{x0}" y="{y0}" width="{row_label_w}" height="{head_h}" fill="{head_bg}" stroke="{stroke}" stroke-width="1"/>'
        )
        parts.append(
            f'<text x="{x0 + 8}" y="{y0 + 22}" font-family="Arial, sans-serif" font-size="12" fill="{text}">Slot</text>'
        )

        for i, day in enumerate(DAYS):
            cx = x0 + row_label_w + i * cell_w
            parts.append(
                f'<rect x="{cx}" y="{y0}" width="{cell_w}" height="{head_h}" fill="{head_bg}" stroke="{stroke}" stroke-width="1"/>'
            )
            parts.append(
                f'<text x="{cx + 8}" y="{y0 + 22}" font-family="Arial, sans-serif" font-size="12" '
                f'font-weight="600" fill="{text}">{DAY_LABELS[day]}</text>'
            )

        for slot_idx, slot in enumerate(SLOTS):
            cy = y0 + head_h + slot_idx * cell_h
            parts.append(
                f'<rect x="{x0}" y="{cy}" width="{row_label_w}" height="{cell_h}" fill="{label_bg}" stroke="{stroke}" stroke-width="1"/>'
            )
            parts.append(
                f'<text x="{x0 + 8}" y="{cy + 24}" font-family="Arial, sans-serif" font-size="12" fill="{text}">#{slot}</text>'
            )

            for day_idx, day in enumerate(DAYS):
                cx = x0 + row_label_w + day_idx * cell_w
                parts.append(
                    f'<rect x="{cx}" y="{cy}" width="{cell_w}" height="{cell_h}" fill="white" stroke="{stroke}" stroke-width="1"/>'
                )
                lesson = lookup.get((group, day, slot))
                if not lesson:
                    continue

                s = escape(lesson.subject)
                t = escape(lesson.teacher)
                r = escape(lesson.room)
                tm = escape(lesson.time)
                parts.append(
                    f'<text x="{cx + 6}" y="{cy + 16}" font-family="Arial, sans-serif" font-size="11" fill="{cell_text}">{s}</text>'
                )
                parts.append(
                    f'<text x="{cx + 6}" y="{cy + 31}" font-family="Arial, sans-serif" font-size="10" fill="{text}">{t}</text>'
                )
                parts.append(
                    f'<text x="{cx + 6}" y="{cy + 46}" font-family="Arial, sans-serif" font-size="10" fill="{text}">{r} | {tm}</text>'
                )

        y += table_h + gap

    parts.append("</svg>")
    out_path.write_text("\n".join(parts), encoding="utf-8")


def main() -> None:
    root = Path(__file__).resolve().parent
    csv_path = root / "schedule_generated.csv"
    out_path = root / "schedule_visualization.svg"

    if not csv_path.exists():
        raise FileNotFoundError(f"Input CSV not found: {csv_path}")

    lessons = read_lessons(csv_path)
    if not lessons:
        raise RuntimeError("No lessons found in CSV.")

    generate_svg(lessons, out_path)
    print(f"Generated: {out_path}")


if __name__ == "__main__":
    main()
