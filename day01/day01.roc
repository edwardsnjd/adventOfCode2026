#! /usr/bin/env roc

app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdin
import pf.Stdout

main! = |_args| {
	lines = Stdin.lines().map(|l| l ?? "").collect!()
	numbers = lines.map_try(U32.from_str)?

	numbers |> part1 |> print!
	numbers |> part2 |> print!

	Ok({})
}

part1 = |numbers| {
	by_popularity = counts(numbers).to_list().sort_by(snd).map(fst)
	by_popularity.take_last(3) |> product
}

part2 = |numbers| {
	by_popularity = counts(numbers).to_list().sort_by(snd).map(fst)
	by_popularity.take_first(3) |> product
}

counts = |items| {
	increment_item = |item_count| item_count.catch(|_| 1.U32, |c| c + 1) |> Ok
	items.fold(Dict.empty(), |acc, item| Dict.update(acc, item, increment_item))
}

fst = |(a, _)| a

snd = |(_, b)| b

product = |xs| xs.fold(1.U32, |acc, x| acc * x)

print! = |x| Stdout.line!(x.to_str()) ?? {}
