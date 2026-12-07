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
    Schedule_csv.write_file "schedule.csv" schedule;
    print_endline "Schedule saved to output/schedule.csv";

    let strategy = Terminal.ask_strategy () in
    let meal_slots = Planner.find_meal_slots schedule in
    Terminal.display_meal_plan schedule strategy meal_slots
  with Sys_error message | Invalid_argument message ->
    prerr_endline ("Error: " ^ message);
    exit 1
