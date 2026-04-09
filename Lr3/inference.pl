:- module(inference,
  [ set_case/1,
    clear_case/0,
    case_symptom/2,
    diagnosis/2,
    diagnosis_confidence/2,
    diagnosis_confidence_mode/3,
    best_diagnosis/3,
    explain/2,
    diagnose_all/1,
    validate_coverage/2,
    validate_consistency/1,
    perceive/2,
    reason/2,
    act/3,
    react_cycle/3,
    synthetic_case/2,
    export_inference_graph_dot/1,
    export_decision_tree_dot/1
  ]).

:- use_module(knowledge_base).
:- use_module(library(lists)).
:- use_module(library(random)).

:- dynamic case_symptom/2.

clear_case :-
  retractall(case_symptom(_, _)).

set_case(SymptomProbPairs) :-
  clear_case,
  forall(member(S-P, SymptomProbPairs),
         ( knowledge_base:sensor(S),
           number(P), P >= 0.0, P =< 1.0,
           assertz(case_symptom(S, P)) )).

% --- Probability helpers ----------------------------------------------------

sensor_presence(S, Value, present) :-
  case_symptom(S, P),
  knowledge_base:symptom_reliability(S, R),
  Value is max(0.0, min(1.0, P * R)), !.
sensor_presence(_, 0.0, unknown).

sensor_absence(S, Value, naf_true) :-
  \+ case_symptom(S, _),
  % Closed-world default (NAF): if not observed, treat as probably absent.
  Value = 0.70, !.
sensor_absence(S, Value, observed_low) :-
  case_symptom(S, P),
  Value is max(0.0, min(1.0, 1.0 - P)).

multiply_list([], 1.0).
multiply_list([X|Xs], R) :- multiply_list(Xs, R0), R is X * R0.

rule_evidence(Fault, RuleId, RuleScore, rule_trace{
    rule_id: RuleId,
    fault: Fault,
    base_weight: Base,
    positive: PosTrace,
    negative: NegTrace,
    rule_score: RuleScore,
    source: Source
}) :-
  knowledge_base:rule(Fault, RuleId, Base, PosConds, NegConds, Source),
  findall(cond(S, V, Mode),
          (member(S, PosConds), sensor_presence(S, V, Mode)),
          PosTrace),
  findall(cond(S, V, Mode),
          (member(S, NegConds), sensor_absence(S, V, Mode)),
          NegTrace),
  findall(V, member(cond(_, V, _), PosTrace), PosVals),
  findall(V, member(cond(_, V, _), NegTrace), NegVals),
  multiply_list(PosVals, PosMul),
  multiply_list(NegVals, NegMul),
  RuleScore is max(0.0, min(1.0, Base * PosMul * NegMul)).

fault_raw_confidence(Fault, Confidence, RuleTraces) :-
  knowledge_base:prior(Fault, Prior),
  findall(RT,
          (rule_evidence(Fault, _, Score, RT), Score >= 0.05),
          RuleTraces),
  findall(S, (member(RT, RuleTraces), get_dict(rule_score, RT, S)), Scores),
  % Noisy-OR aggregation over activated rules + prior.
  findall(OneMinus, (member(S, Scores), OneMinus is 1.0 - S), OneMinusList),
  multiply_list(OneMinusList, ProductNoSupport),
  Confidence is max(0.0, min(1.0, 1.0 - (1.0 - Prior) * ProductNoSupport)).

% ASP-style contradiction resolution: if mutually exclusive faults are both high,
% keep the one with larger confidence and penalize the other.
resolve_contradictions(Fault, Raw, Adjusted, ConflictInfo) :-
  findall(Other-RawOther,
          ( knowledge_base:exclusive_faults(Fault, Other),
            fault_raw_confidence(Other, RawOther, _),
            RawOther >= 0.45
          ),
          Rivals),
  ( Rivals == [] ->
      Adjusted = Raw,
      ConflictInfo = no_conflict
  ; max_member(_-BestRival, Rivals),
    ( Raw >= BestRival ->
        Adjusted = Raw,
        ConflictInfo = winner(Rivals)
    ; Adjusted is Raw * 0.55,
      ConflictInfo = penalized_by(Rivals)
    )
  ).

diagnosis_confidence(Fault, Confidence) :-
  knowledge_base:fault(Fault),
  fault_raw_confidence(Fault, Raw, _),
  resolve_contradictions(Fault, Raw, Adj, _),
  Confidence is max(0.0, min(1.0, Adj)).

diagnosis_confidence_mode(problog, Fault, Confidence) :-
  knowledge_base:fault(Fault),
  fault_raw_confidence(Fault, Confidence, _).

diagnosis_confidence_mode(asp, Fault, Confidence) :-
  knowledge_base:fault(Fault),
  fault_raw_confidence(Fault, Raw, _),
  ( is_asp_blocked(Fault, Raw) -> Confidence = 0.0 ; Confidence = Raw ).

