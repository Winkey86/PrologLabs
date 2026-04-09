:- encoding(utf8).
:- begin_tests(lr1_family).
:- ['family.pl'].

test(minimum_people_count) :-
    findall(P, персона(P), People),
    length(People, Count),
    Count >= 15.

test(three_plus_generations) :-
    setof(G, P^поколение(P, G), Gens),
    length(Gens, Count),
    Count >= 4.

test(basic_parent_fact) :-
    родитель(rennala, radahn).

test(base_gender_facts) :-
    мужчина(radahn),
    женщина(ranni).

test(derived_mother_father) :-
    once(мать(rennala, ranni)),
    once(отец(radagon, ranni)).

test(grandparents) :-
    once(дедушка(moon_lord, ranni)),
    once(бабушка(marika, godefroy)).

test(sibling_relations) :-
    once(брат(radahn, ranni)),
    once(сестра(ranni, radahn)).

test(uncle_aunt_relations) :-
    once(дядя(godfrey, malenia)),
    once(тётя(melina, millicent)).

test(recursive_ancestor_descendant) :-
    once(предок(marika, godrick)),
    once(потомок(godrick, marika)).

test(first_cousin_positive) :-
    once(двоюродный_брат(radahn, morgott)).

test(third_cousin_positive) :-
    once(троюродная_сестра(selene, graft_heir)).

test(metadata_presence) :-
    год_рождения(radahn, _),
    место(radahn, _),
    профессия(radahn, _).

test(generation_index) :-
    поколение(primarch_a, 0),
    поколение(ranni, G),
    G > 0.

test(nearest_common_ancestor) :-
    общий_предок(radahn, morgott, numen_matriarch).

test(kinship_degree_graph_distance) :-
    once(степень_родства(ranni, rykard, D)),
    D =:= 2.

test(cycle_detector) :-
    нет_циклов.

test(age_logic_validation) :-
    логичные_возрасты,
    логичные_даты_жизни.

test(ancestor_conflict_detector) :-
    нет_конфликтов_предков.

test(text_generation) :-
    once(описание_родства(radahn, morgott, Text)),
    atom(Text),
    once(sub_atom(Text, _, _, _, 'Radahn')).

test(dot_export_file) :-
    Tmp = 'family_tree_test.dot',
    экспорт_dot(Tmp),
    exists_file(Tmp),
    size_file(Tmp, Size),
    Size > 0,
    delete_file(Tmp).

test(html_svg_export_file) :-
    Tmp = 'family_tree_test.html',
    экспорт_html_svg(Tmp),
    exists_file(Tmp),
    size_file(Tmp, Size),
    Size > 0,
    delete_file(Tmp).

test(all_paths_bonus) :-
    once(все_пути_родства(godrick, radahn, Paths)),
    Paths \= [],
    once(member(Path, Paths)),
    Path = [godrick | _].

:- end_tests(lr1_family).

:- run_tests.
