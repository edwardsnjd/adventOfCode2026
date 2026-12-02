#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin
import pf.Stdout

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()
	# numbers = lines.map_try(U32.from_str)?

	lines |> part1 |> print!
	lines |> part2 |> print!

	Ok({})
}

print! = |x| Stdout.line!(x.to_str()) ?? {}

part1 = |lines| {
	"TODO"
}

part2 = |lines| {
	"TODO"
}

tap : a -> a
tap = |a| {
	dbg a
	a
}
