End-to-end Cram tests for the command-line program. The program is
interactive. It asks for the path of an .ics file, asks for a meal strategy,
and then, for every meal of every day of the week, shows the free time slots
and asks the user to pick one (or 0 to skip) and then an eatery. At the end it
prints the final weekly meal plan. Each test types its answers by piping them
in with printf, one answer per line.

Expected values are worked out by hand from the .ics files in data/. Meal
periods are breakfast 07:00-10:00, lunch 10:00-15:00 and dinner 15:00-21:00,
and a slot needs at least 40 minutes. Times are printed in 12-hour form.

Seven days with three meals each make 21 meals. [skips N] is a helper that
types "0" (skip) N times, so tests that do not care about the choices can
answer every question:

  $ skips() { yes 0 | head -n "$1"; }

The welcome message and the first question are printed first:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -v '^$' | head -n 7
  CORNELL MEAL PLANNER
  This program helps Cornell students plan meals by using class schedules.
  Instructions:
  1. Input your scheduler as an .ics file path.
  2. Enter some of your dining hall preferences.
  3. Receive your personalized meal plan.
  Enter your .ics file path: Meal strategies:

Strategy. The program lists the six strategies and asks for one:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -E '^- save-|^Enter a strategy'
  - save-brbs: Save BRBs: eat at dining halls and off campus.
  - save-cash: Save cash: eat at dining halls and cafes.
  - save-swipes: Save meal swipes: eat at cafes and off campus.
  - save-brbs-and-swipes: Save BRBs and meal swipes: eat only off campus.
  - save-brbs-and-cash: Save BRBs and cash: eat only at dining halls.
  - save-cash-and-swipes: Save cash and meal swipes: eat only at cafes.
  Enter a strategy: 

