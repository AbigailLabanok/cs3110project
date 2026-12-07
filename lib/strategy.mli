(** The meal strategies a student can choose from. Each strategy saves one or
    two payment methods by allowing only the eatery types that use the other
    payment methods: dining halls take swipes, cafes take BRBs and off-campus
    eateries take cash. *)

type t = {
  name : string;
  description : string;
  valid : Eateries.eatery_type list;
}
(** A strategy with its [name] as the user types it, a [description] shown to
    the user, and the eatery types it allows, [valid]. *)

val filter : t -> Eateries.eatery list -> Eateries.eatery list
(** [filter s eateries] is the eateries in [eateries] whose type is in
    [s.valid], in their original order. *)

val save_brbs : t
(** [save_brbs] saves BRBs. Valid: dining halls and off-campus eateries. *)

val save_cash : t
(** [save_cash] saves cash. Valid: dining halls and cafes. *)

val save_swipes : t
(** [save_swipes] saves meal swipes. Valid: cafes and off-campus eateries. *)

val save_brbs_and_swipes : t
(** [save_brbs_and_swipes] saves BRBs and meal swipes. Valid: off-campus
    eateries only. *)

val save_brbs_and_cash : t
(** [save_brbs_and_cash] saves BRBs and cash. Valid: dining halls only. *)

val save_cash_and_swipes : t
(** [save_cash_and_swipes] saves cash and meal swipes. Valid: cafes only. *)

val all : t list
(** [all] is every strategy, in the order to list them to the user. *)

val of_name : string -> t option
(** [of_name n] is the strategy in [all] whose [name] is [n], ignoring case and
    surrounding spaces, or [None] if there is none. *)
