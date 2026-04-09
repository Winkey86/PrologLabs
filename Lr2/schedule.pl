:- use_module(library(clpfd)).
:- use_module(library(lists)).

% --- Core reference data ----------------------------------------------------

group(se1).
group(se2).
group(se3).
group(se4).
group(se5).

group_size(se1, 28).
group_size(se2, 32).
group_size(se3, 24).
group_size(se4, 20).
group_size(se5, 35).

teacher(smith).
teacher(johnson).
teacher(williams).
teacher(brown).
teacher(davis).

subject(discrete_math).
subject(programming_fundamentals).
subject(data_structures).
subject(algorithms).
subject(computer_architecture).
subject(databases).
subject(operating_systems).
subject(software_engineering).
subject(linear_algebra).
subject(probability).

subject_type(discrete_math, lecture).
subject_type(programming_fundamentals, lab).
subject_type(data_structures, lab).
subject_type(algorithms, lecture).
subject_type(computer_architecture, lecture).
subject_type(databases, lab).
subject_type(operating_systems, lab).
subject_type(software_engineering, seminar).
subject_type(linear_algebra, lecture).
subject_type(probability, lecture).

room(r101, 40, lecture).
room(r102, 30, lecture).
room(r201, 25, lab).
room(r202, 25, lab).
room(r301, 50, lecture).
room(r302, 40, seminar).
room(r303, 35, seminar).
room(r401, 30, lab).
room(r402, 35, lab).
room(r501, 60, lecture).

room_index(1, r101).
room_index(2, r102).
room_index(3, r201).
room_index(4, r202).
room_index(5, r301).
room_index(6, r302).
room_index(7, r303).
room_index(8, r401).
room_index(9, r402).
room_index(10, r501).

day(monday).
day(tuesday).
day(wednesday).
day(thursday).
day(friday).

day_index(1, monday).
day_index(2, tuesday).
day_index(3, wednesday).
day_index(4, thursday).
day_index(5, friday).

slot(1, '09:00').
slot(2, '10:40').
slot(3, '12:20').
slot(4, '14:00').
slot(5, '15:40').
slot(6, '17:20').

% --- Fixed weekly schedule (levels 1-2) ------------------------------------

lesson(se1, discrete_math, smith, monday, 1, r101).
lesson(se2, linear_algebra, williams, monday, 1, r301).
lesson(se5, probability, davis, monday, 1, r501).

lesson(se1, programming_fundamentals, johnson, monday, 2, r401).
lesson(se3, data_structures, brown, monday, 2, r201).

lesson(se2, databases, johnson, monday, 3, r402).
lesson(se4, software_engineering, brown, monday, 3, r302).

lesson(se2, computer_architecture, smith, tuesday, 1, r301).
lesson(se3, discrete_math, davis, tuesday, 1, r101).

lesson(se1, algorithms, smith, tuesday, 2, r101).
lesson(se4, linear_algebra, williams, tuesday, 2, r301).

lesson(se3, operating_systems, johnson, tuesday, 3, r201).
lesson(se5, data_structures, brown, tuesday, 3, r402).

lesson(se1, databases, johnson, wednesday, 1, r401).
lesson(se3, programming_fundamentals, davis, wednesday, 1, r201).

lesson(se2, operating_systems, johnson, wednesday, 2, r402).
lesson(se4, discrete_math, smith, wednesday, 2, r101).

lesson(se5, databases, johnson, wednesday, 3, r402).

lesson(se2, algorithms, smith, thursday, 1, r301).
lesson(se4, computer_architecture, davis, thursday, 1, r101).

lesson(se3, probability, williams, thursday, 2, r301).
lesson(se5, programming_fundamentals, johnson, thursday, 2, r402).

lesson(se1, software_engineering, brown, thursday, 3, r302).
lesson(se4, algorithms, smith, thursday, 3, r101).

lesson(se3, databases, johnson, friday, 1, r201).
lesson(se5, linear_algebra, williams, friday, 1, r501).

lesson(se1, probability, williams, friday, 2, r301).
lesson(se4, operating_systems, davis, friday, 2, r401).

lesson(se2, software_engineering, brown, friday, 3, r303).
lesson(se5, computer_architecture, smith, friday, 3, r501).

% Assignment-compatible alias for the main schedule fact.
'занятие'(Group, Subject, Teacher, Day, Slot, Room) :-
    lesson(Group, Subject, Teacher, Day, Slot, Room).

% --- Level 1 queries ---------------------------------------------------------

when_group_has_subject(Group, Subject, Day, Slot, Room) :-
    lesson(Group, Subject, _, Day, Slot, Room).

