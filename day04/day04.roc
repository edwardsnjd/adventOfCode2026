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
		by_pos = codes.chunks_of(n) |> transpose('?')
		uniq_by_pos = by_pos.map(|x| Set.from_list(x))
		no_conflicts = uniq_by_pos.all(|x| x.remove('?').len() < 2)
		if (no_conflicts) return n
	}
	0 # Something went wrong!
}

## [a,b] [c,d] [e] -> [a,c,e] [b,d,{default}]
transpose : List(List(a)), a -> List(List(a))
transpose = |chunks, default| {
	vals_at_col = |col| chunks.map(|c| c.get(col) ?? default)
	cols = (chunks.first() ?? []).len()
	List.from_iter((0..<cols).iter()).map(vals_at_col)
}
