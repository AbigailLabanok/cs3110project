(* Test suite for Planner. *)

open OUnit2
open BigRedMealPlanner

(** [meeting name location start finish] is a lecture. *)
let meeting name location start_time end_time =
  {
    Schedule.name;
    meeting_type = Schedule.Lecture;
    location;
    start_time;
    end_time;
  }

(** [slot day start finish before after] is a meal slot. *)
let slot day start_time end_time before after =
  { Planner.day; start_time; end_time; before; after }

(** [schedule_of_assoc assoc] is a seven-day schedule using [assoc]; other days
    are empty. *)
let schedule_of_assoc assoc =
  List.map
    (fun d -> (d, try List.assoc d assoc with Not_found -> []))
    Schedule.weekdays

(** Classes whose times line up with the slots below: [before_class] ends when a
    slot starts and the class after it starts when the slot ends. *)
let before_class = meeting "A" "Ives Hall 305" 600 700

let slot_tests =
  [
    ( "slot_length is end minus start" >:: fun _ ->
      assert_equal 90
        (Planner.slot_length (slot Schedule.Monday 600 690 None None))
        ~printer:string_of_int );
    ( "a long slot allows any region" >:: fun _ ->
      assert_equal None
        (Planner.allowed_regions
           (slot Schedule.Monday 700 790 (Some before_class)
              (Some (meeting "B" "Upson Hall 142" 790 850)))) );
    ( "a slot of exactly short_break_minutes is not short" >:: fun _ ->
      let finish = 700 + Planner.short_break_minutes in
      assert_equal None
        (Planner.allowed_regions
           (slot Schedule.Monday 700 finish (Some before_class)
              (Some (meeting "B" "Upson Hall 142" finish (finish + 60))))) );
    ( "a short slot between two Central classes allows only Central" >:: fun _ ->
      assert_equal (Some [ Navigation.Central ])
        (Planner.allowed_regions
           (slot Schedule.Monday 700 730 (Some before_class)
              (Some (meeting "B" "Upson Hall 142" 730 790)))) );
  ]

(** [check_slots schedule] fails unless every slot from [find_meal_slots]
    [schedule] has positive length, does not overlap any class that day, has its
    [before] class ending no later than the slot starts and its [after] class
    starting no earlier than the slot ends, and the slots are ordered by day
    then start time. *)
let check_slots schedule =
  let slots = Planner.find_meal_slots schedule in
  List.iter
    (fun s ->
      assert_bool "slot has non-positive length" (Planner.slot_length s > 0);
      let classes = List.assoc s.Planner.day schedule in
      List.iter
        (fun c ->
          assert_bool "slot overlaps a class"
            (s.Planner.end_time <= c.Schedule.start_time
            || c.Schedule.end_time <= s.Planner.start_time))
        classes;
      (match s.Planner.before with
      | Some b ->
          assert_bool "before class ends after slot starts"
            (b.Schedule.end_time <= s.Planner.start_time)
      | None -> ());
      match s.Planner.after with
      | Some a ->
          assert_bool "after class starts before slot ends"
            (a.Schedule.start_time >= s.Planner.end_time)
      | None -> ())
    slots;
  let day_rank d =
    let rec go i = function
      | [] -> -1
      | x :: rest -> if x = d then i else go (i + 1) rest
    in
    go 0 Schedule.weekdays
  in
  let keys =
    List.map (fun s -> (day_rank s.Planner.day, s.Planner.start_time)) slots
  in
  assert_equal (List.sort compare keys) keys ~msg:"slots out of order"

let two_class_monday =
  schedule_of_assoc
    [
      ( Schedule.Monday,
        [
          meeting "A" "Ives Hall 305" 545 595;
          meeting "B" "Upson Hall 142" 780 840;
        ] );
    ]

let helen_newman = meeting "PE 1100" "Helen Newman Hall 101" 600 650
let noyes = meeting "PE 1200" "Noyes Community Recreation Center" 700 750
let purcell = meeting "AEM 2000" "Robert Purcell Community Center" 700 750

let region_tests =
  [
    ( "a short slot between a North and a West class allows both" >:: fun _ ->
      let regions =
        Planner.allowed_regions
          (slot Schedule.Monday 650 700 (Some helen_newman) (Some noyes))
      in
      assert_equal
        (Some [ Navigation.North; Navigation.West ])
        (Option.map (List.sort compare) regions) );
    ( "a short slot between two North classes only allows North eateries"
    >:: fun _ ->
      let eateries =
        Planner.allowed_eateries
          (slot Schedule.Monday 650 700 (Some helen_newman) (Some purcell))
      in
      assert_bool "no North eatery is open at 10:50 on Monday" (eateries <> []);
      assert_bool "an eatery outside North was allowed"
        (List.for_all (fun e -> e.Eateries.region = Navigation.North) eateries)
    );
  ]

let find_slot_tests =
  [
    ( "slots lie in gaps between classes (two-class Monday)" >:: fun _ ->
      check_slots two_class_monday );
    ( "the 595-780 gap on that Monday is offered as a meal slot" >:: fun _ ->
      assert_bool "no slot found in a 3-hour gap"
        (List.exists
           (fun s ->
             s.Planner.day = Schedule.Monday
             && s.Planner.start_time >= 595
             && s.Planner.end_time <= 780)
           (Planner.find_meal_slots two_class_monday)) );
    ( "a 5-minute gap between classes is not a meal slot" >:: fun _ ->
      let tight =
        schedule_of_assoc
          [
            ( Schedule.Monday,
              [
                meeting "A" "Ives Hall 305" 545 595;
                meeting "B" "Upson Hall 142" 600 660;
              ] );
          ]
      in
      assert_bool "5-minute gap should not fit a meal"
        (not
           (List.exists
              (fun s ->
                s.Planner.start_time >= 595 && s.Planner.end_time <= 600)
              (Planner.find_meal_slots tight))) );
  ]

