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

val welcome_msg : unit -> unit
(** [welcome_msg ()] prints the program's title and a one-line description. *)

val instructions : unit -> unit
(** [instructions ()] prints the steps for using the program. *)

val ask_user : string -> string
(** [ask_user question] prints [question] followed by a space and returns the
    next line the user types. Raises [End_of_file] if there is no more input. *)

val ask_strategy : unit -> Strategy.t
(** [ask_strategy ()] lists every strategy and asks the user to choose one,
    asking again until the user enters a valid strategy name. *)

val display_meal_plan :
  Schedule.weekly_schedule -> Strategy.t -> Planner.meal_slot list -> unit
(** [display_meal_plan schedule strategy slots] prints the meal plan for
    [slots]. It first prints a message recommending packing a meal for each day
    of [schedule] and each meal period (breakfast, lunch or dinner) that has no
    slot in [slots]. Then, for each slot in order, it prints the day, meal
    period, available time, break length, the classes before and after it if
    any, and up to five eateries from [Planner.allowed_eateries] that [strategy]
    allows. Prints ["No meal times found."] if there are no slots and no missing
    meal periods. Requires: every slot in [slots] lies within one of
    [Planner.meal_periods]. *)

val choose_meal_plan :
  Schedule.weekly_schedule ->
  Strategy.t ->
  Planner.meal_slot list ->
  planned_meal list
(** [choose_meal_plan schedule strategy slots] asks the user to pick time slots
    and places to eat. Returns the list of planned meals and choices.*)

val display_final_meal_plan : planned_meal list -> unit
(** [display_final_meal_plan plan] displays the user's final choices.*)
