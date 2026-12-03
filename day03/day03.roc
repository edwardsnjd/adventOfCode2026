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
	var $count = 0.U32

	grid = Grid.(lines.map(|l| l.to_utf8().map(|c| c == '#')))
	(w, h) = grid.dim()

	for s in 2..=w { # square has side 2+
		for y in 0..<(h - s + 1) { # skip if square OOB
			for x in 0..<(w - s + 1) { # skip if square OOB
				for d in rotations(s) { # Oof! 4 loops...
					corners = [
						(x + d, y),
						(x + s - 1, y + d),
						(x, y + s - 1 - d),
						(x + s - 1 - d, y + s - 1),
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
	get : Grid(a), (U64, U64) -> Try(a, [OutOfBounds])
	get = |Grid.(rows), (x, y)| rows.get(y)?.get(x)

	dim : Grid(a) -> (U64, U64)
	dim = |Grid.(rows)| ((rows.first() ?? []).len(), rows.len())
}
