:- begin_tests(lr2_schedule).
:- ['schedule.pl'].

test(minimum_entities) :-
    findall(G, group(G), Groups),
    length(Groups, GCount),
    GCount >= 5,
    findall(S, subject(S), Subjects),
    length(Subjects, SCount),
    SCount >= 10,
    findall(T, teacher(T), Teachers),
    length(Teachers, TCount),
    TCount >= 5,
    findall(R, room(R, _, _), Rooms),
    length(Rooms, RCount),
    RCount >= 10.

test(weekly_lessons_volume) :-
    findall(1, lesson(_, _, _, _, _, _), L),
    length(L, Count),
    Count >= 25.

test(required_alias_free_room) :-
    'свободна_аудитория'(r102, monday, 1).

test(required_alias_lesson) :-
    once('занятие'(se1, discrete_math, smith, monday, 1, r101)).

test(group_load_alias) :-
    'нагрузка_группы'(se1, 6).

test(windows_alias) :-
    'окна_в_расписании'(se2, 1).

test(no_conflicts_group) :-
    no_group_conflicts.

test(no_conflicts_teacher) :-
    no_teacher_conflicts.

test(no_conflicts_room) :-
    no_room_conflicts.

test(no_conflicts_room_ru) :-
    'нет_конфликтов_аудиторий'.

test(all_lessons_are_valid) :-
    all_lessons_valid.

test(no_overloaded_teachers, [fail]) :-
    overloaded_teacher(_, _).

test(min_load_day) :-
    min_load_day(se1, Day, Count),
    day(Day),
    Count =:= 1.

test(can_swap_valid_pair) :-
    once(can_swap(
        lesson(se1, algorithms, smith, tuesday, 2, r101),
        lesson(se4, linear_algebra, williams, tuesday, 2, r301)
    )).

test(can_swap_ru_alias) :-
    once('можно_переставить'(
        lesson(se1, algorithms, smith, tuesday, 2, r101),
        lesson(se4, linear_algebra, williams, tuesday, 2, r301)
    )).

test(required_count) :-
    total_required_lessons(Count),
    Count =:= 30.

test(generate_schedule_size) :-
    once(generate_schedule(Schedule)),
    total_required_lessons(Expected),
    length(Schedule, Expected).

test(generate_schedule_penalty_non_negative) :-
    once(generate_schedule_with_penalty(_, Penalty)),
    integer(Penalty),
    Penalty >= 0.

test(generate_schedule_validity, [nondet]) :-
    once(generate_schedule(Schedule)),
    schedule_valid(Schedule).

test(generate_schedule_balanced_distribution) :-
    once(generate_schedule(Schedule)),
    generated_schedule_balanced(Schedule).

test(generate_and_export_csv) :-
    TmpFile = 'schedule_generated_test.csv',
    once(generate_and_export_csv(TmpFile, Schedule)),
    length(Schedule, 30),
    exists_file(TmpFile),
    size_file(TmpFile, Size),
    Size > 0,
    delete_file(TmpFile).

:- end_tests(lr2_schedule).

:- run_tests.
