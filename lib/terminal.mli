val welcome_msg : unit -> unit
val instructions : unit -> unit
val ask_user : string -> string
val ask_strategy : unit -> Strategy.t

val display_meal_plan :
  Schedule.weekly_schedule -> Strategy.t -> Planner.meal_slot list -> unit