free_room(Room, Day, Slot) :-
    room(Room, _, _),
    \+ lesson(_, _, _, Day, Slot, Room).

teacher_groups(Teacher, Group) :-
    lesson(Group, _, Teacher, _, _, _).

group_load(Group, Count) :-
    group(Group),
    findall(1, lesson(Group, _, _, _, _, _), L),
    length(L, Count).

teacher_load(Teacher, Count) :-
    teacher(Teacher),
    findall(1, lesson(_, _, Teacher, _, _, _), L),
    length(L, Count).

teacher_free_day(Teacher, Day) :-
    day(Day),
    \+ lesson(_, _, Teacher, Day, _, _).

group_subject(Group, Subject) :-
    lesson(Group, Subject, _, _, _, _).

who_teaches(Group, Subject, Teacher) :-
    lesson(Group, Subject, Teacher, _, _, _).

where_is_group(Group, Day, Slot, Room) :-
    lesson(Group, _, _, Day, Slot, Room).

group_day_schedule(Group, Day, Subject, Teacher, Slot, Room) :-
    lesson(Group, Subject, Teacher, Day, Slot, Room).

lessons_in_day(Group, Day, Count) :-
    group(Group),
    day(Day),
    findall(1, lesson(Group, _, _, Day, _, _), L),
    length(L, Count).

windows_in_day(Group, Day, Windows) :-
    findall(S, lesson(Group, _, _, Day, S, _), Slots),
    sort(Slots, Sorted),
    count_windows(Sorted, Windows).

count_windows([], 0).
count_windows([_], 0).
count_windows([A, B | T], Windows) :-
    Gap is max(0, B - A - 1),
    count_windows([B | T], Rest),
    Windows is Gap + Rest.

windows_in_schedule(Group, TotalWindows) :-
    findall(
        W,
        ( day(Day), windows_in_day(Group, Day, W) ),
        Ws
    ),
    sum_list(Ws, TotalWindows).

min_load_day(Group, Day, Count) :-
    findall(Count-Day0, (day(Day0), lessons_in_day(Group, Day0, Count)), Pairs),
    keysort(Pairs, [Count-Day | _]).

% Required aliases from the assignment in Russian.
'свободна_аудитория'(Room, Day, Slot) :- free_room(Room, Day, Slot).
'нагрузка_группы'(Group, Count) :- group_load(Group, Count).
'окна_в_расписании'(Group, Windows) :- windows_in_schedule(Group, Windows).

% --- Level 2 validation and analytics ---------------------------------------

group_conflict(Group, Day, Slot, L1, L2) :-
    lesson(Group, S1, T1, Day, Slot, R1),
    lesson(Group, S2, T2, Day, Slot, R2),
    L1 = lesson(Group, S1, T1, Day, Slot, R1),
    L2 = lesson(Group, S2, T2, Day, Slot, R2),
    L1 @< L2.

teacher_conflict(Teacher, Day, Slot, L1, L2) :-
    lesson(G1, S1, Teacher, Day, Slot, R1),
    lesson(G2, S2, Teacher, Day, Slot, R2),
    L1 = lesson(G1, S1, Teacher, Day, Slot, R1),
    L2 = lesson(G2, S2, Teacher, Day, Slot, R2),
    L1 @< L2.

room_conflict(Room, Day, Slot, L1, L2) :-
    lesson(G1, S1, T1, Day, Slot, Room),
    lesson(G2, S2, T2, Day, Slot, Room),
    L1 = lesson(G1, S1, T1, Day, Slot, Room),
    L2 = lesson(G2, S2, T2, Day, Slot, Room),
    L1 @< L2.

no_group_conflicts :-
    \+ group_conflict(_, _, _, _, _).

no_teacher_conflicts :-
    \+ teacher_conflict(_, _, _, _, _).

no_room_conflicts :-
    \+ room_conflict(_, _, _, _, _).

no_room_conflicts_strict :-
    no_room_conflicts,
    all_lessons_valid.

'нет_конфликтов_групп' :- no_group_conflicts.
'нет_конфликтов_преподавателей' :- no_teacher_conflicts.
'нет_конфликтов_аудиторий' :- no_room_conflicts_strict.

room_capacity_ok(Group, Room) :-
    group_size(Group, GroupSize),
    room(Room, Capacity, _),
    Capacity >= GroupSize.

room_type_ok(Subject, Room) :-
    subject_type(Subject, RequiredType),
    room(Room, _, RequiredType).

lesson_valid(Group, Subject, Room) :-
    room_capacity_ok(Group, Room),
    room_type_ok(Subject, Room).

