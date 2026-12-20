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

Coord : (U64, U64)

Direction : [Up, Dn, Lt, Rt]

DirectionPair : (Direction, Try(Coord, [Unknown, Overflow]))

Grid : List(List(Cell))

Cell : [BL, BR, Empty, Hr, Ob, TL, TR, Vr]

LinkStatus : [L, O, X]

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

link_status : Grid, DirectionPair -> LinkStatus
link_status = |g, (d, mc)| match mc {
	Ok(c) => match at_coord(g, c) {
		Ok(cell) => match cell {
			Empty => O
			Vr | TL | TR if d == Up => L
			Hr | TR | BR if d == Rt => L
			Vr | BL | BR if d == Dn => L
			Hr | TL | BL if d == Lt => L
			_ => X
		}
		Err(_) => X
	}
	Err(_) => X
}

resolve : Grid, Coord -> Grid
resolve = |g, (x, y) as c| {
	around : List(LinkStatus)
	around = [
		(Up, y.minus_try(1).map_ok(|y1| (x, y1))),
		(Rt, x.plus_try(1).map_ok(|x1| (x1, y))),
		(Dn, y.plus_try(1).map_ok(|y1| (x, y1))),
		(Lt, x.minus_try(1).map_ok(|x1| (x1, y))),
	].map(|(d, mc)| link_status(g, (d, mc)))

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

parse_lines : List(Str) -> Grid
parse_lines = |lines| lines.map(parse_line)

parse_line : Str -> List(Cell)
parse_line = |line| line.to_utf8().keep_oks(parse_char)

parse_char : U8 -> Try(Cell, _)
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
