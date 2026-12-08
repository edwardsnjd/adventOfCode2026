#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin
import pf.Stdout

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()

	lines |> part1 |> print!
	_ = lines |> part2 |> Stdout.line!

	Ok({})
}

print! = |x| dbg x

part1 = |lines| {
	links = parse_into_adj(lines)
	(by_depth, max_depth) = get_depth(links)
	by_depth.get(max_depth) ?? Set.empty()
}

part2 = |lines| {
	links = parse_into_adj(lines)
	to_dot(links)

	# (by_depth, _max_depth) = get_depth(links)
	# by_depth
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

to_dot : Dict(Str, Set(Str)) -> Str
to_dot = |links| {
	List.from_iter(links.iter()).map(
		|(l, rs)| {
			r = List.from_iter(rs.iter()) |> Str.join_with(", ")
			"${l} -> { ${r} }"
		},
	) |> Str.join_with("\n")
}

get_depth : Dict(Str, Set(Str)) -> (Dict(U64, Set(Str)), U64)
get_depth = |links| {
	var $links = links

	# Peel off outside layer until only centre node left
	var $by_depth = Dict.empty()
	var $depth = 0

	while $links.len() > 1 {
		blah = $links.iter().map(|(n, ls)| (n, ls.len()))
		outer_nodes = Set.from_list(List.from_iter(blah).keep_oks(|(n, l)| if (l < 3) Ok(n) else Err(Nope)))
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

bfs : Dict(Str, Set(Str)), Str, Str -> List(Str)
bfs = |links, start, target| {
	var $todo = [[start]]
	var $visited = Set.empty()

	while (!$todo.is_empty()) {
		path = $todo.last() ?? []
		$todo = $todo.drop_last(1)

		match path {
			[.., node] => {
				if !$visited.contains(node) {
					$visited = $visited.insert(node)

					if (node == target) return path

					adjacents = links.get(node) ?? Set.empty()
					for adjacent in adjacents.iter() {
						new_path = path.append(adjacent)
						$todo = $todo.append(new_path)
					}
				}
			}
			_ => break
		}
	}

	[]
}

links = parse_into_adj(["A-B", "B-C", "C-D", "D-E", "E-F", "B-G", "G-H", "H-I", "I-J", "J-K", "K-L"])
expect bfs(links, "A", "B") == ["A", "B"]
expect bfs(links, "A", "H") == ["A", "B", "G", "H"]
expect bfs(links, "A", "X") == []
