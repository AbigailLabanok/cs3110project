open BigRedMealPlanner

(** [ask_for_schedule ()] runs a program that gives terminal output asking the
    user for a .ics file path to parse. If none is given or one that doesn't
    exist is given, then the program returns an error message, loops, and asks
    the user for a valid .ics file again. *)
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

    let meal_slots = Planner.find_meal_slots schedule in
    Terminal.display_meal_plan schedule meal_slots
  with Sys_error message | Invalid_argument message ->
    prerr_endline ("Error: " ^ message);
    exit 1
