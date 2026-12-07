# Installing Big Red Meal Planner

Big Red Meal Planner reads a Cornell Scheduler `.ics` file and suggests where
to eat during the breaks in a student's weekly class schedule. The student
chooses a strategy (e.g save BRBs, save BRBs and cash, etc) and the program suggests eateries that are open, close enough to reach during the break, and fit that strategy.

## Supported systems

Tested on macOS 15.7 with OCaml 5.3.0, opam 2.5.2 and dune 3.24.2.

The instructions should also work on Linux and on Windows using WSL. 

## Setting up OCaml

Install [opam](https://opam.ocaml.org/doc/Install.html) if you do not already
have it. No other system dependencies are needed.

Create a fresh opam switch and install the packages the project uses:

```sh
opam switch create bigredmealplanner ocaml-base-compiler.5.3.0
eval $(opam env)
opam install dune ounit2 qcheck bisect_ppx
```

The project needs dune 3.24 or newer. `ounit2` and `qcheck` are only needed to
run the tests, and `bisect_ppx` is only needed for the coverage report.

## Getting the code

```sh
git clone https://github.com/AbigailLabanok/cs3110project.git
cd cs3110project
```

Run every command below from this `cs3110project` folder (the project root).

## Data

No extra data, accounts or external services are needed. However, if you want to try this on your own schedule, download your schedule from https://classes.cornell.edu/scheduler by pressing share on the menu on the right, then press the button labelled 'iCal Download'. You should receive a .ics file, which you should add to the project file. 

If you don't use your own schedule, an example schedule is included at `data/2026FA_Schedule_example.ics`.

## Building and running

```sh
dune build
dune exec BigRedMealPlanner
```

The program asks for two things:

1. The path to your `.ics` file.
2. A meal strategy. The program lists all six strategies, such as
   `save-swipes` or `save-brbs-and-cash`. Capital letters and extra spaces are
   ignored, and the program asks again if the name is not recognised.

If the file is missing or is not a valid schedule, the program prints an error
and exits.

## Example to try

Run the program on the example schedule and choose the `save-swipes`
strategy:

```sh
dune exec BigRedMealPlanner
```

```
Enter your .ics file path: data/2026FA_Schedule_example.ics
Enter a strategy: save-swipes
```

What should happen:

- The program saves the parsed schedule to `output/schedule.csv`, creating the
  `output/` folder if needed. The CSV columns are **Day, Class, Meeting Type,
  Location, Start Time, End Time**.
- It lists the six strategies and reads your choice.
- It prints a meal plan for the week. For each break during breakfast
  (7:00–10:00), lunch (11:00–15:00) or dinner (16:00–21:00), it shows the day,
  the available time, the break length, the classes before and after it, and
  up to five suggested eateries.

For example, part of the output for Monday is:

```
Monday - Lunch
Available time: 11:25 - 12:20
Break length: 55 minutes
Previous class: CS 4820 (Upson Hall 142)
Next class: SPAN 1210 (Rockefeller Hall 103)
Suggested eateries:
- Mattin's Cafe (Central)
- Trillium (Central)
- Martha's Cafe (Central)
- Terrace (Central)
- Cafe Jennie (Central)
```

Because `save-swipes` was chosen, only cafes and off-campus restaurants are
suggested, and no dining halls. This break is shorter than 60 minutes and both
classes are on Central Campus, so only Central eateries are suggested. Longer
breaks suggest eateries from any region.

## Testing

```sh
dune build
dune test
```

`dune test` runs two kinds of tests and should finish with `Ran: X tests ...
OK`:

- **OUnit/QCheck** (`test/test_BigRedMealPlanner.ml` and
  `test/test_planner.ml`): unit tests and property tests (QCheck) of
  `Schedule`, `Navigation`, `Eateries`, `Strategy`, `Planner`, `Ics_parser` and
  `Schedule_csv`.
- **Cram** (`test/cli.t`): runs `bin/main.exe` on the example schedule with a
  strategy name, and checks the CSV, the meal plan output and the error
  messages.

To see test coverage, run:

```sh
rm -f bisect*.coverage test/bisect*.coverage
cd test
dune exec --instrument-with bisect_ppx ./test_BigRedMealPlanner.exe
dune exec --instrument-with bisect_ppx ./test_planner.exe
mv bisect*.coverage ..
cd ..
bisect-ppx-report html
```

Then open `_coverage/index.html` in a browser.
