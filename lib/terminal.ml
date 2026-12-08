(** Printing messages to the user and reading their input in the terminal. *)

(** Represents the users choice for time slots, and places. [Selected] contains
    the time slot and eatery. [Skipped] shows if the user skips a meal [Packed]
    shows if no options are available.*)
type meal_choice =
  | Selected of Planner.meal_slot * Eateries.eatery
  | Skipped
  | Packed

type planned_meal = {
  day : Schedule.weekday;
  meal : string;
  choice : meal_choice;
}
(** [planned_meal] represents a completed meal, which includes the day, the type
    of meal period it is, and meal_choice chosen by the user for that meal. *)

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

(** [ask_strategy ()] lists every strategy and asks the user to choose one,
    asking again until the user enters a valid strategy name. *)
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

(** [missing_meal_periods schedule slots] returns a list of all the meal periods
    (breakfast, lunch, and dinner) where there is not suitable meal slot
    throughout the whole week. *)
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

let rec take n lst =
  match (n, lst) with
  | 0, _ | _, [] -> []
  | n, x :: xs -> x :: take (n - 1) xs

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

        print_endline "\nSuggested eateries:";

        if eateries = [] then print_endline "No available eateries found."
        else
          List.iter
            (fun eatery ->
              Printf.printf "- %s (%s)\n" eatery.Eateries.name
                (Navigation.region_name eatery.Eateries.region))
            (take 5 eateries))
      slots

(** [ask_choice question options allow_skip] asks the user for an input to a
    question. Returns [Some option] if the user inputs a valid input and [None]
    if invalid.*)
let rec ask_choice question options allow_skip =
  match int_of_string_opt (ask_user question) with
  | Some 0 when allow_skip -> None
  | Some n when n > 0 && n <= List.length options ->
      Some (List.nth options (n - 1))
  | _ ->
      print_endline "\nInvalid choice. Please try again.";
      ask_choice question options allow_skip

(** [choose_slot slots] displays available time slots. Returns the time slot
    selected or [None] if the user skips.*)
let choose_slot slots =
  print_endline "Available time slots:";
  print_endline "0. Skip meal";

  List.iteri
    (fun i slot ->
      Printf.printf "%d. %s - %s\n" (i + 1)
        (Schedule.format_time slot.Planner.start_time)
        (Schedule.format_time slot.Planner.end_time))
    slots;

  ask_choice "Choose a time slot:" slots true

(** [choose_eatery strategy slot] displays options for the user to eat at.
    Returns a [Selected] meal choice or [Packed] if no options are available.*)
let choose_eatery strategy slot =
  let eateries =
    Strategy.filter strategy (Planner.allowed_eateries slot) |> take 5
  in

  if eateries = [] then (
    print_endline "No available eateries found.";
    Packed)
  else (
    print_endline "\nSuggested eateries:";

    List.iteri
      (fun i eatery ->
        Printf.printf "%d. %s (%s)\n" (i + 1) eatery.Eateries.name
          (Navigation.region_name eatery.Eateries.region))
      eateries;

    match ask_choice "Choose an eatery:" eateries false with
    | Some eatery -> Selected (slot, eatery)
    | None -> Skipped)

(** [choose_meal_plan schedule strategy slots] asks the user to pick time slots
    and places to eat. Returns the list of planned meals and choices.*)
let choose_meal_plan schedule strategy slots =
  List.concat_map
    (fun (day, _) ->
      List.map
        (fun (meal, start_time, end_time) ->
          Printf.printf "\n%s - %s\n" (Schedule.day_name day)
            (String.capitalize_ascii meal);

          let available_slots =
            List.filter
              (fun slot ->
                slot.Planner.day = day
                && slot.Planner.start_time >= start_time
                && slot.Planner.end_time <= end_time)
              slots
          in

          let choice =
            if available_slots = [] then (
              print_endline
                "No available time slots. We recommend packing a meal.";
              Packed)
            else
              match choose_slot available_slots with
              | None -> Skipped
              | Some slot -> choose_eatery strategy slot
          in

          { day; meal; choice })
        Planner.meal_periods)
    schedule

(** [display_final_meal_plan plan] displays the user's final choices.*)
let display_final_meal_plan plan =
  print_endline "\nYOUR FINAL WEEKLY MEAL PLAN";

  List.iter
    (fun day ->
      Printf.printf "\n%s\n" (Schedule.day_name day);

      let meals = List.filter (fun meal -> meal.day = day) plan in

      List.iter
        (fun meal ->
          Printf.printf "  %s: " (String.capitalize_ascii meal.meal);

          match meal.choice with
          | Selected (slot, eatery) ->
              Printf.printf "%s - %s | %s\n"
                (Schedule.format_time slot.Planner.start_time)
                (Schedule.format_time slot.Planner.end_time)
                eatery.Eateries.name
          | Skipped -> print_endline "Skipped"
          | Packed -> print_endline "Pack a meal")
        meals)
    Schedule.weekdays
