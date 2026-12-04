#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()

	lines |> part1 |> print!
	[lines.fold("", Str.concat)] |> part2 |> print!

	Ok({})
}

print! = |x| dbg x

part1 = |lines| lines.map(|l| l.to_utf8().map(to_code) |> min_seq_length).sum()

part2 = |lines| lines.map(|l| l.to_utf8().map(to_code) |> min_seq_length).sum()

# Calculation

# Codes: 2 - 8 long
# Find minimal sequence of colours that can be repeated to exactly cover it
# - 6 concrete colours to pick from
# - ? generates branching where we have to try some colours
# - Concrete colours in target must be used somewhere in sequence
# - Sequence must have at least all concrete colours used in target
# - Sequence can contain ONLY those concrete colours used in target
# - Breaking target into sequence length, no positions can conflict

min_seq_length : List(Colour) -> U64
min_seq_length = |codes| {
	# Shortcut: All unspecified, anything will do
	unique_codes = Set.from_list(codes).remove(Any)
	if (unique_codes.len() == 0) return 1

	# Search for shortest sequence
	for seq_length in 1..=(codes.len()) {
		chunks = codes.chunks_of(seq_length).map(|l| List.repeat(Any, seq_length - l.len()) |> l.concat())

		by_position = transpose(chunks)

		# If this length seq has no conflicts we are done
		best = by_position.map(|pos| Set.from_list(pos).remove(Any).len())
		if best.all(|n| n < 2) return seq_length
	}

	# Something went wrong!
	0
}

## [a,b] [c,d] [e,f] -> [a,c,e] [b,d,f]
transpose: List(List(Colour)) -> List(List(Colour))
transpose = |chunks| {
	var $by_position = []
	for p in 0..<((chunks.first() ?? []).len()) {
		get_item_at_pos = |acc, c| acc.append(c.get(p).ok_or(Mystery))
		items_at_position = chunks.fold([], get_item_at_pos)
		$by_position = $by_position.append(items_at_position)
	}
	$by_position
}

# Parsing

Colour : [R, O, Y, G, B, V, Any, Mystery]

code_map = [('r', R), ('o', O), ('y', Y), ('g', G), ('b', B), ('v', V), ('?', Any)] |> Dict.from_list

to_code = |s| code_map.get(s).ok_or(Mystery)
