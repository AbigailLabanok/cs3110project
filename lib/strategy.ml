(** The meal strategies a student can choose from. Each strategy saves one or
    two payment methods by allowing only the eatery types that use the other
    payment methods: dining halls take swipes, cafes take BRBs and off-campus
    eateries take cash. *)

open Eateries

type t = {
  name : string;
  description : string;
  valid : eatery_type list;
}
(** A strategy with its [name] as the user types it, a [description] shown to
    the user, and the eatery types it allows, [valid]. *)

(** [filter strategy eateries] is the eateries in [eateries] whose type is in
    [strategy.valid], in their original order. *)
let filter strategy eateries =
  List.filter (fun e -> List.mem e.kind strategy.valid) eateries

(** [save_brbs] saves BRBs. Valid: dining halls and off-campus eateries. *)
let save_brbs =
  {
    name = "save-brbs";
    description = "Save BRBs: eat at dining halls and off campus.";
    valid = [ Dining_hall; Off_campus ];
  }

(** [save_cash] saves cash. Valid: dining halls and cafes. *)
let save_cash =
  {
    name = "save-cash";
    description = "Save cash: eat at dining halls and cafes.";
    valid = [ Dining_hall; Cafe ];
  }

(** [save_swipes] saves meal swipes. Valid: cafes and off-campus eateries. *)
let save_swipes =
  {
    name = "save-swipes";
    description = "Save meal swipes: eat at cafes and off campus.";
    valid = [ Cafe; Off_campus ];
  }

(** [save_brbs_and_swipes] saves BRBs and meal swipes. Valid: off-campus
    eateries only. *)
let save_brbs_and_swipes =
  {
    name = "save-brbs-and-swipes";
    description = "Save BRBs and meal swipes: eat only off campus.";
    valid = [ Off_campus ];
  }

(** [save_brbs_and_cash] saves BRBs and cash. Valid: dining halls only. *)
let save_brbs_and_cash =
  {
    name = "save-brbs-and-cash";
    description = "Save BRBs and cash: eat only at dining halls.";
    valid = [ Dining_hall ];
  }

(** [save_cash_and_swipes] saves cash and meal swipes. Valid: cafes only. *)
let save_cash_and_swipes =
  {
    name = "save-cash-and-swipes";
    description = "Save cash and meal swipes: eat only at cafes.";
    valid = [ Cafe ];
  }

(** [all] is every strategy, in the order to list them to the user. *)
let all =
  [
    save_brbs;
    save_cash;
    save_swipes;
    save_brbs_and_swipes;
    save_brbs_and_cash;
    save_cash_and_swipes;
  ]

(** [of_name name] is the strategy in [all] whose [name] is [name], or [None] if
    there is none. *)
let of_name name =
  let name = String.lowercase_ascii (String.trim name) in
  List.find_opt (fun s -> s.name = name) all
