:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

/*
  ЛР1: Генеалогические отношения и рекурсивный вывод
  Предметная область: семейное древо Elden Ring (с расширением для сложных степеней родства)
*/

% -----------------------------------------------------------------------------
% БАЗА ПЕРСОН
% -----------------------------------------------------------------------------

персона(primarch_a).
персона(star_queen).
персона(numen_matriarch).
персона(numen_lord).
персона(badlands_warrior).
персона(moon_lord).
персона(wild_huntress).

персона(rennala).
персона(rellana).
персона(radagon).
персона(marika).
персона(godfrey).
персона(maliketh).

персона(ranni).
персона(radahn).
персона(rykard).
персона(mohg).
персона(morgott).
персона(godwyn).
персона(nepheli).

персона(malenia).
персона(miquella).
персона(melina).
персона(messmer).
персона(godefroy).
персона(godrick).
персона(millicent).
персона(st_trina).

% Дополнительные потомки для корректных положительных примеров троюродного родства.
персона(graft_heir).
персона(sanguine_heir).
персона(crimson_knight).
персона(selene).

% ЧЕЛОВЕКО-ЧИТАЕМЫЕ ИМЕНА
имя(primarch_a, 'Primarch A').
имя(star_queen, 'Star Queen').
имя(numen_matriarch, 'Numen Matriarch').
имя(numen_lord, 'Numen Lord').
имя(badlands_warrior, 'Badlands Warrior').
имя(moon_lord, 'Moon Lord').
имя(wild_huntress, 'Wild Huntress').

имя(rennala, 'Rennala, Queen of the Full Moon').
имя(rellana, 'Rellana, Twin Moon Knight').
имя(radagon, 'Radagon of the Golden Order').
имя(marika, 'Queen Marika').
имя(godfrey, 'Godfrey / Hoarah Loux').
имя(maliketh, 'Maliketh the Black Blade').

имя(ranni, 'Ranni the Witch').
имя(radahn, 'Starscourge Radahn').
имя(rykard, 'Rykard, Lord of Blasphemy').
имя(mohg, 'Mohg, Lord of Blood').
имя(morgott, 'Morgott / Margit').
имя(godwyn, 'Godwyn the Golden').
имя(nepheli, 'Nepheli Loux').

имя(malenia, 'Malenia, Blade of Miquella').
имя(miquella, 'Miquella').
имя(melina, 'Melina').
имя(messmer, 'Messmer the Impaler').
имя(godefroy, 'Godefroy the Grafted').
имя(godrick, 'Godrick the Grafted').
имя(millicent, 'Millicent').
имя(st_trina, 'St. Trina').

имя(graft_heir, 'Graft Heir').
имя(sanguine_heir, 'Sanguine Heir').
имя(crimson_knight, 'Crimson Knight').
имя(selene, 'Selene of the Dynasty').

% ПОЛ
мужчина(primarch_a).
мужчина(numen_lord).
мужчина(badlands_warrior).
мужчина(moon_lord).
мужчина(radagon).
мужчина(godfrey).
мужчина(maliketh).
мужчина(radahn).
мужчина(rykard).
мужчина(mohg).
мужчина(morgott).
мужчина(godwyn).
мужчина(miquella).
мужчина(messmer).
мужчина(godefroy).
мужчина(godrick).
мужчина(graft_heir).
мужчина(sanguine_heir).
мужчина(crimson_knight).

женщина(star_queen).
женщина(numen_matriarch).
женщина(wild_huntress).
женщина(rennala).
женщина(rellana).
женщина(marika).
женщина(ranni).
женщина(nepheli).
женщина(malenia).
женщина(melina).
женщина(millicent).
женщина(st_trina).
женщина(selene).

% -----------------------------------------------------------------------------
% РОДСТВЕННЫЕ ФАКТЫ
% -----------------------------------------------------------------------------

% Верхний уровень дерева.
родитель(primarch_a, moon_lord).
родитель(star_queen, moon_lord).

родитель(primarch_a, numen_matriarch).
родитель(star_queen, numen_matriarch).

родитель(primarch_a, badlands_warrior).
родитель(wild_huntress, badlands_warrior).

% Поколение королев.
родитель(moon_lord, rennala).
родитель(star_queen, rennala).
родитель(moon_lord, rellana).
родитель(star_queen, rellana).

