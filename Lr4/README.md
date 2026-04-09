# ЛР4: Реализация интерпретатора Prolog на Python

## Состав проекта

- `prolog_interpreter/` — исходный код интерпретатора:
  - `terms.py` — термы, клаузы, списки, форматирование;
  - `lexer.py`, `parser.py` — лексер и парсер подмножества Prolog;
  - `unification.py` — алгоритм унификации и подстановки;
  - `knowledge_base.py` — БЗ и индексация по первому аргументу;
  - `builtins.py` — встроенные предикаты (списки, арифметика, NAF, dynamic predicates);
  - `resolution.py` — SLD-резолюция, DFS, backtracking, cut, трассировка, метрики;
  - `engine.py` — facade API;
  - `cli.py`, `repl.py` — CLI и интерактивный режим.
- `examples/genealogy.pl` — генеалогическая БЗ (для требований ЛР1).
- `tests/` — unit/integration тесты (`pytest`).
- `scripts/benchmark_vs_swi.py` — сравнение с SWI-Prolog.
- `benchmark_results.csv`, `feature_matrix.csv` — результаты сравнительного тестирования.
- `report_lr4.tex`, `report_lr4.pdf` — отчёт.

## Поддерживаемое подмножество Prolog

- Факты и правила:
  - `parent(ivan, maria).`
  - `mother(X, Y) :- parent(X, Y), female(X).`
- Запросы:
  - `?- mother(X, maria).`
- Термы:
  - переменные (`X`, `Y`, `_`),
  - атомы (`parent`, `ivan`),
  - числа (`10`, `3.14`),
  - составные термы (`point(coord(X, Y))`).
- Списки:
  - `[]`, `[a,b,c]`, `[H|T]`.
- Встроенные предикаты:
  - `true`, `fail`,
  - `=/2`, `\\=/2`,
  - `is/2`,
  - `<`, `>`, `=<`, `>=`, `=:=`, `=\\=`,
  - `append/3`, `member/2`, `length/2`,
  - `assert/1`, `retract/1` (факты).
- Управляющие конструкции:
  - `!/0` (cut),
  - `\\+/1` (Negation as Failure).

## Запуск

### 1) Тесты

```bash
cd Lr4
pytest
```

### 2) REPL

```bash
cd Lr4
python3 -m prolog_interpreter.cli -p examples/genealogy.pl
```

### 3) Один запрос из CLI

```bash
cd Lr4
python3 -m prolog_interpreter.cli -p examples/genealogy.pl -q "?- ancestor(ivan, X)."
```

### 4) Трассировка резолюции

```bash
cd Lr4
python3 -m prolog_interpreter.cli -p examples/genealogy.pl -q "?- preferred_parent(X, maria)." --trace
```

### 5) Сравнение с SWI-Prolog

```bash
cd Lr4
python3 scripts/benchmark_vs_swi.py
```

## Архитектура

- Парсер строит AST в виде термов (`Atom`, `Variable`, `Number`, `Compound`) и клауз (`Clause`).
- Резолвер использует SLD-резолюцию:
  - выбор цели слева направо;
  - выбор правил по индексу БЗ;
  - унификация головы правила с текущей целью;
  - рекурсивное доказательство тела правила;
  - backtracking через Python-генераторы.
- Cut реализован через внутренний сигнал (`CutSignal`) с ограничением области действия.
- NAF (`\\+`) реализован как «доказуемость отрицания через провал».
- Ведутся метрики: число шагов резолюции, унификаций, максимальная глубина.

## Ограничения реализации

- Нет полной поддержки операторов с пользовательскими приоритетами (`op/3`).
- `assert/1` и `retract/1` реализованы для фактов (не для произвольных правил).
- Occur check опционален (по умолчанию выключен).

## Требования к среде

- Python 3.8+.
- Для сравнительного бенчмарка: установлен `swipl`.
