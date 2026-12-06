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
	links = parse_into_adj(lines)
	(by_depth, max_depth) = get_depth(links)
	by_depth.get(max_depth) ?? Set.empty()
}

# Parsing

parse = |line| match line {
	"${lhs}-${rhs}" => Ok((lhs, rhs.split_on(",")))
	_ => Err(Malformed)
}

parse_into_adj = |lines| {
	# Links from all known nodes
	var $links = Dict.empty()

	for line in lines {
		match parse(line) {
			Ok((lhs, rhs)) => {
				pairs = rhs.map(|r| (lhs, r))
				for (l, r) in pairs {
					bar = |d, k, v| d.update(
						k,
						|cur| match cur {
							Ok(rhs1) => Ok(rhs1.insert(v))
							_ => Ok(Set.single(v))
						},
					)
					$links = bar($links, l, r)
					$links = bar($links, r, l)
				}
			}
			_ => {}
		}
	}
	$links
}

get_depth = |links| {
	var $links = links

	# Peel off outside layer until only centre node left
	var $by_depth = Dict.empty()
	var $depth = 0

	while $links.len() > 1 {
		outer_nodes = Set.from_list($links.keys().keep_if(
			|n| match $links.get(n) {
				Ok(ls) => ls.len()
				_ => 0
			} <= 3,
		))
		$by_depth = $by_depth.insert($depth, outer_nodes)
		$depth = $depth + 1

		# Drop links to/from outer nodes
		$links = $links.drop_if(|(k, _)| outer_nodes.contains(k))
		for k in $links.keys() {
			$links = $links.update(
				k,
				|cur| match cur {
					Ok(rhs) => Ok(rhs.difference(outer_nodes))
					x => x
				},
			)
		}
	}

	# Insert final item
	$by_depth = $by_depth.insert($depth, Set.from_list($links.keys()))

	($by_depth, $depth)
}
