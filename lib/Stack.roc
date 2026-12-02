Stack(a) :: [Empty, Node({ value : a, next : Stack(a) })].{
	create_empty : () -> Stack(a)
	create_empty = || Empty

	create_with : a -> Stack(a)
	create_with = |a| create_empty().push(a)

	length : Stack(a) -> U32
	length = |l| {
		helper : Stack(a), U32 -> U32
		helper = |n, acc|
			match n {
				Empty => acc
				Node({ next, .. }) => helper(next, acc + 1)
			}
		helper(l, 0)
	}

	push : Stack(a), a -> Stack(a)
	push = |l, a| Node({ value: a, next: l })

	pop : Stack(a) -> Try((Stack(a), a), [EmptyList])
	pop = |l|
		match l {
			Node({ value, next }) => Ok((next, value))
			Empty => Err(EmptyList)
		}

	is_empty : Stack(a) -> Bool
	is_empty = |l|
		match l {
			Empty => True
			_ => False
		}
}

Item(a) : [Node(a), Nil]

Node(a) : { value : a, nxt : Item(a) }

expect Stack.create_empty().length() == 0
expect Stack.create_with(42).length() == 1
expect Stack.create_with(42).push(3).length() == 2

expect Stack.create_empty().is_empty() == True
expect Stack.create_empty().push(42).is_empty() == False
expect Stack.create_with(42).is_empty() == False

expect Stack.create_empty().pop().is_err()
expect Stack.create_empty().pop().err_or(Fail) == EmptyList
expect Stack.create_empty().push(42).pop()?.1 == 42
expect Stack.create_empty().push(42).push(3).pop()?.1 == 3