is_asp_blocked(Fault, Raw) :-
  knowledge_base:exclusive_faults(Fault, Other),
  fault_raw_confidence(Other, OtherRaw, _),
  OtherRaw > Raw,
  OtherRaw >= 0.45.

diagnosis(Fault, explanation{
    confidence: Confidence,
    raw_confidence: Raw,
    conflict_resolution: ConflictInfo,
    rules: RuleTraces,
    command: Command
}) :-
  knowledge_base:fault(Fault),
  fault_raw_confidence(Fault, Raw, RuleTraces),
  resolve_contradictions(Fault, Raw, Confidence, ConflictInfo),
  knowledge_base:command_for_fault(Fault, Command).

explain(Fault, Explanation) :-
  diagnosis(Fault, Explanation).

diagnose_all(Sorted) :-
  findall(F-C,
          diagnosis_confidence(F, C),
          Pairs),
  predsort(compare_desc_confidence, Pairs, Sorted).

compare_desc_confidence(Delta, _-C1, _-C2) :-
  ( C1 > C2 -> Delta = (<)
  ; C1 < C2 -> Delta = (>)
  ; Delta = (=)
  ).

best_diagnosis(Fault, Confidence, Explanation) :-
  diagnose_all([Fault-Confidence|_]),
  diagnosis(Fault, Explanation).

% --- Validation -------------------------------------------------------------

% Coverage: for each fault there must be at least one strong synthetic scenario.
validate_coverage(Covered, Missing) :-
  findall(F,
          ( knowledge_base:fault(F),
            synthetic_case_for_fault(F, Case),
            set_case(Case),
            diagnosis_confidence(F, Conf),
            Conf >= 0.35
          ),
          Covered0),
  sort(Covered0, Covered),
  findall(F,
          ( knowledge_base:fault(F),
            \+ member(F, Covered)
          ),
          Missing),
  clear_case.

validate_consistency(report{
    high_conflict_cases: ConflictCases,
    is_consistent: IsConsistent
}) :-
  findall(case(F1,F2,C1,C2),
          ( synthetic_case(CaseName, Case),
            set_case(Case),
            knowledge_base:exclusive_faults(F1, F2),
            F1 @< F2,
            diagnosis_confidence(F1, C1),
            diagnosis_confidence(F2, C2),
            C1 >= 0.60,
            C2 >= 0.60,
            atom_string(CaseName, _)
          ),
          ConflictCases),
  clear_case,
  ( ConflictCases == [] -> IsConsistent = true ; IsConsistent = false ).

% --- ReAct cycle ------------------------------------------------------------

% Hidden real-state templates (used for Perceive simulation).
state_profile(normal, []).
state_profile(overheat_state, [engine_temp_high-0.92, coolant_level_low-0.88, fan_not_working-0.80]).
state_profile(alt_state, [battery_voltage_low-0.90, headlights_dim-0.86, engine_stalls-0.65]).
state_profile(battery_state, [battery_voltage_low-0.92, starter_clicking-0.88]).
state_profile(misfire_state, [obd_misfire-0.95, rpm_unstable-0.84, engine_stalls-0.50]).
state_profile(fuel_state, [fuel_consumption_high-0.90, exhaust_black_smoke-0.87, rpm_unstable-0.60]).
state_profile(coolant_leak_state, [coolant_level_low-0.93, engine_temp_high-0.70]).

next_state(normal, overheat_state).
next_state(overheat_state, alt_state).
next_state(alt_state, battery_state).
next_state(battery_state, misfire_state).
next_state(misfire_state, fuel_state).
next_state(fuel_state, coolant_leak_state).
next_state(coolant_leak_state, normal).

perceive(State, Observations) :-
  state_profile(State, Base),
  knowledge_base:all_sensors(Sensors),
  findall(S-P,
          ( member(S, Sensors),
            perceive_one_sensor(S, Base, P)
          ),
          Raw),
  include(nonzero_prob, Raw, Observations).

perceive_one_sensor(S, Base, POut) :-
  ( member(S-PBase, Base) -> BaseP = PBase ; BaseP = 0.05 ),
  random(Noise),
  random(MissRnd),
  NoiseCentered is (Noise - 0.5) * 0.20,
  P0 is max(0.0, min(1.0, BaseP + NoiseCentered)),
  ( MissRnd < 0.10 -> POut = 0.0 ; POut = P0 ).

nonzero_prob(_-P) :- P > 0.01.

reason(Observations, decision{
    fault: Fault,
    confidence: Confidence,
    explanation: Explanation
}) :-
  set_case(Observations),
  best_diagnosis(Fault, Confidence, Explanation).

