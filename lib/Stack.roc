Stack(a) := [Nil, Node(a, Stack(a))].{
	create_empty : () -> Stack(a)
	create_empty = || Nil

	create_with : a -> Stack(a)
	create_with = |a| create_empty().push(a)

	length : Stack(a) -> U32
	length = |s| {
		increment_onto : Stack(a), U32 -> U32
		increment_onto = |n, acc| match n {
			Nil => acc
			Node(_h, t) => increment_onto(t, acc + 1)
		}
		increment_onto(s, 0)
	}

	push : Stack(a), a -> Stack(a)
	push = |t, h| Node(h, t)

	pop : Stack(a) -> Try((Stack(a), a), [EmptyList])
	pop = |s| match s {
		Nil => Err(EmptyList)
		Node(h, t) => Ok((t, h))
	}

	is_empty : Stack(a) -> Bool
	is_empty = |s| match s {
		Nil => True
		_ => False
	}

	reverse : Stack(a) -> Stack(a)
	reverse = |s| {
		reverse_onto : Stack(a), Stack(a) -> Stack(a)
		reverse_onto = |n, acc| match n {
			Nil => acc
			Node(h, t) => reverse_onto(t, Node(h, acc))
		}
		reverse_onto(s, Nil)
	}

	to_iter : Stack(a) -> Iter(a)
	to_iter = |s| {
		next = |s1| match s1 {
			Nil => Err(NoMore)
			Node(h, t) => Ok((h, t))
		}
		Iter.custom(s, Err(Unknown), next)
	}
}

expect Stack.create_empty().length() == 0
expect Stack.create_with(42).length() == 1
expect Stack.create_with(42).push(3).length() == 2

expect Stack.create_empty().is_empty() == True
expect Stack.create_empty().push(42).is_empty() == False
expect Stack.create_with(42).is_empty() == False

expect Stack.create_empty().pop().is_err()
expect Stack.create_empty().pop().err_or(Fail) == EmptyList
expect Stack.create_empty().push(42).pop()?.1 == 42
expect Stack.create_empty().push(1).push(2).push(3).pop()?.1 == 3

expect Stack.create_empty().push(42).reverse().length() == 1
expect Stack.create_empty().push(42).reverse().pop()?.1 == 42
expect Stack.create_empty().push(1).push(2).push(3).reverse().pop()?.1 == 1

expect Stack.create_empty().to_iter().collect() == []
expect Stack.create_empty().push(1).to_iter().collect() == [1]
expect [1,2,3,4].fold(Stack.create_empty(), Stack.push).to_iter().collect() == [4,3,2,1]
