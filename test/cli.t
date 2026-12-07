End-to-end Cram tests for the command-line program. The program is
interactive: it asks for the path of an .ics file on standard input, saves the 
parsed schedule to output/schedule.csv, asks for a meal strategy, and prints
the meal plan. Each test types its answers by piping them in with printf, one 
answer per line.

Expected values are worked out by hand from data/2026FA_Schedule_example.ics.
Its 13 weekly class meetings give a CSV with a header plus 13 rows.

The welcome message and the first question are printed first:

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -v '^$' | head -n 7
  CORNELL MEAL PLANNER
  This program helps Cornell students plan meals by using class schedules.
  Instructions:
  1. Input your scheduler as an .ics file path.
  2. Enter some of your dining hall preferences.
  3. Receive your personalized meal plan.
  Enter your .ics file path: Schedule saved to output/schedule.csv

The saved CSV lists the 13 meetings from Monday through Friday:

  $ tr -d '\r' < output/schedule.csv
  "Day","Class","Meeting Type","Location","Start Time","End Time"
  "Monday","CS 4820","Lecture","Ives Hall 305","09:05","09:55"
  "Monday","CS 4820","Discussion","Upson Hall 142","10:10","11:25"
  "Monday","SPAN 1210","Seminar","Rockefeller Hall 103","12:20","13:10"
  "Monday","MUSIC 3111","Studio","Lincoln Hall 124","14:55","16:10"
  "Tuesday","SPAN 1210","Seminar","Rockefeller Hall 103","12:20","13:10"
  "Tuesday","ECON 3120","Lecture","Goldwin Smith Hall 132-HEC Aud","13:25","14:40"
  "Wednesday","CS 4820","Lecture","Ives Hall 305","09:05","09:55"
  "Wednesday","SPAN 1210","Seminar","Rockefeller Hall 103","12:20","13:10"
  "Wednesday","MUSIC 3111","Studio","Lincoln Hall 124","14:55","16:10"
  "Thursday","ECON 3120","Lecture","Goldwin Smith Hall 132-HEC Aud","13:25","14:40"
  "Friday","CS 4820","Lecture","Ives Hall 305","09:05","09:55"
  "Friday","ECON 3120","Discussion","Ives Hall 115","10:10","11:00"
  "Friday","SPAN 1210","Seminar","Rockefeller Hall 103","12:20","13:10"

Meal slots. The meal periods are breakfast 07:00-10:00, lunch 10:00-15:00 and
dinner 15:00-21:00. A slot is the free time inside a meal period that is at
least 40 minutes long. By hand from the table above (times are start - end):

Monday: classes 09:05-09:55, 10:10-11:25, 12:20-13:10 and 14:55-16:10. The
free slots are breakfast 07:00-09:05, lunch 11:25-12:20, lunch 13:10-14:55 and
dinner 16:10-21:00. The gap 10:00-10:10 is too short.

Tuesday: classes 12:20-13:10 and 13:25-14:40. The free slots are breakfast
07:00-10:00, lunch 10:00-12:20 and dinner 15:00-21:00. The gaps of 15 and 20
minutes between and after the classes are too short.

Wednesday: classes 09:05-09:55, 12:20-13:10 and 14:55-16:10. The free slots
are breakfast 07:00-09:05, lunch 10:00-12:20, lunch 13:10-14:55 and dinner
16:10-21:00.

Thursday: one class, 13:25-14:40. The free slots are breakfast 07:00-10:00,
lunch 10:00-13:25 and dinner 15:00-21:00.

Friday: classes 09:05-09:55, 10:10-11:00 and 12:20-13:10. The free slots are
breakfast 07:00-09:05, lunch 11:00-12:20, lunch 13:10-15:00 and dinner
15:00-21:00.

Saturday and Sunday have no classes, so all three periods are free in full.

That is 24 slots. Each prints as a heading line followed by its time, which
paste puts on one line:

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -E ' - (Breakfast|Lunch|Dinner)$|^Available time' | paste -d' ' - -
  Monday - Breakfast Available time: 07:00 - 09:05
  Monday - Lunch Available time: 11:25 - 12:20
  Monday - Lunch Available time: 13:10 - 14:55
  Monday - Dinner Available time: 16:10 - 21:00
  Tuesday - Breakfast Available time: 07:00 - 10:00
  Tuesday - Lunch Available time: 10:00 - 12:20
  Tuesday - Dinner Available time: 15:00 - 21:00
  Wednesday - Breakfast Available time: 07:00 - 09:05
  Wednesday - Lunch Available time: 10:00 - 12:20
  Wednesday - Lunch Available time: 13:10 - 14:55
  Wednesday - Dinner Available time: 16:10 - 21:00
  Thursday - Breakfast Available time: 07:00 - 10:00
  Thursday - Lunch Available time: 10:00 - 13:25
  Thursday - Dinner Available time: 15:00 - 21:00
  Friday - Breakfast Available time: 07:00 - 09:05
  Friday - Lunch Available time: 11:00 - 12:20
  Friday - Lunch Available time: 13:10 - 15:00
  Friday - Dinner Available time: 15:00 - 21:00
  Saturday - Breakfast Available time: 07:00 - 10:00
  Saturday - Lunch Available time: 10:00 - 15:00
  Saturday - Dinner Available time: 15:00 - 21:00
  Sunday - Breakfast Available time: 07:00 - 10:00
  Sunday - Lunch Available time: 10:00 - 15:00
  Sunday - Dinner Available time: 15:00 - 21:00

