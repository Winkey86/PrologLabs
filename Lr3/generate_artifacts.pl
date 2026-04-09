:- use_module(inference).
:- use_module(compare_approaches).

write_react_csv(Path, Log) :-
  open(Path, write, S),
  write(S, 'iteration,state,diagnosed_fault,confidence,severity,command\n'),
  forall(member(E, Log),
         ( get_dict(iteration, E, I),
           get_dict(state, E, State),
           get_dict(diagnosed_fault, E, F),
           get_dict(confidence, E, C),
           get_dict(severity, E, Sev),
           get_dict(command, E, Cmd),
           format(S, '~d,~w,~w,~4f,~w,"~w"~n', [I, State, F, C, Sev, Cmd])
         )),
  close(S).

main :-
  inference:export_inference_graph_dot('inference_graph.dot'),
  inference:export_decision_tree_dot('decision_tree.dot'),
  inference:react_cycle(12, 2026, Log),
  write_react_csv('react_log.csv', Log),
  compare_approaches:run_comparison('comparison_results.csv').

:- initialization(main, main).
