(** The types used to represent a student's weekly class schedule. *)

type weekday =
  | Monday
  | Tuesday
  | Wednesday
  | Thursday
  | Friday
  | Saturday
  | Sunday

type time = int
(** Minutes since midnight, from 0 through 1439. *)

type meeting_type =
  | Lecture
  | Discussion
  | Seminar
  | Other of string
      (** The kind of a class meeting. [Other s] is any kind not listed, named
          [s]. *)

type class_meeting = {
  name : string;
  meeting_type : meeting_type;
  location : string;
  start_time : time;
  end_time : time;
}
(** This represents one class session: the course [name], its [meeting_type] and
    [location], and its [start_time] and [end_time] on that day. *)

type weekly_schedule = (weekday * class_meeting list) list
(** A typical teaching week: Monday through Sunday, each appearing once,
    including empty days, with class meetings sorted by start time. *)

(** [weekdays] is all seven days, in order from Monday to Sunday. *)
let weekdays =
  [ Monday; Tuesday; Wednesday; Thursday; Friday; Saturday; Sunday ]

(** [day_name day] is the full English name of [day] *)
let day_name = function
  | Monday -> "Monday"
  | Tuesday -> "Tuesday"
  | Wednesday -> "Wednesday"
  | Thursday -> "Thursday"
  | Friday -> "Friday"
  | Saturday -> "Saturday"
  | Sunday -> "Sunday"

(** [meeting_type_name kind] is the display name of [kind]. [Other s] is
    displayed as [s]. *)
let meeting_type_name = function
  | Lecture -> "Lecture"
  | Discussion -> "Discussion"
  | Seminar -> "Seminar"
  | Other name -> name

(** [format_time time] is [time] written as a 12-hour time with AM or PM, such
    as ["9:05 AM"] or ["1:10 PM"]. Requires: [0 <= time < 1440]. *)
let format_time time =
  let hour = time / 60 in
  let minute = time mod 60 in
  let period = if hour < 12 then "AM" else "PM" in
  let hour12 = if hour mod 12 = 0 then 12 else hour mod 12 in
  Printf.sprintf "%d:%02d %s" hour12 minute period