Each slot also shows how long it is and the classes on either side. The Monday
lunch slot 11:25-12:20 sits between two classes:

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -A 4 '^Available time: 11:25'
  Available time: 11:25 - 12:20
  Break length: 55 minutes
  Previous class: CS 4820 (Upson Hall 142)
  Next class: SPAN 1210 (Rockefeller Hall 103)
  Suggested eateries:

A gap shorter than 60 minutes between two classes is a short break, so only
eateries in the regions of the two classes are suggested. Both classes are in
Central Campus, so no suggested eatery for the 55-minute slot may be outside
Central. We count the suggested lines that are not Central:

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | awk '/^Available time: 11:25/ {f=1} f && /^- / {print} f && /^$/ {exit}' | grep -vc '(Central)'
  0
  [1]

Strategy. The program lists the six strategies and asks for one:

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -E '^- save-|^Enter a strategy'
  - save-brbs: Save BRBs: eat at dining halls and off campus.
  - save-cash: Save cash: eat at dining halls and cafes.
  - save-swipes: Save meal swipes: eat at cafes and off campus.
  - save-brbs-and-swipes: Save BRBs and meal swipes: eat only off campus.
  - save-brbs-and-cash: Save BRBs and cash: eat only at dining halls.
  - save-cash-and-swipes: Save cash and meal swipes: eat only at cafes.
  Enter a strategy: 

An unknown strategy is rejected and the program asks again:

  $ printf '../data/2026FA_Schedule_example.ics\nbogus\nsave-brbs\n' | ../bin/main.exe | grep -E 'Unknown strategy|Your Suggested'
  Enter a strategy: Unknown strategy, please try again.
  Your Suggested Meal Plan:

Every slot lists suggested eateries:

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -c 'Suggested eateries:'
  24

Running again replaces the CSV rather than appending to it: the line count
stays at 14 (header plus 13 rows).

  $ printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe > /dev/null
  $ wc -l < output/schedule.csv | tr -d ' '
  14

Meal periods with no slot. One class from 10:00 to 15:00 on Mondays fills the
whole lunch period, so there is no Monday lunch slot and the program suggests
packing a lunch. The other Monday periods still have slots:

  $ printf 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY;LANGUAGE=en-us:CS 1110\\, Lecture\nDTSTART:20260824T100000\nDTEND:20260824T150000\nRRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=MO\nLOCATION:Ives Hall 305\nEND:VEVENT\nEND:VCALENDAR\n' > allday.ics
  $ printf 'allday.ics\nsave-brbs\n' | ../bin/main.exe | grep -E 'packing|^Monday - '
  No meal time slots were found for lunch on Monday. We recommend packing a lunch to bring with you!
  Monday - Breakfast
  Monday - Dinner

A calendar with no events is valid. With no classes, every day has all three
meal periods free: 7 days x 3 periods = 21 slots, and no "packing" message:

  $ printf 'BEGIN:VCALENDAR\nEND:VCALENDAR\n' > empty.ics
  $ printf 'empty.ics\nsave-brbs\n' | ../bin/main.exe | grep -c ' - \(Breakfast\|Lunch\|Dinner\)$'
  21
  $ printf 'empty.ics\nsave-brbs\n' | ../bin/main.exe | grep -c 'packing'
  0
  [1]

Invalid paths and files. The program prints the problem and asks for the path
again, so each case below follows the bad input with the good sample file.

A file that does not exist:

  $ printf 'no_such_file.ics\n../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -E '^Invalid input|^Please try again|Schedule saved'
  Invalid input: no_such_file.ics: No such file or directory
  Please try again.
  Enter your .ics file path: Schedule saved to output/schedule.csv

A file that is not a calendar:

  $ echo hello > bad.ics
  $ printf 'bad.ics\n../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -E '^Invalid input|^Please try again'
  Invalid input: Expected a VCALENDAR file
  Please try again.

An event with no LOCATION:

  $ printf 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY;LANGUAGE=en-us:CS 1110\\, Lecture\nDTSTART:20260824T090500\nDTEND:20260824T095500\nRRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=MO\nEND:VEVENT\nEND:VCALENDAR\n' > noloc.ics
  $ printf 'noloc.ics\n../data/2026FA_Schedule_example.ics\nsave-brbs\n' | ../bin/main.exe | grep -E '^Invalid input|^Please try again'
  Invalid input: Missing ICS property: LOCATION
  Please try again.