An unknown strategy is rejected and the program asks again:

  $ (printf '../data/2026FA_Schedule_example.ics\nbogus\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -E 'Unknown strategy|Monday - Breakfast'
  Enter a strategy: Unknown strategy, please try again.
  Monday - Breakfast

Meal slots for the sample schedule. By hand from the class times in
data/2026FA_Schedule_example.ics: Monday has classes 09:05-09:55, 10:10-11:25,
12:20-13:10 and 14:55-16:10, so breakfast is free 07:00-09:05, lunch has two
slots (11:25-12:20 and 13:10-14:55) and dinner is free 16:10-21:00. The gap
10:00-10:10 is too short for a slot. The program offers these as numbered
choices, with 0 to skip:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | awk '/^Monday - /{f=1} /^Tuesday - /{f=0} f'
  Monday - Breakfast
  Available time slots:
  0. Skip meal
  1. 7:00 AM - 9:05 AM
  Choose a time slot: 
  Monday - Lunch
  Available time slots:
  0. Skip meal
  1. 11:25 AM - 12:20 PM
  2. 1:10 PM - 2:55 PM
  Choose a time slot: 
  Monday - Dinner
  Available time slots:
  0. Skip meal
  1. 4:10 PM - 9:00 PM
  Choose a time slot: 

Wednesday has classes 09:05-09:55, 12:20-13:10 and 14:55-16:10, so lunch has
two slots (10:00-12:20 and 13:10-14:55) and the other periods have one each.
Friday has classes 09:05-09:55, 10:10-11:00 and 12:20-13:10, so lunch has
11:00-12:20 and 13:10-15:00. We check the lunch slots on those days:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -A 4 -E '^(Wednesday|Friday) - Lunch' | grep -E 'Lunch|^[12]\.'
  Wednesday - Lunch
  1. 10:00 AM - 12:20 PM
  2. 1:10 PM - 2:55 PM
  Friday - Lunch
  1. 11:00 AM - 12:20 PM
  2. 1:10 PM - 3:00 PM

Saturday and Sunday have no classes, so all three periods are free in full:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -A 3 '^Sunday - ' | grep -E '^[0-9]\. [0-9]'
  1. 7:00 AM - 10:00 AM
  1. 10:00 AM - 3:00 PM
  1. 3:00 PM - 9:00 PM

Skipping every meal gives a final plan with 21 skipped meals:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -c 'Skipped'
  21
  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -v '^$' | grep -A 3 'YOUR FINAL WEEKLY MEAL PLAN'
  YOUR FINAL WEEKLY MEAL PLAN
  Monday
    Breakfast: Skipped
    Lunch: Skipped

Choosing a slot and an eatery. A gap shorter than 60 minutes between two
classes is a short break, so only eateries in the regions of the two classes
are suggested. The Monday lunch slot 11:25-12:20 is 55 minutes between two
Central Campus classes, so every suggested eatery must be in Central. We choose
Monday breakfast (slot 1, eatery 1), then slot 1 for Monday lunch, and count
the eateries listed for that lunch that are not Central:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n1\n1\n1\n1\n'; skips 19) | ../bin/main.exe | awk '/^Monday - Lunch/ {f=1} f && /^[0-9]\. .*\(/ {print} f && /^Choose an eatery/ {exit}' | grep -vc '(Central)'
  0
  [1]

The final plan shows the chosen slot and eatery. We hide the eatery name,
which depends on the stored data, and check the time and the format:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n1\n1\n'; skips 20) | ../bin/main.exe | grep -E '^  (Breakfast|Lunch|Dinner): ' | head -n 2 | sed 's/ | .*/ | <eatery>/'
    Breakfast: 7:00 AM - 9:05 AM | <eatery>
    Lunch: Skipped

An invalid choice is rejected and the same question is asked again. Slot 5 does
not exist for Monday breakfast, which has one slot:

  $ (printf '../data/2026FA_Schedule_example.ics\nsave-brbs\n5\n'; skips 21) | ../bin/main.exe | grep -E 'Invalid choice|^Monday - Breakfast|Choose a time slot' | head -n 4
  Monday - Breakfast
  Choose a time slot: 
  Invalid choice. Please try again.
  Choose a time slot: 

Meal periods with no slot. One class from 10:00 to 15:00 on Mondays fills the
whole lunch period, so Monday lunch has no slot and the program says to pack a
meal without asking anything. Monday breakfast and dinner still have slots, so
only 20 of the 21 meals ask a question:

  $ printf 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY;LANGUAGE=en-us:CS 1110\\, Lecture\nDTSTART:20260824T100000\nDTEND:20260824T150000\nRRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=MO\nLOCATION:Ives Hall 305\nEND:VEVENT\nEND:VCALENDAR\n' > allday.ics
  $ (printf 'allday.ics\nsave-brbs\n'; skips 20) | ../bin/main.exe | grep -E 'packing|Pack a meal'
  No available time slots. We recommend packing a meal.
    Lunch: Pack a meal

A calendar with no events is valid. With no classes every meal has a slot, so
there is nothing to pack:

  $ printf 'BEGIN:VCALENDAR\nEND:VCALENDAR\n' > empty.ics
  $ (printf 'empty.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -c 'Skipped'
  21
  $ (printf 'empty.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -c 'Pack a meal'
  0
  [1]

Example schedules. Each file in data/ is checked the same way. Slot totals
match the planner unit tests.

The back-to-back schedule has seven classes on Monday, Wednesday and Friday,
08:00-15:20 with 15 minutes between them. Only a short breakfast (07:00-08:00)
and a dinner (15:20-21:00) are free on those days, so lunch has no slot on
Monday, Wednesday and Friday and the program tells the user to pack. That
leaves 18 meals with slots:

  $ (printf '../data/example_back_to_back.ics\nsave-brbs\n'; skips 18) | ../bin/main.exe | grep -c 'We recommend packing a meal'
  3
  $ (printf '../data/example_back_to_back.ics\nsave-brbs\n'; skips 18) | ../bin/main.exe | grep -A 4 '^Monday - ' | grep -E '^[0-9]\. [0-9]|packing'
  1. 7:00 AM - 8:00 AM
  No available time slots. We recommend packing a meal.
  1. 3:20 PM - 9:00 PM

The one-class schedule has a single Thursday class, 13:25-14:40, so Thursday
lunch is free 10:00-13:25 and every other meal is free in full:

  $ (printf '../data/example_one_class.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -A 4 '^Thursday - Lunch' | grep -E '^[0-9]\. [0-9]'
  1. 10:00 AM - 1:25 PM

The early and late schedule has a 07:30-08:45 class and an 18:00-19:15 class on
Tuesday and Thursday. Breakfast shrinks to 08:45-10:00 and dinner splits into
15:00-18:00 and 19:15-21:00:

  $ (printf '../data/example_early_late.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -A 5 -E '^Tuesday - (Breakfast|Dinner)' | grep -E '^Tuesday - (Breakfast|Dinner)|^[0-9]\. [0-9]'
  Tuesday - Breakfast
  1. 8:45 AM - 10:00 AM
  Tuesday - Dinner
  1. 3:00 PM - 6:00 PM
  2. 7:15 PM - 9:00 PM

Invalid paths and files. The program prints the problem and asks for the path
again, so each case below follows the bad input with the good sample file.

A file that does not exist:

  $ (printf 'no_such_file.ics\n../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -E '^Invalid input|^Please try again|^Enter a strategy'
  Invalid input: no_such_file.ics: No such file or directory
  Please try again.
  Enter a strategy: 

A file that is not a calendar:

  $ echo hello > bad.ics
  $ (printf 'bad.ics\n../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -E '^Invalid input|^Please try again'
  Invalid input: Expected a VCALENDAR file
  Please try again.

An event with no LOCATION:

  $ printf 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY;LANGUAGE=en-us:CS 1110\\, Lecture\nDTSTART:20260824T090500\nDTEND:20260824T095500\nRRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=MO\nEND:VEVENT\nEND:VCALENDAR\n' > noloc.ics
  $ (printf 'noloc.ics\n../data/2026FA_Schedule_example.ics\nsave-brbs\n'; skips 21) | ../bin/main.exe | grep -E '^Invalid input|^Please try again'
  Invalid input: Missing ICS property: LOCATION
  Please try again.
