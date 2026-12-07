(** Printing messages to the user and reading their input in the terminal. *)

val welcome_msg : unit -> unit
(** [welcome_msg ()] prints the program's title and a one-line description. *)

val instructions : unit -> unit
(** [instructions ()] prints the steps for using the program. *)

val ask_user : string -> string
(** [ask_user question] prints [question] followed by a space and returns the
    next line the user types. Raises [End_of_file] if there is no more input. *)

val ask_strategy : unit -> Strategy.t
(** [ask_strategy ()] prints every strategy in [Strategy.all] with its
    description and asks the user to choose one by name, asking again until the
    name matches a strategy. Returns the chosen strategy. Raises [End_of_file]
    if the input ends before a valid name is entered. *)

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
