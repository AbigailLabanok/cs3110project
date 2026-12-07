(** The types used to represent a student's weekly class schedule. *)

type weekday =
  | Monday
  | Tuesday
  | Wednesday
  | Thursday
  | Friday
  | Saturday
  | Sunday  (** A day of the week. *)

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

val weekdays : weekday list
(** [weekdays] is all seven days, in order from Monday to Sunday. *)

val day_name : weekday -> string
(** [day_name day] is the full English name of [day] *)

val meeting_type_name : meeting_type -> string
(** [meeting_type_name kind] is the display name of [kind]. [Other s] is
    displayed as [s]. *)

val format_time : time -> string
(** [format_time time] is [time] written as a 24-hour time in the form
    ["HH:MM"], such as ["09:05"]. Requires: [0 <= time < 1440]. *)
