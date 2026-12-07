(** Printing messages to the user and reading their input in the terminal. *)

(** [welcome_msg ()] prints the program's title and a one-line description. *)
let welcome_msg () =
  print_endline "CORNELL MEAL PLANNER";
  print_endline
    "This program helps Cornell students plan meals by using class schedules.";
  print_endline ""

(** [instructions ()] prints the steps for using the program. *)
let instructions () =
  print_endline "Instructions:";
  print_endline "1. Input your scheduler as an .ics file path.";
  print_endline "2. Enter some of your dining hall preferences.";
  print_endline "3. Receive your personalized meal plan.";
  print_endline ""

(** [ask_user question] prints [question] followed by a space and returns the
    next line the user types. Raises [End_of_file] if there is no more input. *)
let ask_user question =
  print_string (question ^ " ");
  flush stdout;
  read_line ()

(** [ask_strategy ()] prints every strategy in [Strategy.all] with its
    description and asks the user to choose one by name, asking again until the
    name matches a strategy. Returns the chosen strategy. Raises [End_of_file]
    if the input ends before a valid name is entered. *)
let rec ask_strategy () =
  print_endline "Meal strategies:";
  List.iter
    (fun s -> Printf.printf "- %s: %s\n" s.Strategy.name s.Strategy.description)
    Strategy.all;
  match Strategy.of_name (ask_user "Enter a strategy:") with
  | Some s -> s
  | None ->
      print_endline "Unknown strategy, please try again.";
      ask_strategy ()

(** [missing_meal_periods schedule slots] is every [(meal, day)] pair, for each
    day in [schedule] and each meal period in [Planner.meal_periods], such that
    no slot in [slots] on [day] lies within that meal period. Pairs are in order
    by day and then by meal period. *)
let missing_meal_periods schedule slots =
  List.concat_map
    (fun (day, meetings) ->
      Planner.meal_periods
      |> List.filter_map (fun (meal, start_time, end_time) ->
          let has_slot =
            List.exists
              (fun slot ->
                slot.Planner.day = day
                && slot.Planner.start_time >= start_time
                && slot.Planner.end_time <= end_time)
              slots
          in
          if has_slot then None else Some (meal, day)))
    schedule

(** [meal_period_name slot] is the capitalized name of the meal period in
    [Planner.meal_periods] that [slot] lies within, such as ["Lunch"]. Raises
    [Invalid_argument] if [slot] does not lie within any meal period. *)
let meal_period_name slot =
  match
    List.find_opt
      (fun (_, start_time, end_time) ->
        slot.Planner.start_time >= start_time
        && slot.Planner.end_time <= end_time)
      Planner.meal_periods
  with
  | Some (name, _, _) -> String.capitalize_ascii name
  | None -> invalid_arg "Meal slot does not fall within any meal period"

(** [display_meal_plan schedule strategy slots] prints the meal plan for
    [slots]. It first prints a message recommending packing a meal for each day
    of [schedule] and each meal period (breakfast, lunch or dinner) that has no
    slot in [slots]. Then, for each slot in order, it prints the day, meal
    period, available time, break length, the classes before and after it if
    any, and up to five eateries from [Planner.allowed_eateries] that [strategy]
    allows. Prints ["No meal times found."] if there are no slots and no missing
    meal periods. Requires: every slot in [slots] lies within one of
    [Planner.meal_periods]. *)
let display_meal_plan schedule strategy slots =
  print_endline "";
  print_endline "Your Suggested Meal Plan:";

  let missing = missing_meal_periods schedule slots in
  List.iter
    (fun (meal, day) ->
      Printf.printf
        "No meal time slots were found for %s on %s. We recommend packing a %s \
         to bring with you!\n"
        meal (Schedule.day_name day) meal)
    missing;

  if slots = [] && missing = [] then print_endline "No meal times found."
  else
    List.iter
      (fun slot ->
        let day = Schedule.day_name slot.Planner.day in
        let start_time = Schedule.format_time slot.Planner.start_time in
        let end_time = Schedule.format_time slot.Planner.end_time in
        let duration = Planner.slot_length slot in
        let meal_period = meal_period_name slot in

        Printf.printf "\n%s - %s\n" day meal_period;
        Printf.printf "Available time: %s - %s\n" start_time end_time;
        Printf.printf "Break length: %d minutes\n" duration;

        (match slot.Planner.before with
        | Some c ->
            Printf.printf "Previous class: %s (%s)\n" c.Schedule.name
              c.Schedule.location
        | None -> ());

        (match slot.Planner.after with
        | Some c ->
            Printf.printf "Next class: %s (%s)\n" c.Schedule.name
              c.Schedule.location
        | None -> ());

        let eateries =
          Strategy.filter strategy (Planner.allowed_eateries slot)
        in

        print_endline "Suggested eateries:";

        let rec take n lst =
          match (n, lst) with
          | 0, _ | _, [] -> []
          | n, x :: xs -> x :: take (n - 1) xs
        in

        if eateries = [] then print_endline "No available eateries found."
        else
          List.iter
            (fun eatery ->
              Printf.printf "- %s (%s)\n" eatery.Eateries.name
                (Navigation.region_name eatery.Eateries.region))
            (take 5 eateries))
      slots
