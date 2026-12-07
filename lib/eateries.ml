(** The eatery module handles representation of eateries. *)

open Schedule

(** [eatery_type] represents the different kinds of eateries on campus. *)
type eatery_type =
  | Dining_hall
  | Cafe
  | Off_campus

type eatery = {
  name : string;
  region : Navigation.region;
  kind : eatery_type;
  hours : (weekday list * time * time) list;
}
(** [eatery] represents a specific eatery, giving it name, the region on campus
    its located in (like North or West), the eatery_type and the hours its open.
*)

(** [get_eatery_type] is the display name of an eatery type, e.g.
    ["Dining hall"]. *)
let get_eatery_type = function
  | Dining_hall -> "Dining hall"
  | Cafe -> "Cafe"
  | Off_campus -> "Off campus"

(* [hm h m] is the time [h]:[m] in minutes since midnight. *)
let hm h m = (h * 60) + m
let every_day = Schedule.weekdays
let weekdays_only = [ Monday; Tuesday; Wednesday; Thursday; Friday ]
let mon_to_thu = [ Monday; Tuesday; Wednesday; Thursday ]
let weekends = [ Saturday; Sunday ]
let fri_sat = [ Friday; Saturday ]
let mon_to_sat = Saturday :: weekdays_only
let sun_to_thu = Sunday :: mon_to_thu

