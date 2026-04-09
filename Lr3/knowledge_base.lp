% ASP model (clingo syntax) for conflict resolution.
% One scenario is encoded as observed/1 facts.

% Example scenario:
observed(engine_temp_high).
observed(coolant_level_low).
observed(fan_not_working).

% Closed world: everything not observed is false.
{true_sym(S)} :- observed(S).

fault(overheating;alternator_failure;battery_failure;ignition_misfire;fuel_system_fault;cooling_system_leak).

diag(overheating) :- observed(engine_temp_high), observed(coolant_level_low), observed(fan_not_working).
diag(overheating) :- observed(engine_temp_high), observed(oil_pressure_low).

diag(alternator_failure) :- observed(battery_voltage_low), observed(headlights_dim).
diag(alternator_failure) :- observed(battery_voltage_low), observed(engine_stalls).

diag(battery_failure) :- observed(battery_voltage_low), observed(starter_clicking), not observed(headlights_dim).

diag(ignition_misfire) :- observed(obd_misfire), observed(rpm_unstable).
diag(ignition_misfire) :- observed(obd_misfire), observed(engine_stalls).

diag(fuel_system_fault) :- observed(fuel_consumption_high), observed(exhaust_black_smoke).
diag(fuel_system_fault) :- observed(rpm_unstable), observed(fuel_consumption_high), not observed(obd_misfire).

diag(cooling_system_leak) :- observed(coolant_level_low), observed(engine_temp_high), not observed(fan_not_working).
diag(cooling_system_leak) :- observed(coolant_level_low).

% Contradictions: choose one of mutually exclusive diagnoses.
:- diag(alternator_failure), diag(battery_failure), prefer_battery.
:- diag(alternator_failure), diag(battery_failure), prefer_alternator.

% Preferences (proxy for probabilities, can be supplied from external scoring).
prefer_alternator :- observed(headlights_dim), observed(engine_stalls).
prefer_battery :- observed(starter_clicking), not observed(headlights_dim).

#show diag/1.
