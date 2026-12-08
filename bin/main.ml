open BigRedMealPlanner

let rec ask_for_schedule () =
  let file = Terminal.ask_user "Enter your .ics file path:" in
  try Ics_parser.parse_file file
  with Sys_error message | Invalid_argument message ->
    print_endline "";
    Printf.printf "Invalid input: %s\n" message;
    print_endline "\nPlease try again.";
    ask_for_schedule ()

let () =
  Terminal.welcome_msg ();
  Terminal.instructions ();

  let schedule = ask_for_schedule () in

  try
    let strategy = Terminal.ask_strategy () in
    let meal_slots = Planner.find_meal_slots schedule in

    let meal_plan =
      Terminal.choose_meal_plan schedule strategy meal_slots
    in

    Terminal.display_final_meal_plan meal_plan
  with Sys_error message | Invalid_argument message ->
    prerr_endline ("Error: " ^ message);
    exit 1