% Полусиблинги из описания дерева: Марика и Годфри.
родитель(numen_matriarch, marika).
родитель(numen_lord, marika).
родитель(numen_matriarch, radagon).
родитель(numen_matriarch, godfrey).
родитель(badlands_warrior, godfrey).

% Линия Реннала + Радагон.
родитель(rennala, ranni).
родитель(radagon, ranni).
родитель(rennala, radahn).
родитель(radagon, radahn).
родитель(rennala, rykard).
родитель(radagon, rykard).

% Линия Марика + Годфри.
родитель(marika, mohg).
родитель(godfrey, mohg).
родитель(marika, morgott).
родитель(godfrey, morgott).
родитель(marika, godwyn).
родитель(godfrey, godwyn).
родитель(godfrey, nepheli).

% Линия Марика + Радагон.
родитель(marika, malenia).
родитель(radagon, malenia).
родитель(marika, miquella).
родитель(radagon, miquella).
родитель(marika, melina).
родитель(radagon, melina).
родитель(marika, messmer).
родитель(radagon, messmer).

% Потомки из дерева и расширение для глубины.
родитель(godwyn, godefroy).
родитель(godefroy, godrick).
родитель(godrick, graft_heir).

родитель(malenia, millicent).
родитель(miquella, st_trina).

родитель(mohg, sanguine_heir).
родитель(sanguine_heir, crimson_knight).
родитель(crimson_knight, selene).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 1: БАЗОВЫЕ И ПРОИЗВОДНЫЕ ОТНОШЕНИЯ
% -----------------------------------------------------------------------------

мать(M, C) :-
    женщина(M),
    родитель(M, C).

отец(F, C) :-
    мужчина(F),
    родитель(F, C).

брат(B, X) :-
    мужчина(B),
    B \= X,
    родитель(P, B),
    родитель(P, X).

сестра(S, X) :-
    женщина(S),
    S \= X,
    родитель(P, S),
    родитель(P, X).

дедушка(GF, X) :-
    мужчина(GF),
    родитель(GF, P),
    родитель(P, X).

бабушка(GM, X) :-
    женщина(GM),
    родитель(GM, P),
    родитель(P, X).

дядя(U, X) :-
    мужчина(U),
    родитель(P, X),
    брат(U, P).

тётя(A, X) :-
    женщина(A),
    родитель(P, X),
    сестра(A, P).

% Вариант без "ё" для совместимости в некоторых REPL.
тетя(A, X) :- тётя(A, X).

% Рекурсия предок/потомок.
предок(A, X) :-
    родитель(A, X).
предок(A, X) :-
    родитель(A, P),
    предок(P, X).

потомок(D, A) :-
    предок(A, D).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 1: СЛОЖНЫЕ РОДСТВА
% -----------------------------------------------------------------------------

% Глубина до предка.
глубина_до_предка(X, A, 1) :-
    родитель(A, X).
глубина_до_предка(X, A, D) :-
    родитель(P, X),
    глубина_до_предка(P, A, D0),
    D is D0 + 1.

% Общий предок на одинаковой глубине и без более близкого общего предка.
общий_предок_на_глубине(X, Y, A, D) :-
    X \= Y,
    глубина_до_предка(X, A, D),
    глубина_до_предка(Y, A, D),
    \+ (
        D1 is D - 1,
        D1 >= 1,
        глубина_до_предка(X, A1, D1),
        глубина_до_предка(Y, A1, D1)
    ).

двоюродный_брат(B, X) :-
    мужчина(B),
    B \= X,
    общий_предок_на_глубине(B, X, _, 2).

троюродная_сестра(S, X) :-
    женщина(S),
    S \= X,
    общий_предок_на_глубине(S, X, _, 4).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 2: МЕТАДАННЫЕ
% -----------------------------------------------------------------------------

% Условные годы для проверки логики возрастов.
год_рождения(primarch_a, 850).
год_рождения(star_queen, 860).
год_рождения(numen_matriarch, 890).
год_рождения(numen_lord, 885).
год_рождения(badlands_warrior, 900).
год_рождения(moon_lord, 915).
год_рождения(wild_huntress, 880).

год_рождения(rennala, 940).
год_рождения(rellana, 944).
год_рождения(radagon, 935).
год_рождения(marika, 950).
год_рождения(godfrey, 955).
год_рождения(maliketh, 930).