act(Iter, Decision, action{
    iteration: Iter,
    command: Command,
    severity: Severity
}) :-
  get_dict(fault, Decision, Fault),
  get_dict(confidence, Decision, C),
  knowledge_base:command_for_fault(Fault, Command),
  ( C >= 0.75 -> Severity = high
  ; C >= 0.50 -> Severity = medium
  ; Severity = low
  ).

react_cycle(Iterations, Seed, Log) :-
  set_random(seed(Seed)),
  react_cycle_(Iterations, normal, 1, [], Rev),
  reverse(Rev, Log),
  clear_case.

react_cycle_(Max, _, I, Acc, Acc) :- I > Max, !.
react_cycle_(Max, State, I, Acc, Log) :-
  perceive(State, Obs),
  reason(Obs, Decision),
  act(I, Decision, Action),
  get_dict(command, Action, Cmd),
  get_dict(severity, Action, Sev),
  get_dict(fault, Decision, F),
  get_dict(confidence, Decision, C),
  Entry = react_log{iteration:I, state:State, diagnosed_fault:F, confidence:C,
                    severity:Sev, command:Cmd, observations:Obs},
  next_state(State, Next),
  I2 is I + 1,
  react_cycle_(Max, Next, I2, [Entry|Acc], Log).

% --- Synthetic cases for tests/validation ----------------------------------

synthetic_case_for_fault(overheating,
  [engine_temp_high-0.95, coolant_level_low-0.90, fan_not_working-0.88]).
synthetic_case_for_fault(alternator_failure,
  [battery_voltage_low-0.92, headlights_dim-0.85, engine_stalls-0.70]).
synthetic_case_for_fault(battery_failure,
  [battery_voltage_low-0.94, starter_clicking-0.90]).
synthetic_case_for_fault(ignition_misfire,
  [obd_misfire-0.96, rpm_unstable-0.90]).
synthetic_case_for_fault(fuel_system_fault,
  [fuel_consumption_high-0.93, exhaust_black_smoke-0.88]).
synthetic_case_for_fault(cooling_system_leak,
  [coolant_level_low-0.92, engine_temp_high-0.72]).

synthetic_case(c_overheating, [engine_temp_high-0.94, coolant_level_low-0.90, fan_not_working-0.84]).
synthetic_case(c_alternator, [battery_voltage_low-0.90, headlights_dim-0.84, engine_stalls-0.63]).
synthetic_case(c_battery, [battery_voltage_low-0.91, starter_clicking-0.88, headlights_dim-0.10]).
synthetic_case(c_misfire, [obd_misfire-0.95, rpm_unstable-0.86]).
synthetic_case(c_fuel, [fuel_consumption_high-0.92, exhaust_black_smoke-0.90]).
synthetic_case(c_contradict, [battery_voltage_low-0.90, headlights_dim-0.83, starter_clicking-0.85]).

% --- Visualizations ---------------------------------------------------------

export_inference_graph_dot(File) :-
  open(File, write, S),
  write(S, 'digraph inference {\n'),
  write(S, '  rankdir=LR;\n'),
  write(S, '  node [shape=box, style=rounded];\n'),
  forall(knowledge_base:rule(F, RuleId, Base, Pos, Neg, _),
         ( format(S, '  ~w [label="~w\\nbase=~2f", shape=oval, style=filled, fillcolor=lightgray];~n', [RuleId, RuleId, Base]),
           forall(member(P, Pos), format(S, '  ~w -> ~w [label="+"];~n', [P, RuleId])),
           forall(member(N, Neg), format(S, '  ~w -> ~w [label="NAF", style=dashed];~n', [N, RuleId])),
           format(S, '  ~w -> ~w [color=blue];~n', [RuleId, F])
         )),
  write(S, '}\n'),
  close(S).

export_decision_tree_dot(File) :-
  open(File, write, S),
  write(S, 'digraph decision_tree {\n'),
  write(S, '  node [shape=box];\n'),
  write(S, '  root [label="Start diagnosis"];\n'),
  write(S, '  t1 [label="engine_temp_high?"];\n'),
  write(S, '  t2 [label="battery_voltage_low?"];\n'),
  write(S, '  t3 [label="obd_misfire?"];\n'),
  write(S, '  t4 [label="fuel_consumption_high?"];\n'),
  write(S, '  root -> t1; root -> t2; root -> t3; root -> t4;\n'),
  write(S, '  t1 -> overheating [label="yes"];\n'),
  write(S, '  t1 -> cooling_system_leak [label="yes + coolant_low"];\n'),
  write(S, '  t2 -> alternator_failure [label="yes + lights_dim"];\n'),
  write(S, '  t2 -> battery_failure [label="yes + starter_clicking"];\n'),
  write(S, '  t3 -> ignition_misfire [label="yes"];\n'),
  write(S, '  t4 -> fuel_system_fault [label="yes + black_smoke"];\n'),
  write(S, '}\n'),
  close(S).
