:- begin_tests(lr3_ne_factors).

:- use_module(knowledge_base).
:- use_module(inference).
:- use_module(compare_approaches).

setup_case(Symptoms) :- inference:set_case(Symptoms).
cleanup_case :- inference:clear_case.

test(domain_size_sensors) :-
  findall(S, knowledge_base:sensor(S), Sensors),
  length(Sensors, N),
  N >= 10.

test(domain_size_faults) :-
  findall(F, knowledge_base:fault(F), Faults),
  length(Faults, N),
  N >= 5.

test(case_overheating_best,
     [setup(setup_case([engine_temp_high-0.95, coolant_level_low-0.90, fan_not_working-0.88])),
      cleanup(cleanup_case),
      true(Fault == overheating)]) :-
  inference:best_diagnosis(Fault, _, _).

test(case_alternator_best,
     [setup(setup_case([battery_voltage_low-0.92, headlights_dim-0.87, engine_stalls-0.68])),
      cleanup(cleanup_case),
      true(Fault == alternator_failure)]) :-
  inference:best_diagnosis(Fault, _, _).

test(case_battery_best,
     [setup(setup_case([battery_voltage_low-0.93, starter_clicking-0.91, headlights_dim-0.06])),
      cleanup(cleanup_case),
      true(Fault == battery_failure)]) :-
  inference:best_diagnosis(Fault, _, _).

test(case_misfire_best,
     [setup(setup_case([obd_misfire-0.97, rpm_unstable-0.88])),
      cleanup(cleanup_case),
      true(Fault == ignition_misfire)]) :-
  inference:best_diagnosis(Fault, _, _).

test(case_fuel_best,
     [setup(setup_case([fuel_consumption_high-0.94, exhaust_black_smoke-0.91])),
      cleanup(cleanup_case),
      true(Fault == fuel_system_fault)]) :-
  inference:best_diagnosis(Fault, _, _).

test(diagnosis_has_explanation,
     [setup(setup_case([engine_temp_high-0.90, coolant_level_low-0.85])),
      cleanup(cleanup_case)]) :-
  inference:diagnosis(cooling_system_leak, Expl),
  get_dict(rules, Expl, Rules),
  get_dict(confidence, Expl, C),
  Rules \= [],
  C > 0.05.

test(coverage_validation_full) :-
  inference:validate_coverage(Covered, Missing),
  Covered \= [],
  Missing == [].

test(consistency_validation_flag) :-
  inference:validate_consistency(Report),
  Report = report{is_consistent: IsConsistent, high_conflict_cases: Cases},
  ( IsConsistent == true -> Cases == [] ; Cases \= [] ).

test(react_cycle_runs) :-
  inference:react_cycle(8, 42, Log),
  length(Log, 8),
  Log = [First|_],
  get_dict(iteration, First, 1),
  get_dict(diagnosed_fault, First, _),
  get_dict(confidence, First, _),
  get_dict(observations, First, _).

test(export_visualization_files,
     [cleanup((exists_file('inference_graph.dot') -> delete_file('inference_graph.dot') ; true,
               exists_file('decision_tree.dot') -> delete_file('decision_tree.dot') ; true))]) :-
  inference:export_inference_graph_dot('inference_graph.dot'),
  inference:export_decision_tree_dot('decision_tree.dot'),
  exists_file('inference_graph.dot'),
  exists_file('decision_tree.dot').

test(comparison_csv_generated,
     [cleanup((exists_file('comparison_results.csv') -> delete_file('comparison_results.csv') ; true))]) :-
  compare_approaches:run_comparison('comparison_results.csv'),
  exists_file('comparison_results.csv').

:- end_tests(lr3_ne_factors).

:- initialization(main, main).

main :-
  run_tests.
