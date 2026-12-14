#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()
	lines |> part1 |> print!
	Ok({})
}

print! = |x| dbg x

part1 = |lines| {
	var $grid = parse_lines(lines)
	dims = measure($grid)

	while True {
		new_grid = all_coords(dims).fold($grid, resolve)
		if ($grid == new_grid) break
		$grid = new_grid
	}

	cost($grid)
}

cost = |grid| {
	dims = measure(grid)
	all_coords(dims).fold(
		0,
		|acc, (x, y)| {
			bc = at_coord(grid, (x, y)).map_ok(base_cost) ?? 0
			sc = 1 + (x * 1000) + y
			acc + (bc * sc)
		},
	)
}

base_cost = |v| match v {
	Vr => 2
	Hr => 3
	TL => 5
	TR => 7
	BL => 11
	BR => 13
	_ => 0
}

resolve = |g, (x, y) as c| {
	foo = |mc, i| match mc {
		Ok(c1) => match at_coord(g, c1) {
			Ok(cell) => match cell {
				Empty => O
				v => match v {
					Vr | TL | TR if i == 0 => L
					Hr | TR | BR if i == 1 => L
					Vr | BL | BR if i == 2 => L
					Hr | TL | BL if i == 3 => L
					_ => X
				}
			}
			_ => X
		}
		_ => X
	}

	# U, R, D, L
	around = [
		if (y > 0) Ok((x, y - 1)) else Err(Unknown),
		Ok((x + 1, y)),
		Ok((x, y + 1)),
		if (x > 0) Ok((x - 1, y)) else Err(Unknown),
	].map_with_index(foo)

	match at_coord(g, c) {
		Ok(Empty) => match around {
			# 2 blocked, must be other 2
			[X, X, _, _] => set_at(g, c, TR)
			[X, _, X, _] => set_at(g, c, Hr)
			[X, _, _, X] => set_at(g, c, TL)
			[_, X, X, _] => set_at(g, c, BR)
			[_, X, _, X] => set_at(g, c, Vr)
			[_, _, X, X] => set_at(g, c, BL)
			# 2 linked, must be those
			[L, L, _, _] => set_at(g, c, BL)
			[L, _, L, _] => set_at(g, c, Vr)
			[L, _, _, L] => set_at(g, c, BR)
			[_, L, L, _] => set_at(g, c, TL)
			[_, L, _, L] => set_at(g, c, Hr)
			[_, _, L, L] => set_at(g, c, TR)
			_ => g
		}
		_ => g
	}
}

parse_lines = |lines| lines.map(parse_line)

parse_line = |line| line.to_utf8().keep_oks(parse_char)

parse_char = |char| match char {
	'#' => Ok(Ob)
	'.' => Ok(Empty)
	'F' => Ok(TL)
	'7' => Ok(TR)
	'L' => Ok(BL)
	'J' => Ok(BR)
	'-' => Ok(Hr)
	'|' => Ok(Vr)
	_ => Err(Unknown)
}

measure = |g| {
	h = g.len()
	w = (g.first() ?? []).len()
	(w, h)
}

at_coord = |grid, (x, y)| {
	row = grid.get(y)?
	cell = row.get(x)?
	Ok(cell)
}

set_at = |grid, (x, y), cell| {
	row = grid.get(y) ?? []
	new_row = row.set(x, cell) ?? []
	grid.set(y, new_row) ?? grid
}

all_coords = |(w, h)| {
	max = w * h
	Iter.custom(
		0,
		Ok(max),
		|i| if (i < max) Ok(((i % w, i / w), i + 1)) else Err(NoMore),
	)
}
