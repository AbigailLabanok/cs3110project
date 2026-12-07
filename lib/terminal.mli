val welcome_msg : unit -> unit
val instructions : unit -> unit
val ask_user : string -> string

val display_meal_plan :
  Schedule.weekly_schedule -> Planner.meal_slot list -> unit
