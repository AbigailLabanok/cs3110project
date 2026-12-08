# Installing Big Red Meal Planner

Big Red Meal Planner reads a Cornell Scheduler calendar and helps you choose a time and an eatery for each meal of the week. The finished plan appears in the terminal.

## 1. Prepare the system

Use OCaml 5.3.0. This guide targets Ubuntu 24.04 (including Ubuntu on WSL2) and macOS 15.7.

Make sure `unzip` and `opam` are installed, along with `build-essential` on Ubuntu or Apple’s Command Line Tools on macOS.

## 2. Get the source and example data

Download the submitted ZIP. In a terminal, start in the directory containing it. Extract it into a new directory to avoid picking up an old build.

```sh
mkdir meal-planner-install
cd meal-planner-install
unzip ../cs3110project-main.zip
cd cs3110project-main
```

**Run every remaining command from this project root**, the directory containing `dune-project`, `bin/`, `lib/`, `test/`, and `data/`. The ZIP includes the example calendar at `data/2026FA_Schedule_example.ics`. The eatery data ships with the OCaml library.

To use your own calendar, open your schedule in Cornell Scheduler, choose **Share**, then **iCal Download**. Put your calendar in the data directory. Enter the downloaded file's path when the program asks. [Cornell Scheduler](https://classes.cornell.edu/scheduler)

## 3. Create a fresh switch and build

Create a new switch. If you already have one called `bigredmealplanner`, choose an unused name and substitute it in both commands. The compiler build may take a few minutes.

```sh
opam switch create bigredmealplanner ocaml-base-compiler.5.3.0
eval "$(opam env --switch=bigredmealplanner --set-switch)"
opam install 'dune>=3.24' ounit2 qcheck
ocamlc -version
```

Check that `ocamlc -version` prints `5.3.0`. Dune 3.24 or later reads this project's build files. OUnit2 and QCheck supply the test libraries.

## 4. Try the planner

From the project root, run
```sh
dune build
dune exec BigRedMealPlanner
```

1. At `Enter your .ics file path:`, enter `data/2026FA_Schedule_example.ics`. Or use your own .ics file path in the data directory.
2. At `Enter a strategy:`, enter your desired strategy. For example, `save-swipes`.
3. For Monday breakfast, enter `1` at the time-slot prompt, then enter a number to choose your eatery.
4. Enter `0` at each remaining time-slot prompt to skip that meal, or `1` to eat that meal. After Sunday dinner, the program prints the weekly plan and exits.

## 5. Run the tests

```sh
dune runtest --force
```

This runs both OCaml test executables and the Cram command-line test. 

For optional coverage, run these commands individually. Continue with the report command to view the coverage that was collected.

```sh
opam install bisect_ppx
mkdir -p _coverage/raw
BISECT_FILE="$PWD/_coverage/raw/bisect" dune runtest --force --instrument-with bisect_ppx
bisect-ppx-report html --coverage-path _coverage/raw -o _coverage/html
```

Open `_coverage/html/index.html` in a browser.