год_рождения(ranni, 975).
год_рождения(radahn, 978).
год_рождения(rykard, 982).
год_рождения(mohg, 980).
год_рождения(morgott, 983).
год_рождения(godwyn, 986).
год_рождения(nepheli, 1002).

год_рождения(malenia, 990).
год_рождения(miquella, 991).
год_рождения(melina, 995).
год_рождения(messmer, 994).
год_рождения(godefroy, 1008).
год_рождения(godrick, 1033).
год_рождения(millicent, 1012).
год_рождения(st_trina, 1010).

год_рождения(graft_heir, 1058).
год_рождения(sanguine_heir, 1011).
год_рождения(crimson_knight, 1038).
год_рождения(selene, 1065).

год_смерти(primarch_a, 980).
год_смерти(star_queen, 992).
год_смерти(numen_lord, 1010).
год_смерти(badlands_warrior, 1018).
год_смерти(moon_lord, 1026).
год_смерти(godwyn, 1022).
год_смерти(godefroy, 1066).

место(primarch_a, 'Lands Between').
место(star_queen, 'Lands Between').
место(numen_matriarch, 'Erdtree Sanctum').
место(numen_lord, 'Erdtree Sanctum').
место(badlands_warrior, 'Badlands').
место(wild_huntress, 'Badlands').
место(moon_lord, 'Liurnia').
место(rennala, 'Raya Lucaria').
место(rellana, 'Castle Ensis').
место(radagon, 'Leyndell').
место(marika, 'Leyndell').
место(godfrey, 'Leyndell').
место(maliketh, 'Farum Azula').
место(ranni, 'Liurnia').
место(radahn, 'Caelid').
место(rykard, 'Mt. Gelmir').
место(mohg, 'Mohgwyn Palace').
место(morgott, 'Leyndell').
место(godwyn, 'Leyndell').
место(nepheli, 'Roundtable Hold').
место(malenia, 'Elphael').
место(miquella, 'Haligtree').
место(melina, 'Lands Between').
место(messmer, 'Shadow Keep').
место(godefroy, 'Golden Lineage Keep').
место(godrick, 'Stormveil').
место(millicent, 'Caelid').
место(st_trina, 'Haligtree').
место(graft_heir, 'Stormveil').
место(sanguine_heir, 'Mohgwyn Palace').
место(crimson_knight, 'Mohgwyn Palace').
место(selene, 'Mohgwyn Palace').

профессия(primarch_a, 'ancient ruler').
профессия(star_queen, 'ancient ruler').
профессия(numen_matriarch, 'numen matriarch').
профессия(numen_lord, 'numen lord').
профессия(badlands_warrior, 'chieftain').
профессия(wild_huntress, 'huntress').
профессия(moon_lord, 'moon sovereign').
профессия(rennala, 'queen and sorceress').
профессия(rellana, 'knight').
профессия(radagon, 'elden lord').
профессия(marika, 'goddess').
профессия(godfrey, 'warrior lord').
профессия(maliketh, 'shadow guardian').
профессия(ranni, 'witch').
профессия(radahn, 'general').
профессия(rykard, 'praetor').
профессия(mohg, 'dynasty lord').
профессия(morgott, 'omen king').
профессия(godwyn, 'prince').
профессия(nepheli, 'warrior').
профессия(malenia, 'blade').
профессия(miquella, 'empyrean').
профессия(melina, 'guide').
профессия(messmer, 'impaler').
профессия(godefroy, 'warlord').
профессия(godrick, 'demigod').
профессия(millicent, 'wanderer').
профессия(st_trina, 'mystic').
профессия(graft_heir, 'noble').
профессия(sanguine_heir, 'noble').
профессия(crimson_knight, 'knight').
профессия(selene, 'seer').

% -----------------------------------------------------------------------------
% УРОВЕНЬ 2: АНАЛИТИКА
% -----------------------------------------------------------------------------

корень(R) :-
    персона(R),
    \+ родитель(_, R).

% Поколение от ближайшего корня: корень = 0.
поколение(X, G) :-
    setof(D, глубина_от_корня(X, D), [G | _]).

глубина_от_корня(X, 0) :-
    корень(X).
глубина_от_корня(X, D) :-
    родитель(P, X),
    глубина_от_корня(P, D0),
    D is D0 + 1.

% Ближайший общий предок по минимуму суммы глубин.
общий_предок(X, Y, A) :-
    X \= Y,
    setof(Sum-A0,
          D1^D2^(глубина_до_предка(X, A0, D1), глубина_до_предка(Y, A0, D2), Sum is D1 + D2),
          [_-A | _]).

