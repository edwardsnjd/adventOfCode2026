#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()
	lines.for_each!(|l| dbg l |> part1)
	Ok({})
}

part1 : Str -> U64
part1 = |line| {
	dbg line
	buttons = line.split_on(" ").keep_oks(parse_button)
	dbg buttons
	cs = List.from_iter((0..=3).iter()).map(|n|combinations(buttons, n)).join()
	vals = cs.map(|bs| bs.fold(0, step))
	Set.from_list(vals).to_list().sum()
}

combinations : List(a), U64 -> List(List(a))
combinations = |xs, k| go([[]], xs, k)

go : List(List(a)), List(a), U64 -> List(List(a))
go = |acc, xs, k| {
    match k {
        0 => acc
        _ => {
            next = xs.fold(
                [],
                |out, x| out.concat(acc.map(|rest| [x].concat(rest))),
            )
            go(next, xs, k - 1)
        }
    }
}

Button : [Bksp, Change(U8, U8), Digit(U64), Div(U64), Mult(U64), Oct]

step : U64, Button -> U64
step = |s, b| {
	match b {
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
	}
	# |> (|n| {
	# 	dbg (s, b, n)
	# 	n
	# })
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