all_lessons_valid :-
    forall(
        lesson(Group, Subject, _, _, _, Room),
        lesson_valid(Group, Subject, Room)
    ).

teacher_hours(Teacher, Hours) :-
    teacher_load(Teacher, Pairs),
    Hours is Pairs * 2.

overloaded_teacher(Teacher, Hours) :-
    teacher_hours(Teacher, Hours),
    Hours > 20.

can_swap(L1, L2) :-
    L1 \= L2,
    lesson_exists(L1),
    lesson_exists(L2),
    swapped_schedule(L1, L2, Swapped),
    schedule_valid(Swapped).

'можно_переставить'(L1, L2) :-
    can_swap(L1, L2).

lesson_exists(lesson(Group, Subject, Teacher, Day, Slot, Room)) :-
    lesson(Group, Subject, Teacher, Day, Slot, Room).

swapped_schedule(L1, L2, SwappedLessons) :-
    findall(lesson(G, S, T, D, Sl, R), lesson(G, S, T, D, Sl, R), Lessons),
    L1 = lesson(_, _, _, D1, Sl1, _),
    L2 = lesson(_, _, _, D2, Sl2, _),
    maplist(replace_swapped_time(L1, D1, Sl1, D2, Sl2), Lessons, Temp),
    maplist(replace_swapped_time(L2, D2, Sl2, D1, Sl1), Temp, SwappedLessons).

replace_swapped_time(Target, _, _, NewDay, NewSlot, Current, Replaced) :-
    Current = Target,
    !,
    Current = lesson(G, S, T, _, _, R),
    Replaced = lesson(G, S, T, NewDay, NewSlot, R).
replace_swapped_time(_, _, _, _, _, Current, Current).

schedule_valid(Lessons) :-
    no_group_conflicts_in_list(Lessons),
    no_teacher_conflicts_in_list(Lessons),
    no_room_conflicts_in_list(Lessons),
    all_lessons_valid_in_list(Lessons).

all_lessons_valid_in_list([]).
all_lessons_valid_in_list([lesson(G, S, _, _, _, R) | T]) :-
    lesson_valid(G, S, R),
    all_lessons_valid_in_list(T).

no_group_conflicts_in_list(Lessons) :-
    \+ (
        member(lesson(G, S1, T1, D, Sl, R1), Lessons),
        member(lesson(G, S2, T2, D, Sl, R2), Lessons),
        (S1 \= S2 ; T1 \= T2 ; R1 \= R2)
    ).

no_teacher_conflicts_in_list(Lessons) :-
    \+ (
        member(lesson(G1, S1, T, D, Sl, R1), Lessons),
        member(lesson(G2, S2, T, D, Sl, R2), Lessons),
        (G1 \= G2 ; S1 \= S2 ; R1 \= R2)
    ).

no_room_conflicts_in_list(Lessons) :-
    \+ (
        member(lesson(G1, S1, T1, D, Sl, R), Lessons),
        member(lesson(G2, S2, T2, D, Sl, R), Lessons),
        (G1 \= G2 ; S1 \= S2 ; T1 \= T2)
    ).

% --- Level 3: CLP(FD) schedule generation -----------------------------------

% required(Group, Subject, Teacher, LessonsPerWeek).
required(se1, discrete_math, smith, 1).
required(se1, programming_fundamentals, johnson, 1).
required(se1, algorithms, smith, 1).
required(se1, databases, johnson, 1).
required(se1, software_engineering, brown, 1).
required(se1, probability, williams, 1).

required(se2, linear_algebra, williams, 1).
required(se2, databases, johnson, 1).
required(se2, computer_architecture, smith, 1).
required(se2, operating_systems, johnson, 1).
required(se2, algorithms, smith, 1).
required(se2, software_engineering, brown, 1).

required(se3, data_structures, brown, 1).
required(se3, discrete_math, davis, 1).
required(se3, operating_systems, johnson, 1).
required(se3, programming_fundamentals, davis, 1).
required(se3, probability, williams, 1).
required(se3, databases, johnson, 1).

required(se4, software_engineering, brown, 1).
required(se4, linear_algebra, williams, 1).
required(se4, discrete_math, smith, 1).
required(se4, computer_architecture, davis, 1).
required(se4, algorithms, smith, 1).
required(se4, operating_systems, davis, 1).

required(se5, probability, davis, 1).
required(se5, data_structures, brown, 1).
required(se5, databases, johnson, 1).
required(se5, programming_fundamentals, johnson, 1).
required(se5, linear_algebra, williams, 1).
required(se5, computer_architecture, smith, 1).