(** [eateries] is every eatery the planner can choose from. *)
let eateries =
  Navigation.
    [
      (* North *)
      {
        name = "Morrison Dining";
        region = North;
        kind = Dining_hall;
        hours =
          [
            (mon_to_thu, hm 7 0, hm 8 0);
            (every_day, hm 8 0, hm 16 0);
            (every_day, hm 17 0, hm 20 30);
          ];
      };
      {
        name = "North Star Dining Room";
        region = North;
        kind = Dining_hall;
        hours =
          [ (weekends, hm 10 0, hm 14 0); (every_day, hm 17 30, hm 22 30) ];
      };
      {
        name = "Risley Dining Room";
        region = North;
        kind = Dining_hall;
        hours =
          [
            (weekdays_only, hm 11 0, hm 14 0); (weekdays_only, hm 17 0, hm 19 0);
          ];
      };
      {
        name = "Bear Necessities";
        region = North;
        kind = Cafe;
        hours =
          [
            (every_day, hm 0 0, hm 2 0);
            (weekdays_only, hm 8 0, hm 10 0);
            (every_day, hm 10 0, hm 24 0);
          ];
      };
      {
        name = "Novick's Cafe";
        region = North;
        kind = Cafe;
        hours = [ (every_day, hm 8 0, hm 17 0) ];
      };
      (* West *)
      {
        name = "Cook House Dining Room";
        region = West;
        kind = Dining_hall;
        hours = [ (weekends, hm 10 0, hm 14 0); (every_day, hm 17 30, hm 22 0) ];
      };
      {
        name = "Becker House Dining Room";
        region = West;
        kind = Dining_hall;
        hours =
          [
            (weekdays_only, hm 7 0, hm 10 0);
            (weekdays_only, hm 14 0, hm 15 30);
            (every_day, hm 10 0, hm 14 0);
            (every_day, hm 17 0, hm 20 0);
          ];
      };
      {
        name = "Jansen's Dining Room at Bethe House";
        region = West;
        kind = Dining_hall;
        hours =
          [
            (every_day, hm 10 0, hm 14 0);
            (weekdays_only, hm 7 0, hm 10 0);
            (every_day, hm 16 30, hm 19 0);
          ];
      };
      {
        name = "Keeton House Dining Room";
        region = West;
        kind = Dining_hall;
        hours = [ (weekends, hm 10 0, hm 14 0); (every_day, hm 17 0, hm 20 0) ];
      };
      {
        name = "Rose House Dining Room";
        region = West;
        kind = Dining_hall;
        hours =
          [
            (weekdays_only, hm 7 30, hm 10 0);
            (weekends, hm 8 0, hm 9 30);
            (weekends, hm 10 0, hm 14 0);
            (every_day, hm 17 0, hm 20 0);
          ];
      };
      {
        name = "104West!";
        region = West;
        kind = Dining_hall;
        hours =
          [
            (Sunday :: weekdays_only, hm 11 0, hm 14 0);
            (Sunday :: mon_to_thu, hm 17 0, hm 19 0);
            ([ Saturday ], hm 12 30, hm 14 0);
            ([ Saturday ], hm 19 30, hm 20 30);
          ];
      };
      (* Central *)
      {
        name = "Okenshields";
        region = Central;
        kind = Dining_hall;
        hours =
          [
            (weekdays_only, hm 10 30, hm 14 30);
            (weekdays_only, hm 16 30, hm 21 0);
          ];
      };
      {
        name = "Mattin's Cafe";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 7 0, hm 17 0) ];
      };
      {
        name = "Trillium";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 8 0, hm 15 0) ];
      };
      {
        name = "Martha's Cafe";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 8 0, hm 15 0) ];
      };
      {
        name = "Terrace";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 10 0, hm 15 0) ];
      };
      {
        name = "Cafe Jennie";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 8 30, hm 18 0) ];
      };
      {
        name = "Mac's Cafe";
        region = Central;
        kind = Cafe;
        hours =
          [ (mon_to_thu, hm 8 0, hm 19 30); ([ Friday ], hm 8 0, hm 17 30) ];
      };
      {
        name = "Bus Stop Bagels";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 7 0, hm 15 0) ];
      };
      {
        name = "Straight from the Market";
        region = Central;
        kind = Cafe;
        hours = [ (weekdays_only, hm 11 0, hm 18 0) ];
      };
      {
        name = "Goldie's Cafe";
        region = Central;
        kind = Cafe;
        hours = [ (mon_to_thu, hm 8 0, hm 18 0); ([ Friday ], hm 8 0, hm 17 0) ];
      };
      (* Collegetown *)
      {
        name = "Collegetown Bagels";
        region = Collegetown;
        kind = Off_campus;
        hours = [ (every_day, hm 6 30, hm 24 0) ];
      };
      {
        name = "Asian Chili Spot";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [
            (mon_to_thu, hm 11 0, hm 22 0);
            (fri_sat, hm 11 0, hm 22 30);
            ([ Sunday ], hm 11 30, hm 22 0);
          ];
      };
      {
        name = "Pho Time";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [
            (mon_to_thu, hm 11 0, hm 22 0);
            (fri_sat, hm 11 0, hm 22 30);
            ([ Sunday ], hm 11 30, hm 22 0);
          ];
      };
      {
        name = "Dos Amigos";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [
            ([ Tuesday; Wednesday ], hm 11 0, hm 22 0);
            (fri_sat, hm 11 0, hm 23 0);
            ([ Sunday ], hm 11 0, hm 23 0);
          ];
      };
      {
        name = "Fusia Bento Bar";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [ (mon_to_sat, hm 11 0, hm 22 30); ([ Sunday ], hm 11 30, hm 22 0) ];
      };
      {
        name = "Gangnam Station";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [
            (every_day, hm 11 0, hm 15 0);
            (mon_to_sat, hm 16 0, hm 21 0);
            ([ Sunday ], hm 16 0, hm 20 30);
          ];
      };
      {
        name = "BiBiBowl";
        region = Collegetown;
        kind = Off_campus;
        hours = [ (every_day, hm 11 0, hm 21 30) ];
      };
      {
        name = "Pokelava";
        region = Collegetown;
        kind = Off_campus;
        hours = [ (sun_to_thu, hm 11 0, hm 21 0); (fri_sat, hm 11 0, hm 21 30) ];
      };
      {
        name = "Oishii Bowl";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [ (mon_to_sat, hm 11 0, hm 21 0); ([ Sunday ], hm 12 0, hm 21 0) ];
      };
      {
        name = "Thai Joy";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [
            (mon_to_thu, hm 11 0, hm 22 30);
            (fri_sat, hm 11 0, hm 23 0);
            ([ Sunday ], hm 12 0, hm 22 0);
          ];
      };
      {
        name = "Xi'an Street Food";
        region = Collegetown;
        kind = Off_campus;
        hours = [ (sun_to_thu, hm 11 0, hm 21 30); (fri_sat, hm 11 0, hm 22 0) ];
      };
      {
        name = "Sangam Indian";
        region = Collegetown;
        kind = Off_campus;
        hours =
          [ (every_day, hm 11 30, hm 15 0); (every_day, hm 17 0, hm 22 0) ];
      };
    ]

(** [is_open eatery day time] is whether some [(days, opens, closes)] in
    [e.hours] has [day] in [days] and [opens <= t < closes]. *)
let is_open eatery day time =
  List.exists
    (fun (days, opens, closes) ->
      List.mem day days && opens <= time && time < closes)
    eatery.hours
