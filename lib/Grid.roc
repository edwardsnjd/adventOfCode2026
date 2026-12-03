## Helper to access a rectangular grid (list of lists).
Grid(a) := List(List(a)).{

	## Find the dimensions, (w,h)
	dim : Grid(a) -> (U64, U64)
	dim = |Grid.(rows)| ((rows.first() ?? []).len(), rows.len())

	## Try to get the item at (x,y)
	get : Grid(a), (U64, U64) -> Try(a, [OutOfBounds])
	get = |Grid.(rows), (x, y)| rows.get(y)?.get(x)
}

expect Grid.([[0, 1], [2, 3]]).dim() == (2, 2)
expect {
	grid = Grid.([[0, 1], [2, 3]])
	coords = [(0, 0), (1, 0), (0, 1), (1, 1)]
	vals = coords.keep_oks(|c| grid.get(c))
	vals == [0, 1, 2, 3]
}