total_required_lessons(Total) :-
    findall(Count, required(_, _, _, Count), Counts),
    sum_list(Counts, Total).

room_compatible(Group, Subject, Room) :-
    group_size(Group, Size),
    subject_type(Subject, Type),
    room(Room, Capacity, Type),
    Capacity >= Size.

generate_schedule(Schedule) :-
    generate_schedule_with_penalty(Schedule, _).

generate_schedule_with_penalty(Schedule, WindowPenalty) :-
    required_instances(Instances),
    initialize_tasks(Instances, Tasks, SlotVars, RoomVars),
    apply_generation_constraints(Tasks, WindowPenalty),
    append(SlotVars, RoomVars, Vars0),
    append(Vars0, [WindowPenalty], Vars),
    labeling([min(WindowPenalty), ffc, bisect], Vars),
    tasks_to_lessons(Tasks, Schedule).

required_instances(Instances) :-
    findall(instance(G, S, T), repeated_required(G, S, T), Instances).

repeated_required(Group, Subject, Teacher) :-
    required(Group, Subject, Teacher, Count),
    between(1, Count, _).

initialize_tasks([], [], [], []).
initialize_tasks([instance(G, S, T) | Tail], [task(G, S, T, Slot, RoomVar) | Tasks], [Slot | SlotVars], [RoomVar | RoomVars]) :-
    Slot in 1..30,
    room_domain_for(G, S, RoomVar),
    initialize_tasks(Tail, Tasks, SlotVars, RoomVars).

room_domain_for(Group, Subject, RoomVar) :-
    findall(Index, (room_index(Index, Room), room_compatible(Group, Subject, Room)), Indices),
    list_to_fdset(Indices, Domain),
    RoomVar in_set Domain.

apply_generation_constraints(Tasks, WindowPenalty) :-
    constrain_pairs(Tasks),
    constrain_distribution_and_windows(Tasks, WindowPenalty).

constrain_pairs([]).
constrain_pairs([Task | Rest]) :-
    constrain_with_rest(Task, Rest),
    constrain_pairs(Rest).