% Граф родства для расстояния.
ребро_родства(X, Y) :- родитель(X, Y).
ребро_родства(X, Y) :- родитель(Y, X).

% Кратчайшее расстояние в графе родитель-ребенок.
степень_родства(X, Y, D) :-
    bfs_расстояние([[X]], Y, RevPath),
    reverse(RevPath, Path),
    length(Path, L),
    D is L - 1.

bfs_расстояние([[Y | Rest] | _], Y, [Y | Rest]).
bfs_расстояние([Path | Queue], Y, Result) :-
    Path = [Current | _],
    findall([Next | Path],
            (ребро_родства(Current, Next), \+ memberchk(Next, Path)),
            NewPaths),
    append(Queue, NewPaths, NextQueue),
    bfs_расстояние(NextQueue, Y, Result).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 2: ВАЛИДАЦИЯ
% -----------------------------------------------------------------------------

% Циклов нет, если никто не является предком самого себя.
нет_циклов :-
    \+ (персона(P), предок(P, P)).

% Родитель обязан быть старше ребенка.
логичные_возрасты :-
    forall(родитель(P, C),
           (год_рождения(P, YP), год_рождения(C, YC), YP < YC)).

% Персона не может быть своим предком (дублируем как отдельный предикат ТЗ).
нет_конфликтов_предков :-
    \+ (персона(P), предок(P, P)).

% Дополнительная проверка целостности дат.
логичные_даты_жизни :-
    forall(год_смерти(P, YD),
           (год_рождения(P, YB), YD > YB)).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 3: АВТОГЕНЕРАЦИЯ ОПИСАНИЙ
% -----------------------------------------------------------------------------

описание_родства(X, Y, Text) :-
    X \= Y,
    имя(X, XN),
    имя(Y, YN),
    двоюродный_брат(X, Y),
    общий_предок(X, Y, A),
    имя(A, AN),
    !,
    format(atom(Text), '~w — двоюродный брат ~w по линии общего предка ~w.', [XN, YN, AN]).
описание_родства(X, Y, Text) :-
    X \= Y,
    имя(X, XN),
    имя(Y, YN),
    троюродная_сестра(X, Y),
    общий_предок(X, Y, A),
    имя(A, AN),
    !,
    format(atom(Text), '~w — троюродная сестра ~w по линии общего предка ~w.', [XN, YN, AN]).
описание_родства(X, Y, Text) :-
    X \= Y,
    имя(X, XN),
    имя(Y, YN),
    описание_типа(X, Y, Rel),
    format(atom(Text), '~w — ~w ~w.', [XN, Rel, YN]).

описание_типа(X, Y, 'мать') :- мать(X, Y), !.
описание_типа(X, Y, 'отец') :- отец(X, Y), !.
описание_типа(X, Y, 'дедушка') :- дедушка(X, Y), !.
описание_типа(X, Y, 'бабушка') :- бабушка(X, Y), !.
описание_типа(X, Y, 'брат') :- брат(X, Y), !.
описание_типа(X, Y, 'сестра') :- сестра(X, Y), !.
описание_типа(X, Y, 'дядя') :- дядя(X, Y), !.
описание_типа(X, Y, 'тётя') :- тётя(X, Y), !.
описание_типа(X, Y, RelText) :-
    степень_родства(X, Y, D),
    format(atom(RelText), 'родственник степени ~d для', [D]).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 3: ЭКСПОРТ В DOT
% -----------------------------------------------------------------------------

экспорт_dot(File) :-
    open(File, write, Stream, [encoding(utf8)]),
    format(Stream, 'digraph FamilyTree {~n', []),
    format(Stream, '  rankdir=TB;~n', []),
    format(Stream, '  node [shape=box, style="rounded,filled", fillcolor="#F4F8FF", fontname="Helvetica"];~n', []),
    forall(персона(P),
           (имя(P, Label), format(Stream, '  "~w" [label="~w"];~n', [P, Label]))),
    forall(родитель(Parent, Child),
           format(Stream, '  "~w" -> "~w";~n', [Parent, Child])),
    format(Stream, '}~n', []),
    close(Stream).

% -----------------------------------------------------------------------------
% УРОВЕНЬ 3: HTML + EMBEDDED SVG
% -----------------------------------------------------------------------------

