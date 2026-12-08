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
	info = lines.keep_oks(parse)
	map = info.fold(Dict.empty(), |acc, (lhs, d)| acc.insert(lhs, d))
	resolve(map, "SHOVEL", Dict.empty()).0
}

part2 = |lines| {
	info = lines.keep_oks(parse)
	map = info.fold(Dict.empty(), |acc, (lhs, d)| acc.insert(lhs, d))
	all = map.keys().fold(Dict.empty(), |acc, s| resolve(map, s, acc).1)
	all.values()
}

## Resolve using the dict and cache
resolve = |d, s, cache| match cache.get(s) {
	Ok(coord) => (coord, cache)
	_ => {
		match d.get(s) {
			Ok(Absolute(coord)) => {
				(coord, cache.insert(s, coord))
			}
			Ok(Relative((dx, dy), a)) => {
				((ax, ay), ca) = resolve(d, a, cache)
				coord = (ax + dx, ay + dy)
				(coord, ca.insert(s, coord))
			}
			Ok(Midway(a, b)) => {
				((ax, ay), ca) = resolve(d, a, cache)
				((bx, by), cb) = resolve(d, b, ca)
				coord = ((ax + bx) / 2, (ay + by) / 2)
				(coord, cb.insert(s, coord))
			}
			_ => {
				coord = (0, 0)
				(coord, cache.insert(s, coord))
			}
		}
	}
}

parse = |line| match line {
	"${lhs} is at ${sx},${sy}" => {
		x = I64.from_str(sx)?
		y = I64.from_str(sy)?
		Ok((lhs, Absolute((x, y))))
	}
	"${lhs} is between ${sa} and ${sb}" => Ok((lhs, Midway(sa, sb)))
	"${lhs} is ${sdx},${sdy} from ${a}" => {
		dx = I64.from_str(sdx)?
		dy = I64.from_str(sdy)?
		Ok((lhs, Relative((dx, dy), a)))
	}
	_ => Err(Unknown)
}
