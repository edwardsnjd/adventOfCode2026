#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()

	lines |> part1 |> print!
	lines |> part2 |> print!

	Ok({})
}

print! = |x| dbg x

part1 = |lines| lines.map(solve).sum()

part2 = |lines| lines.fold("", Str.concat) |> solve

# Calculation

solve = |line| {
	codes = line.to_utf8()
	for n in 1..=(codes.len()) {
		by_pos = strides_of(codes, n, '?')
		no_conflicts = by_pos.all(|x| Set.from_iter(x).remove('?').len() < 2)
		if (no_conflicts) return n
	}
	0 # Something went wrong!
}

## [a,b,c,d,e], 3 -> [a,c,e] [b,d,{filler}]
strides_of = |xs, n, filler| {
	steps = xs.len().div_ceil_by(n)
	List.from_iter((0..<n).iter()).map(
		|i| (0..<steps).iter()
			.map(|d| i + (d * n))
			.map(|ind| xs.get(ind) ?? filler),
	)
}
