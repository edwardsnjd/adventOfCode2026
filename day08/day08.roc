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

part1 = |lines| {
	{ seed, start, length } = parse(lines)
	solve(seed, start, length)
}

part2 = |lines| {
	{ seed, start, length } = parse(lines)
	solve(seed, start + 100_000_000_000_000.U64, length)
}

solve = |seed, start, length| {
	seeds = seed.to_utf8()
	l = seeds.len()

	cache = Dict.single(0, seeds)
	(_, res) = get_char_range(cache, start..<(start + length), l)
	Str.from_utf8(res) ?? "NO"
}

Cache : Dict(U64, List(U8))

get_iter : Cache, U64, U64 -> (Cache, List(U8))
get_iter = |cache, n, l| match cache.get(n) {
	Ok(list) => (cache, list)
	_ => {
		(cache1, list) = get_char_range(cache, n..<(n + n), l)
		res = list.rev()
		# dbg ("stored iter", n)
		(cache1.insert(n, res), res)
	}
}

get_char_range : Cache, Range, U64 -> (Cache, List(U8))
get_char_range = |cache, r, l|
	r.iter().fold(
		(cache, []),
		|(ca, list), p| {
			(c1, ch) = get_char(ca, p, l)
			(c1, list.append(ch))
		},
	)

get_char : Cache, U64, U64 -> (Cache, U8)
get_char = |cache, p, l| {
	(n, fp) = pos_to_iteration(p, l)
	(cache1, list) = get_iter(cache, n, l)
	char = list.get(p - fp) ?? '?'
	(cache1, char)
}

pos_to_iteration : U64, U64 -> (U64, U64)
pos_to_iteration = |p, l| {
	# p is 1-based
	if p <= l {
		(0, 1)
	} else {
		p_in_added_chars = (p - l)
		v = ((((8 * p_in_added_chars) + 1).to_dec()).sqrt() - 1) / 2
		n = v.ceiling_to_u64_try() ?? 0
		fp = l + sum_to_n(n - 1) + 1
		(n, fp)
	}
}

expect pos_to_iteration(1, 4) == (0, 1)
expect pos_to_iteration(2, 4) == (0, 1)
expect pos_to_iteration(4, 4) == (0, 1)
expect pos_to_iteration(5, 4) == (1, 5)
expect pos_to_iteration(6, 4) == (2, 6)
expect pos_to_iteration(7, 4) == (2, 6)
expect pos_to_iteration(8, 4) == (3, 8)

sum_to_n : U64 -> U64
sum_to_n = |n| (n * (n + 1)) / 2

expect sum_to_n(0) == 0
expect sum_to_n(1) == 1
expect sum_to_n(5) == 15

parse = |lines| match lines {
	["Seed: ${seed}", "Password start: ${start}", "Password length: ${len}"] =>
		{ seed: seed, start: U64.from_str(start) ?? 0, length: U64.from_str(len) ?? 0 }
	_ => { seed: "NO", start: 1, length: 1 }
}
