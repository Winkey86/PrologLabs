:- module(compare_approaches,
  [ run_comparison/0,
    run_comparison/1
  ]).

:- use_module(inference).
:- use_module(knowledge_base).
:- use_module(library(lists)).

run_comparison :-
  run_comparison('comparison_results.csv').

run_comparison(CsvPath) :-
  evaluation_cases(Cases),
  evaluate_approach(combined, Cases, Combined),
  evaluate_approach(problog, Cases, ProbLogLike),
  evaluate_approach(asp, Cases, AspLike),
  open(CsvPath, write, S),
  write(S, 'approach,accuracy,avg_time_ms,explainability_score\n'),
  write_csv_row(S, Combined),
  write_csv_row(S, ProbLogLike),
  write_csv_row(S, AspLike),
  close(S).

write_csv_row(S, result{approach:A,accuracy:Acc,avg_time_ms:Ms,explainability:Ex}) :-
  format(S, '~w,~4f,~4f,~4f~n', [A, Acc, Ms, Ex]).

evaluation_cases([
  case(overheat_case,
       [engine_temp_high-0.95, coolant_level_low-0.90, fan_not_working-0.88],
       overheating),
  case(alternator_case,
       [battery_voltage_low-0.92, headlights_dim-0.88, engine_stalls-0.72],
       alternator_failure),
  case(battery_case,
       [battery_voltage_low-0.94, starter_clicking-0.91, headlights_dim-0.08],
       battery_failure),
  case(misfire_case,
       [obd_misfire-0.96, rpm_unstable-0.89],
       ignition_misfire),
  case(fuel_case,
       [fuel_consumption_high-0.93, exhaust_black_smoke-0.87],
       fuel_system_fault),
  case(leak_case,
       [coolant_level_low-0.94, engine_temp_high-0.70],
       cooling_system_leak)
]).

evaluate_approach(Approach, Cases, result{
    approach: Approach,
    accuracy: Accuracy,
    avg_time_ms: AvgMs,
    explainability: Explainability
}) :-
  findall(TimeMs-Correct,
          ( member(case(_, Symptoms, Expected), Cases),
            measure_case(Approach, Symptoms, Predicted, TimeMs),
            (Predicted == Expected -> Correct = 1 ; Correct = 0)
          ),
          Samples),
  findall(T, member(T-_, Samples), Times),
  findall(C, member(_-C, Samples), CorrectFlags),
  sum_list(Times, SumTime),
  sum_list(CorrectFlags, SumCorrect),
  length(Cases, N),
  Accuracy is SumCorrect / N,
  AvgMs is SumTime / N,
  explainability_score(Approach, Explainability).

measure_case(Approach, Symptoms, Predicted, TimeMs) :-
  get_time(T0),
  inference:set_case(Symptoms),
  predict(Approach, Predicted),
  get_time(T1),
  inference:clear_case,
  TimeMs is (T1 - T0) * 1000.0.

predict(combined, Predicted) :-
  inference:diagnose_all([Predicted-_|_]).
predict(problog, Predicted) :-
  best_for_mode(problog, Predicted).
predict(asp, Predicted) :-
  best_for_mode(asp, Predicted).

best_for_mode(Mode, Predicted) :-
  findall(F-C,
          inference:diagnosis_confidence_mode(Mode, F, C),
          Pairs),
  predsort(compare_desc, Pairs, [Predicted-_|_]).

compare_desc(Delta, _-C1, _-C2) :-
  ( C1 > C2 -> Delta = (<)
  ; C1 < C2 -> Delta = (>)
  ; Delta = (=)
  ).

explainability_score(combined, 0.95).
explainability_score(problog, 0.72).
explainability_score(asp, 0.81).
