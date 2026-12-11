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

part1 = |lines| solve(lines).get("SHOVEL")

part2 = |lines| lines |> solve |> Dict.values |> find_xs

find_xs : List(Coord) -> List(_)
find_xs = |coords| {
	top_rs = |(x1, y1)| coords.keep_if(|(x2, y2)| x2 > x1 and y2 == y1)
	bot_ls = |(x1, y1)| coords.keep_if(|(x3, y3)| x3 == x1 and y3 > y1)
	bot_rs = |(x1, y1), (w, h)| coords.keep_if(|(x4, y4)| x4 == x1 + w and y4 == y1 + h)
	mids = |(x1, y1), (w, h)| coords.keep_if(|(xc, yc)| xc == x1 + (w / 2) and yc == y1 + (h / 2))

	var $xs = []
	for (x1, y1) as tl in coords {
		for (x2, _y2) in top_rs(tl) {
			for (_x3, y3) in bot_ls(tl) {
				dim = (x2 - x1, y3 - y1)
				brs = bot_rs(tl, dim)
				ms = mids(tl, dim)
				$xs = match (brs, ms) {
					([_, ..], [m, ..]) => $xs.append((m, dim))
					_ => $xs
				}
			}
		}
	}
	$xs
}

solve = |lines| {
	info : List(Info)
	info = lines.keep_oks(parse)

	nodes = find_nodes(info)
	infod = nodes.fold(
		Dict.empty(),
		|acc, n| acc.insert(n, info.keep_if(|i| extract_nodes(i).contains(n))),
	)

	var $cache = Dict.empty()
	while True {
		c = resolve_some($cache, infod)
		if (c.len() == $cache.len()) break
		$cache = c
	}
	$cache
}

resolve_some : Cache, Dict(Str, List(Info)) -> Cache
resolve_some = |cache, infod| {
	nodes = Set.from_list(infod.keys())
	resolved = Set.from_list(cache.keys())
	unresolved = nodes.difference(resolved)

	# dbg (nodes.len(), resolved.len(), unresolved.len())

	unresolved.fold(
		cache,
		|acc, n| {
			resolve_one(n, acc, infod.get(n)).catch(
				|_| acc,
				|coord| acc.insert(n, coord),
			)
		},
	)
}

resolve_one : Str, Cache, Try(List(Info), _) -> Try(Coord, _)
resolve_one = |n, c, i| match i {
	Ok(infos) => infos.fold(
		Err(Unknown),
		|acc, (l, d)| match acc {
			Ok(coord) => Ok(coord) # shortcircuit
			_ => match d {
				Absolute((x, y)) => Ok((x, y))
				Relative((dx, dy), a) => match (c.get(l), c.get(a)) {
					(Err(_), Ok((ax, ay))) if n == l => Ok((ax + dx, ay + dy))
					(Ok((lx, ly)), Err(_)) if n == a => Ok((lx - dx, ly - dy))
					_ => acc
				}
				Midway(a, b) => match (c.get(l), c.get(a), c.get(b)) {
					(Err(_), Ok((ax, ay)), Ok((bx, by))) if n == l => Ok(((ax + bx) / 2, (ay + by) / 2))
					(Ok((lx, ly)), Err(_), Ok((bx, by))) if n == a => Ok(((2 * lx) - bx, (2 * ly) - by))
					(Ok((lx, ly)), Ok((ax, ay)), Err(_)) if n == b => Ok(((2 * lx) - ax, (2 * ly) - ay))
					_ => acc
				}
			}
		},
	)
	_ => Err(Unknown)
}

find_nodes : List(Info) -> Set(Str)
find_nodes = |info| info.map(extract_nodes).join() |> Set.from_list

extract_nodes = |(lhs, d)| match d {
	Absolute(_) => [lhs]
	Relative(_, a) => [lhs, a]
	Midway(a, b) => [a, lhs, b]
}

Cache : Dict(Str, Coord)

Info : (Str, Data)

Coord : (I64, I64)

Offset : (I64, I64)

Data : [Absolute(Coord), Relative(Offset, Str), Midway(Str, Str)]

parse : Str -> Try(Info, _)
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
