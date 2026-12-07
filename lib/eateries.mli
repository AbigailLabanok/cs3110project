(** The eatery module handles representation of eateries. *)

(** [eatery_type] represents the different kinds of eateries on campus. *)
type eatery_type =
  | Dining_hall
  | Cafe
  | Off_campus

type eatery = {
  name : string;
  region : Navigation.region;
  kind : eatery_type;
  hours : (Schedule.weekday list * Schedule.time * Schedule.time) list;
}
(** [eatery] represents a specific eatery, giving it name, the region on campus
    its located in (like North or West), the eatery_type and the hours its open.
*)

val get_eatery_type : eatery_type -> string
(** The display name of an eatery type, e.g. ["Dining hall"]. *)

val eateries : eatery list
(** Every eatery the planner can choose from. *)

val is_open : eatery -> Schedule.weekday -> Schedule.time -> bool
(** [is_open eatery day time] is whether some [(days, opens, closes)] in
    [e.hours] has [day] in [days] and [opens <= t < closes]. *)
