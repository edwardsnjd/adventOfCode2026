#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin
import pf.Stdout

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()
	numbers = lines.map_try(U32.from_str)?

	Stdout.line!("Part1: ${part1(numbers).to_str()}")?
	Stdout.line!("Part2: ${part2(numbers).to_str()}")?

	Ok({})
}

part1 = |numbers| {
	most_popular = counts(numbers).to_list().sort_by_reversed(snd).map(fst)
	product(most_popular.take_first(3))
}

part2 = |numbers| {
	least_popular = counts(numbers).to_list().sort_by(snd).map(fst)
	product(least_popular.take_first(3))
}

counts = |items| {
	increment_item = |item_count| Ok(item_count.catch(|_| 1.U32, |c| c + 1))
	items.fold(Dict.empty(), |acc, item| Dict.update(acc, item, increment_item))
}

fst = |(a, _)| a

snd = |(_, b)| b

product = |xs| xs.fold(1.U32, |acc, x| acc * x)
