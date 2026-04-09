:- ['schedule.pl'].

/*
Demo queries for LR2 (Levels 1-3).

Level 1:
?- when_group_has_subject(se1, algorithms, Day, Slot, Room).
?- free_room(Room, wednesday, 2).
?- 'свободна_аудитория'(Room, friday, 3).
?- teacher_groups(smith, Group).
?- group_load(se2, Count).
?- 'нагрузка_группы'(se3, Count).
?- teacher_free_day(johnson, Day).
?- group_subject(se4, Subject).
?- who_teaches(se5, computer_architecture, Teacher).
?- where_is_group(se1, monday, 2, Room).
?- group_day_schedule(se2, friday, Subject, Teacher, Slot, Room).
?- teacher_load(williams, Count).
?- windows_in_day(se2, monday, Windows).
?- windows_in_schedule(se2, TotalWindows).
?- 'окна_в_расписании'(se2, TotalWindows).
?- 'занятие'(se1, Subject, Teacher, Day, Slot, Room).

Level 2:
?- no_group_conflicts.
?- no_teacher_conflicts.
?- no_room_conflicts.
?- 'нет_конфликтов_аудиторий'.
?- all_lessons_valid.
?- overloaded_teacher(Teacher, Hours).
?- min_load_day(se1, Day, Count).
?- can_swap(
       lesson(se1, algorithms, smith, tuesday, 2, r101),
       lesson(se4, linear_algebra, williams, tuesday, 2, r301)
   ).
?- 'можно_переставить'(
       lesson(se1, algorithms, smith, tuesday, 2, r101),
       lesson(se4, linear_algebra, williams, tuesday, 2, r301)
   ).

Level 3:
?- generate_schedule(Schedule), length(Schedule, N).
?- generate_schedule_with_penalty(Schedule, WindowPenalty).
?- generate_schedule(Schedule), export_schedule_csv('schedule_generated.csv', Schedule).
?- generate_and_export_csv('schedule_generated.csv', Schedule).
*/

demo_queries :-
    format("~n--- Level 1 ---~n", []),
    when_group_has_subject(se1, algorithms, Day1, Slot1, Room1),
    format("se1 algorithms: ~w slot ~d room ~w~n", [Day1, Slot1, Room1]),

    findall(Room, free_room(Room, wednesday, 2), FreeRooms),
    format("free rooms (wednesday, slot 2): ~w~n", [FreeRooms]),

    group_load(se2, GL2),
    format("group_load(se2): ~d~n", [GL2]),
    windows_in_schedule(se2, W2),
    format("windows_in_schedule(se2): ~d~n", [W2]),

    format("~n--- Level 2 ---~n", []),
    ( no_group_conflicts -> format("no_group_conflicts: true~n", []) ; format("no_group_conflicts: false~n", []) ),
    ( no_teacher_conflicts -> format("no_teacher_conflicts: true~n", []) ; format("no_teacher_conflicts: false~n", []) ),
    ( no_room_conflicts -> format("no_room_conflicts: true~n", []) ; format("no_room_conflicts: false~n", []) ),
    ( all_lessons_valid -> format("all_lessons_valid: true~n", []) ; format("all_lessons_valid: false~n", []) ),

    ( overloaded_teacher(Teacher, Hours) ->
        format("overloaded teacher: ~w (~d hours)~n", [Teacher, Hours])
    ; format("overloaded teachers: none~n", [])
    ),

    min_load_day(se1, MinDay, MinCount),
    format("min_load_day(se1): ~w (~d lessons)~n", [MinDay, MinCount]),

    format("~n--- Level 3 ---~n", []),
    once(generate_schedule_with_penalty(Generated, Penalty)),
    length(Generated, N),
    format("generated lessons: ~d~n", [N]),
    format("window penalty: ~d~n", [Penalty]),
    export_schedule_csv('schedule_generated.csv', Generated),
    format("exported: schedule_generated.csv~n", []).
