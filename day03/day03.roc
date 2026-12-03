#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()

	part1(lines)? |> print!
	part2(lines)? |> print!

	Ok({})
}

print! = |x| dbg x

part1 = |lines| find_tree_squares(lines, |_side| 0..=0)

part2 = |lines| find_tree_squares(lines, |side| 0..=(side - 1 - 1))

find_tree_squares = |lines, rotations| {
	grid : Grid(Bool)
	grid = Grid.(lines.map(|l| l.to_utf8().map(|c| c == '#')))

	(w, h) = grid.dim()

	$count : U32
	var $count = 0

	for side in 2..=w {
		for y in 0..<(h - side + 1) {
			for x in 0..<(w - side + 1) {
				for shift in rotations(side) {
					# Oof! 4 nested loops...
					corners = [
						(x + shift, y),
						(x + side - 1, y + shift),
						(x, y + side - 1 - shift),
						(x + side - 1 - shift, y + side - 1),
					]
					trees = corners.keep_if(|c| grid.get(c) ?? False)
					if trees.len() == 4 {
						$count = $count + 1
					}
				}
			}
		}
	}

	Ok($count)
}

Grid(a) := List(List(a)).{
	unwrap : Grid(a) -> List(List(a))
	unwrap = |Grid.(rows)| rows

	get : Grid(a), (U64, U64) -> Try(a, [OutOfBounds])
	get = |g, (x, y)| g.unwrap().get(y)?.get(x)

	dim : Grid(a) -> (U64, U64)
	dim = |g| ((g.unwrap().first() ?? []).len(), g.unwrap().len())
}