экспорт_html_svg(File) :-
    позиции_узлов(Pos),
    open(File, write, Stream, [encoding(utf8)]),
    format(Stream, '<!DOCTYPE html>~n<html lang="ru">~n<head>~n<meta charset="UTF-8"/>~n', []),
    format(Stream, '<title>Elden Ring Family Tree</title>~n', []),
    format(Stream, '<style>body{font-family:Arial,sans-serif;background:#f7f8fc;margin:0;padding:16px;}svg{background:#fff;border:1px solid #ccd;} .n{fill:#eef3ff;stroke:#456;stroke-width:1.2;} .t{font-size:11px;fill:#112;} .e{stroke:#889;stroke-width:1.1;}</style>~n', []),
    format(Stream, '</head>~n<body>~n<h2>Elden Ring Family Tree (Prolog export)</h2>~n', []),
    format(Stream, '<svg width="2400" height="1400" viewBox="0 0 2400 1400" xmlns="http://www.w3.org/2000/svg">~n', []),
    вывести_ребра_svg(Stream, Pos),
    вывести_узлы_svg(Stream, Pos),
    format(Stream, '</svg>~n</body>~n</html>~n', []),
    close(Stream).

позиции_узлов(Pos) :-
    findall(P, персона(P), Persons),
    findall(G-P, (member(P, Persons), поколение(P, G)), GPairs),
    sort(GPairs, Sorted),
    сгруппировать_по_поколению(Sorted, Groups),
    собрать_позиции(Groups, 0, [], Pos).

сгруппировать_по_поколению([], []).
сгруппировать_по_поколению([G-P | T], [G-[P | Ps] | Rest]) :-
    взять_тот_же_уровень(T, G, Ps, Tail),
    сгруппировать_по_поколению(Tail, Rest).

взять_тот_же_уровень([G-P | T], G, [P | Ps], Tail) :- !,
    взять_тот_же_уровень(T, G, Ps, Tail).
взять_тот_же_уровень(Tail, _, [], Tail).

собрать_позиции([], _, Acc, Pos) :- reverse(Acc, Pos).
собрать_позиции([G-People | T], _, Acc, Pos) :-
    length(People, N),
    Y is 80 + G * 130,
    start_x(N, StartX),
    позиции_уровня(People, StartX, Y, LevelPos),
    append(LevelPos, Acc, NextAcc),
    собрать_позиции(T, G, NextAcc, Pos).

start_x(N, X) :-
    X is max(60, 1200 - (N * 95)).

позиции_уровня([], _, _, []).
позиции_уровня([P | T], X, Y, [pos(P, X, Y) | Rest]) :-
    X1 is X + 190,
    позиции_уровня(T, X1, Y, Rest).

коорд(P, Pos, X, Y) :- member(pos(P, X, Y), Pos).

вывести_ребра_svg(Stream, Pos) :-
    forall(родитель(Parent, Child),
           (
               коорд(Parent, Pos, X1, Y1),
               коорд(Child, Pos, X2, Y2),
               X1m is X1 + 75,
               Y1m is Y1 + 50,
               X2m is X2 + 75,
               format(Stream, '<line class="e" x1="~w" y1="~w" x2="~w" y2="~w"/>~n', [X1m, Y1m, X2m, Y2])
           )).

вывести_узлы_svg(Stream, Pos) :-
    forall(member(pos(P, X, Y), Pos),
           (
               имя(P, Label),
               format(Stream, '<rect class="n" x="~w" y="~w" width="150" height="50" rx="8" ry="8"/>~n', [X, Y]),
               TX is X + 6,
               TY is Y + 27,
               format(Stream, '<text class="t" x="~w" y="~w">~w</text>~n', [TX, TY, Label])
           )).

% -----------------------------------------------------------------------------
% БОНУС: ПОИСК ВСЕХ ПУТЕЙ РОДСТВА
% -----------------------------------------------------------------------------

все_пути_родства(X, Y, Paths) :-
    findall(Path, путь_без_циклов(X, Y, [X], Path), Raw),
    sort(Raw, Paths).

путь_без_циклов(Y, Y, Visited, Path) :-
    reverse(Visited, Path).
путь_без_циклов(X, Y, Visited, Path) :-
    ребро_родства(X, Next),
    \+ memberchk(Next, Visited),
    путь_без_циклов(Next, Y, [Next | Visited], Path).
