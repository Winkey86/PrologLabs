:- module(knowledge_base,
  [ sensor/1,
    fault/1,
    prior/2,
    symptom_reliability/2,
    rule/6,
    exclusive_faults/2,
    command_for_fault/2,
    all_sensors/1,
    all_faults/1
  ]).

% Domain: vehicle technical diagnostics.
% 12 sensor entities (minimum 10 required by assignment).

sensor(engine_temp_high).
sensor(oil_pressure_low).
sensor(battery_voltage_low).
sensor(starter_clicking).
sensor(headlights_dim).
sensor(rpm_unstable).
sensor(fuel_consumption_high).
sensor(exhaust_black_smoke).
sensor(coolant_level_low).
sensor(fan_not_working).
sensor(obd_misfire).
sensor(engine_stalls).

% 6 fault classes (minimum 5 required).
fault(overheating).
fault(alternator_failure).
fault(battery_failure).
fault(ignition_misfire).
fault(fuel_system_fault).
fault(cooling_system_leak).

% Priors are low because failures are relatively rare in generic traffic.
prior(overheating, 0.08).
prior(alternator_failure, 0.06).
prior(battery_failure, 0.07).
prior(ignition_misfire, 0.05).
prior(fuel_system_fault, 0.05).
prior(cooling_system_leak, 0.04).

% Sensor confidence/reliability used in probability aggregation.
symptom_reliability(engine_temp_high, 0.95).
symptom_reliability(oil_pressure_low, 0.90).
symptom_reliability(battery_voltage_low, 0.92).
symptom_reliability(starter_clicking, 0.80).
symptom_reliability(headlights_dim, 0.85).
symptom_reliability(rpm_unstable, 0.88).
symptom_reliability(fuel_consumption_high, 0.78).
symptom_reliability(exhaust_black_smoke, 0.82).
symptom_reliability(coolant_level_low, 0.90).
symptom_reliability(fan_not_working, 0.87).
symptom_reliability(obd_misfire, 0.96).
symptom_reliability(engine_stalls, 0.84).

% Rule(Fault, RuleId, BaseWeight, PositiveConditions, NegativeConditions, SourceText).
% NegativeConditions are interpreted by NAF (closed-world default).

rule(overheating, r_ovh_1, 0.85,
     [engine_temp_high, coolant_level_low, fan_not_working],
     [],
     'Engine temperature high + low coolant + fan anomaly -> overheating').

rule(overheating, r_ovh_2, 0.73,
     [engine_temp_high, oil_pressure_low],
     [],
     'High temperature with low oil pressure indicates thermal overload').

rule(alternator_failure, r_alt_1, 0.80,
     [battery_voltage_low, headlights_dim],
     [],
     'Low battery voltage and dim lights suggest alternator undercharge').

rule(alternator_failure, r_alt_2, 0.69,
     [battery_voltage_low, engine_stalls],
     [],
     'Voltage drop with stalls under load indicates alternator issue').

rule(battery_failure, r_bat_1, 0.77,
     [battery_voltage_low, starter_clicking],
     [headlights_dim],
     'Low voltage + clicking starter while lights are not dim points to battery degradation').

rule(battery_failure, r_bat_2, 0.64,
     [battery_voltage_low],
     [engine_stalls],
     'Low voltage without frequent stalls typically means battery wear').

rule(ignition_misfire, r_ign_1, 0.88,
     [obd_misfire, rpm_unstable],
     [],
     'OBD misfire + unstable RPM indicates ignition subsystem fault').

rule(ignition_misfire, r_ign_2, 0.72,
     [obd_misfire, engine_stalls],
     [],
     'Misfire DTC with intermittent stalls indicates coil/plug issue').

rule(fuel_system_fault, r_fuel_1, 0.82,
     [fuel_consumption_high, exhaust_black_smoke],
     [],
     'High fuel consumption and black smoke indicate rich mixture/fuel path fault').

rule(fuel_system_fault, r_fuel_2, 0.68,
     [rpm_unstable, fuel_consumption_high],
     [obd_misfire],
     'Unstable RPM and high consumption without direct misfire signal indicate fuel supply anomaly').

rule(cooling_system_leak, r_cool_1, 0.86,
     [coolant_level_low, engine_temp_high],
     [fan_not_working],
     'Coolant loss and overheating with fan not failing indicates leakage').

rule(cooling_system_leak, r_cool_2, 0.45,
     [coolant_level_low],
     [],
     'Persistent coolant level drop is a primary leakage indicator').

% Mutually exclusive (or weakly incompatible) diagnoses.
exclusive_faults(alternator_failure, battery_failure).
exclusive_faults(battery_failure, alternator_failure).
exclusive_faults(overheating, battery_failure).
exclusive_faults(battery_failure, overheating).

command_for_fault(overheating, 'Stop vehicle, cool engine, inspect radiator and thermostat').
command_for_fault(alternator_failure, 'Check alternator belt and charging voltage; service alternator').
command_for_fault(battery_failure, 'Check battery health (CCA), clean terminals, replace battery if needed').
command_for_fault(ignition_misfire, 'Inspect spark plugs/coils and run cylinder-specific diagnostics').
command_for_fault(fuel_system_fault, 'Inspect injectors, fuel pressure regulator, and air-fuel control').
command_for_fault(cooling_system_leak, 'Pressure-test cooling circuit and repair coolant leak').

all_sensors(Sensors) :- findall(S, sensor(S), Sensors).
all_faults(Faults) :- findall(F, fault(F), Faults).