(** [monday_times meetings] is the [(start, finish)] of each Monday meal slot
    for a schedule whose only classes are [meetings] on Monday. *)
let monday_times meetings =
  Planner.find_meal_slots (schedule_of_assoc [ (Schedule.Monday, meetings) ])
  |> List.filter (fun s -> s.Planner.day = Schedule.Monday)
  |> List.map (fun s -> (s.Planner.start_time, s.Planner.end_time))

(** [string_of_times times] is [times] printed as [(start, finish)] pairs. *)
let string_of_times times =
  String.concat "; "
    (List.map (fun (a, b) -> Printf.sprintf "(%d, %d)" a b) times)

(* Meal periods are breakfast 420-600, lunch 600-900 and dinner 900-1260
   minutes, and a slot needs at least 40 minutes. Expected slots are worked out
   by hand from those periods. *)
let period_cases =
  [
    ( "a class across breakfast and lunch splits the day",
      [ meeting "A" "Ives Hall 305" 540 630 ],
      [ (420, 540); (630, 900); (900, 1260) ] );
    ( "a class filling the lunch period leaves no lunch slot",
      [ meeting "A" "Ives Hall 305" 600 900 ],
      [ (420, 600); (900, 1260) ] );
    ( "a class across lunch and dinner splits the day",
      [ meeting "A" "Ives Hall 305" 840 960 ],
      [ (420, 600); (600, 840); (960, 1260) ] );
    ( "a class after lunch ends still leaves the whole lunch period",
      [ meeting "A" "Ives Hall 305" 1000 1060 ],
      [ (420, 600); (600, 900); (900, 1000); (1060, 1260) ] );
    ( "overlapping classes block time until the later one ends",
      [
        meeting "A" "Ives Hall 305" 600 700;
        meeting "B" "Upson Hall 142" 650 720;
      ],
      [ (420, 600); (720, 900); (900, 1260) ] );
  ]

let period_tests =
  List.map
    (fun (label, meetings, expected) ->
      label >:: fun _ ->
      assert_equal expected (monday_times meetings) ~printer:string_of_times)
    period_cases

(** [times_on day schedule] is the [(start, finish)] of each meal slot on [day]
    that [Planner.find_meal_slots] finds for [schedule]. *)
let times_on day schedule =
  Planner.find_meal_slots schedule
  |> List.filter (fun s -> s.Planner.day = day)
  |> List.map (fun s -> (s.Planner.start_time, s.Planner.end_time))

(* Example schedules in data/. Meal periods are breakfast 420-600, lunch 600-900
   and dinner 900-1260 minutes; slots need at least 40 minutes. Expected slots
   are worked out by hand from the class times in each file.

   example_back_to_back.ics: classes on Monday, Wednesday and Friday at
   08:00-08:50, 09:05-09:55, 10:10-11:00, 11:15-12:05, 12:20-13:10, 13:25-14:15
   and 14:30-15:20, each separated by 15 minutes.

   example_one_class.ics: one class, Thursday 13:25-14:40.

   example_early_late.ics: Tuesday and Thursday classes at 07:30-08:45 and
   18:00-19:15. *)
let example_cases =
  Schedule.
    [
      ( "back-to-back Monday has only a short breakfast and a dinner slot",
        "../data/example_back_to_back.ics",
        Monday,
        [ (420, 480); (920, 1260) ] );
      ( "back-to-back Friday has the same slots as Monday",
        "../data/example_back_to_back.ics",
        Friday,
        [ (420, 480); (920, 1260) ] );
      ( "back-to-back Tuesday has no classes, so all three periods are free",
        "../data/example_back_to_back.ics",
        Tuesday,
        [ (420, 600); (600, 900); (900, 1260) ] );
      ( "a single class leaves the rest of its day free",
        "../data/example_one_class.ics",
        Thursday,
        [ (420, 600); (600, 805); (900, 1260) ] );
      ( "a single class leaves other days completely free",
        "../data/example_one_class.ics",
        Monday,
        [ (420, 600); (600, 900); (900, 1260) ] );
      ( "an early class drops the 30 minutes before it and a late class splits \
         dinner",
        "../data/example_early_late.ics",
        Tuesday,
        [ (525, 600); (600, 900); (900, 1080); (1155, 1260) ] );
    ]

let example_tests =
  List.map
    (fun (label, path, day, expected) ->
      label >:: fun _ ->
      assert_equal expected
        (times_on day (Ics_parser.parse_file path))
        ~printer:string_of_times)
    example_cases
  @ [
      ( "example schedules give 18, 21 and 23 slots in the week" >:: fun _ ->
        assert_equal [ 18; 21; 23 ]
          (List.map
             (fun path ->
               List.length
                 (Planner.find_meal_slots (Ics_parser.parse_file path)))
             [
               "../data/example_back_to_back.ics";
               "../data/example_one_class.ics";
               "../data/example_early_late.ics";
             ])
          ~printer:(fun l -> String.concat "; " (List.map string_of_int l)) );
    ]

let eatery_tests =
  [
    ( "allowed_eateries is non-empty for a noon slot" >:: fun _ ->
      assert_bool "no eatery allowed for a 90-minute noon slot"
        (Planner.allowed_eateries (slot Schedule.Monday 720 810 None None) <> [])
    );
  ]

let suite =
  "planner"
  >::: [
         "slots and regions" >::: slot_tests;
         "regions" >::: region_tests;
         "find_meal_slots" >::: find_slot_tests;
         "meal periods" >::: period_tests;
         "allowed_eateries" >::: eatery_tests;
         "example schedules" >::: example_tests;
       ]

let _ = run_test_tt_main suite
