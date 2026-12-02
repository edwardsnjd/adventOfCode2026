#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin
import pf.Stdout

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()

	lines.for_each!(|l| part1(l) |> print!)
	lines.for_each!(|l| part2(l) |> print!)

	Ok({})
}

part1 = |line| line |> to_codes |> measure

part2 = |line| line |> to_codes |> optimal |> measure

# Parsing

Waypoint : [R, O, Y, G, B, V, Mystery]

to_codes = |s| s |> to_chars |> List.map(to_code)

# Split string into individual single code point strings
to_chars = |s| s.to_utf8().map(|u| Str.from_utf8([u]) ?? "?")

code_map = [("r", R), ("o", O), ("y", Y), ("g", G), ("b", B), ("v", V)] |> Dict.from_list

to_code = |s| code_map.get(s).ok_or(Mystery)

# Calculations

# Precalculated offsets i.e. index of each waypoint
offsets = {
	codes = [R, O, Y, G, B, V]
	codes.map(|c| (c, codes.find_first_index(|v| v == c) ?? 0)) |> Dict.from_list
}

# Find the distance from current waypoint to target waypoint
distance : Waypoint, Waypoint -> U64
distance = |curr, target| {
	step_offset = offsets.get(target) ?? 0
	current_offset = offsets.get(curr) ?? 0
	extra_offset = if (curr == target) 6 else 0
	(((step_offset + 6) - current_offset) % 6) + extra_offset
}

measure : List(Waypoint) -> U64
measure = |steps| steps.fold((R, 0), |(c, t), s| (s, t + distance(c, s))).1

optimal = |l| l.sort_with(sort)

sort = |a, b| match (a, b) {
	(R, _) => Before
	(_, R) => After
	_ => {
		a_offset = offsets.get(a) ?? 0
		b_offset = offsets.get(b) ?? 0
		if (a_offset <= b_offset) After else Same
	}
}

print! = |x| Stdout.line!(x.to_str()) ?? {}
