# Advent Of Code 2026

This is a collection of attempts at the [AoC 2026 puzzles](https://adventofcode.com/2026).

## Encryption

To follow the AoC guidelines, any input files included in this repo will be named `*.enc` and `git-crypt` used to transparently encrypt them.

If decrypted, you can run each part of each day with the desired input:

```bash
day01/day01.roc < day01/example.enc
day01/day01.roc < day01/input.enc
```

Structure
---------

Each day has a directory:

```
├── day01/
├── day02/
├── day../
└── README.md
```

Each day's directory contains the example input(s), as `example.enc` etc., and an executable script:

```
├── day../
│   ├── example.enc
│   ├── input.enc
│   ├── day..
│   └── README.md
└── README.md
```

Solution lengths
----------------

Here's how many lines of code it's taking me for the solutions that I've completed:

![LoC by part](loc.png)

