val welcome_msg : unit -> unit
val instructions : unit -> unit
val ask_user : string -> string
val ask_strategy : unit -> Strategy.t

val display_meal_plan :
  Schedule.weekly_schedule -> Strategy.t -> Planner.meal_slot list -> unit

(** Represents the users choice for time slots, and places.
    [Selected] contains the time slot and eatery.
    [Skipped] shows if the user skips a meal
    [Packed] shows if no options are available.*)
type meal_choice =
  | Selected of Planner.meal_slot * Eateries.eatery
  | Skipped
  | Packed

(** Represents the day of the week and time for a meal.*)
type planned_meal = {
  day : Schedule.weekday;
  meal : string;
  choice : meal_choice;
}

val choose_meal_plan :
  Schedule.weekly_schedule ->
  Strategy.t ->
  Planner.meal_slot list ->
  planned_meal list

val display_final_meal_plan :
  planned_meal list -> unit