constrain_with_rest(_, []).
constrain_with_rest(task(G1, _, T1, S1, R1), [task(G2, _, T2, S2, R2) | Rest]) :-
    (G1 == G2 -> S1 #\= S2 ; true),
    (T1 == T2 -> S1 #\= S2 ; true),
    (R1 #= R2) #==> (S1 #\= S2),
    constrain_with_rest(task(G1, _, T1, S1, R1), Rest).

constrain_distribution_and_windows(Tasks, WindowPenalty) :-
    findall(Group, group(Group), Groups),
    maplist(group_penalty(Tasks), Groups, GroupPenalties),
    sum(GroupPenalties, #=, WindowPenalty).

group_penalty(Tasks, Group, GroupPenalty) :-
    tasks_for_group(Tasks, Group, GroupTasks),
    day_metrics(GroupTasks, 1, DayWindows, ActiveFlags),
    sum(DayWindows, #=, GroupPenalty),
    sum(ActiveFlags, #=, ActiveDays),
    ActiveDays #>= 3.

tasks_for_group([], _, []).
tasks_for_group([task(Group, Subject, Teacher, Slot, Room) | T], Group, [task(Group, Subject, Teacher, Slot, Room) | GT]) :-
    !,
    tasks_for_group(T, Group, GT).
tasks_for_group([_ | T], Group, GT) :-
    tasks_for_group(T, Group, GT).

day_metrics(_, 6, [], []) :- !.
day_metrics(GroupTasks, DayIndex, [DayWindows | Ws], [Active | As]) :-
    day_occupancy(GroupTasks, DayIndex, Occs),
    day_window_penalty(Occs, DayWindows),
    sum(Occs, #=, DayLoad),
    DayLoad #=< 2,
    Active in 0..1,
    Active #<==> (DayLoad #> 0),
    NextDay is DayIndex + 1,
    day_metrics(GroupTasks, NextDay, Ws, As).

day_occupancy(GroupTasks, DayIndex, [O1, O2, O3, O4, O5, O6]) :-
    day_slot_occ(GroupTasks, DayIndex, 1, O1),
    day_slot_occ(GroupTasks, DayIndex, 2, O2),
    day_slot_occ(GroupTasks, DayIndex, 3, O3),
    day_slot_occ(GroupTasks, DayIndex, 4, O4),
    day_slot_occ(GroupTasks, DayIndex, 5, O5),
    day_slot_occ(GroupTasks, DayIndex, 6, O6).

day_slot_occ(GroupTasks, DayIndex, SlotInDay, Occupied) :-
    AbsoluteSlot is (DayIndex - 1) * 6 + SlotInDay,
    slot_match_bools(GroupTasks, AbsoluteSlot, Bs),
    sum(Bs, #=, Occupied),
    Occupied in 0..1.

slot_match_bools([], _, []).
slot_match_bools([task(_, _, _, Slot, _) | T], AbsoluteSlot, [B | Bs]) :-
    B in 0..1,
    B #<==> (Slot #= AbsoluteSlot),
    slot_match_bools(T, AbsoluteSlot, Bs).

day_window_penalty([O1, O2, O3, O4, O5, O6], Windows) :-
    Left3 #= O1 + O2,
    Right2 #= O3 + O4 + O5 + O6,
    Left4 #= O1 + O2 + O3,
    Right3 #= O4 + O5 + O6,
    Left5 #= O1 + O2 + O3 + O4,
    Right4 #= O5 + O6,
    G2 in 0..1,
    G3 in 0..1,
    G4 in 0..1,
    G5 in 0..1,
    G2 #<==> ((O2 #= 0) #/\ (O1 #= 1) #/\ (Right2 #>= 1)),
    G3 #<==> ((O3 #= 0) #/\ (Left3 #>= 1) #/\ (Right3 #>= 1)),
    G4 #<==> ((O4 #= 0) #/\ (Left4 #>= 1) #/\ (Right4 #>= 1)),
    G5 #<==> ((O5 #= 0) #/\ (Left5 #>= 1) #/\ (O6 #= 1)),
    Windows #= G2 + G3 + G4 + G5.

tasks_to_lessons([], []).
tasks_to_lessons([task(G, S, T, SlotIndex, RoomIndex) | Tail], [lesson(G, S, T, Day, Slot, Room) | Lessons]) :-
    slot_index_to_day_slot(SlotIndex, Day, Slot),
    room_index(RoomIndex, Room),
    tasks_to_lessons(Tail, Lessons).

slot_index_to_day_slot(SlotIndex, Day, Slot) :-
    DayIndex is ((SlotIndex - 1) // 6) + 1,
    Slot is ((SlotIndex - 1) mod 6) + 1,
    day_index(DayIndex, Day).

% --- CSV export for generated schedule --------------------------------------

export_schedule_csv(FilePath, Lessons) :-
    map_list_to_pairs(lesson_key, Lessons, Pairs),
    keysort(Pairs, SortedPairs),
    pairs_values(SortedPairs, SortedLessons),
    setup_call_cleanup(
        open(FilePath, write, Stream, [encoding(utf8)]),
        write_schedule_csv(Stream, SortedLessons),
        close(Stream)
    ).

write_schedule_csv(Stream, Lessons) :-
    format(Stream, "group,subject,teacher,day,slot,time,room~n", []),
    forall(
        member(lesson(Group, Subject, Teacher, Day, Slot, Room), Lessons),
        (
            slot(Slot, Time),
            format(
                Stream,
                "~w,~w,~w,~w,~d,~w,~w~n",
                [Group, Subject, Teacher, Day, Slot, Time, Room]
            )
        )
    ).

lesson_key(lesson(Group, _, _, Day, Slot, _), Key) :-
    day_number(Day, DayNum),
    group_order(Group, GroupNum),
    Key is DayNum * 1000 + Slot * 100 + GroupNum.

day_number(monday, 1).
day_number(tuesday, 2).
day_number(wednesday, 3).
day_number(thursday, 4).
day_number(friday, 5).

group_order(se1, 1).
group_order(se2, 2).
group_order(se3, 3).
group_order(se4, 4).
group_order(se5, 5).

generate_and_export_csv(FilePath, Lessons) :-
    generate_schedule(Lessons),
    export_schedule_csv(FilePath, Lessons).

generated_schedule_balanced(Lessons) :-
    forall(
        group(Group),
        (
            findall(DayCount, (day(Day), lessons_count_for(Lessons, Group, Day, DayCount)), DayCounts),
            max_list(DayCounts, MaxPerDay),
            MaxPerDay =< 2,
            count_positive(DayCounts, ActiveDays),
            ActiveDays >= 3
        )
    ).

lessons_count_for(Lessons, Group, Day, Count) :-
    findall(1, member(lesson(Group, _, _, Day, _, _), Lessons), L),
    length(L, Count).

count_positive([], 0).
count_positive([H | T], Count) :-
    count_positive(T, Rest),
    (H > 0 -> Count is Rest + 1 ; Count is Rest).
