LinkedList(a) :: [Empty, Node({ value : a, next : LinkedList(a) })].{
	create_empty : () -> LinkedList(a)
	create_empty = || Empty

	create_with : a -> LinkedList(a)
	create_with = |a| create_empty().push(a)

	length : LinkedList(a) -> U32
	length = |l| {
		helper : LinkedList(a), U32 -> U32
		helper = |n, acc|
			match n {
				Empty => acc
				Node({ next, .. }) => helper(next, acc + 1)
			}
		helper(l, 0)
	}

	push : LinkedList(a), a -> LinkedList(a)
	push = |l, a| Node({ value: a, next: l })

	pop : LinkedList(a) -> Try((LinkedList(a), a), [EmptyList])
	pop = |l|
		match l {
			Node({ value, next }) => Ok((next, value))
			Empty => Err(EmptyList)
		}

	is_empty : LinkedList(a) -> Bool
	is_empty = |l|
		match l {
			Empty => True
			_ => False
		}
}

Item(a) : [Node(a), Nil]

Node(a) : { value : a, nxt : Item(a) }

expect LinkedList.create_empty().length() == 0
expect LinkedList.create_with(42).length() == 1
expect LinkedList.create_with(42).push(3).length() == 2

expect LinkedList.create_empty().is_empty() == True
expect LinkedList.create_empty().push(42).is_empty() == False
expect LinkedList.create_with(42).is_empty() == False

expect LinkedList.create_empty().pop().is_err()
expect LinkedList.create_empty().pop().err_or(Fail) == EmptyList
expect LinkedList.create_empty().push(42).pop()?.1 == 42
expect LinkedList.create_empty().push(42).push(3).pop()?.1 == 3
