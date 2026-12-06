#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()
	lines.for_each!(|l| dbg part1(l))
	lines.for_each!(|l| dbg part2(l))
	Ok({})
}

part1 : Str -> U64
part1 = |line| {
	find_val = |bs| bs.fold(0, step)

	buttons = line.split_on(" ").keep_oks(parse_button)

	cs = as_list(0..=3)
		.map(|n| combinations(buttons, n, Mystery).collect())
		.join()
	vals = cs.map(find_val) |> Set.from_list

	vals.to_list().sum()
}

part2 : Str -> U64
part2 = |line| {
	buttons = line.split_on(" ").keep_oks(parse_button)

	var $unvisited = Set.single(0)
	var $reached = Set.single(0)

	while (!$unvisited.is_empty()) {
		reached = $unvisited.fold(
			Set.empty(),
			|acc, val| {
				buttons.fold(acc, |acc1, b| acc1.insert(step(val, b)))
			},
		)
		$unvisited = reached.difference($reached)
		$reached = $reached.union(reached)
	}

	$reached.to_list().sum()
}

Button : [Bksp, Change(U8, U8), Digit(U64), Div(U64), Mult(U64), Oct, Mystery]

step : U64, Button -> U64
step = |s, b| {
	r = match b {
		Digit(n) => s * 10 + n
		Mult(n) => s * n
		Div(n) => s / n
		Bksp => s / 10
		Oct => {
			os = to_octal(s)
			U64.from_str(os) ?? 0
		}
		Change(f, t) => {
			digits = s.to_str().to_utf8()
			corrected = digits.map(|c| if (c == f) t else c)
			str = Str.from_utf8(corrected) ?? "0"
			U64.from_str(str) ?? 0
		}
		_ => s
	}
	if (r <= 9999) r else s
}

to_octal = |n| {
	if n < 8 {
		n.to_str()
	} else {
		Str.concat(to_octal(n // 8), (n % 8).to_str())
	}
}

parse_button = |b| {
	match b {
		"[*${d}]" => U64.from_str(d).map_ok(|n| Mult(n))
		"[/${d}]" => U64.from_str(d).map_ok(|n| Div(n))
		"[bksp]" => Ok(Bksp)
		"[oct]" => Ok(Oct)
		"[${f}->${t}]" => Ok(Change(f.to_utf8().first()?, t.to_utf8().first()?))
		"[${d}]" => U64.from_str(d).map_ok(|n| Digit(n))
		_ => Err(InvalidButton)
	}
}

# Utils

odometer : List(U64) -> Iter(List(U64))
odometer = |sizes| {
	# Increment with carry. Dial i runs 0..<maxes[i]. The last dial moves fastest.
	advance : List(U64), List(U64) -> Try(List(U64), [Overflow, OutOfBounds])
	advance = |dials, maxes| match (dials, maxes) {
		([.. as ds, d], [.. as mxs, mx]) =>
			if (d < mx - 1) dials.set(dials.len() - 1, d + 1)
			else advance(ds, mxs).map_ok(|rest| rest.append(0))
		_ => Err(Overflow)
	}

	Iter.custom(
		Ok(List.repeat(0, sizes.len())),
		Err(Unknown),
		|state| match state {
			Ok([]) => Err(NoMore)
			Ok(dials) => Ok((dials, advance(dials, sizes)))
			Err(_) => Err(NoMore)
		},
	)
}

expect odometer([]).collect() == []
expect odometer([2]).collect() == [[0], [1]]
expect odometer([2, 3]).collect() == [[0, 0], [0, 1], [0, 2], [1, 0], [1, 1], [1, 2]]

as_list = |n| List.from_iter(n.iter())

combinations : List(a), U64, a -> Iter(List(a))
combinations = |xs, n, x|
	odometer(List.repeat(xs.len(), n))
		.map(|idxs| idxs.map(|i| xs.get(i) ?? x))
