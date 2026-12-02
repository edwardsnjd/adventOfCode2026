import Stack

Queue(a) :: { f : Stack(a), r : Stack(a) }.{
	create_empty : () -> Queue(a)
	create_empty = || { f: Stack.create_empty(), r: Stack.create_empty() }

	create_with : a -> Queue(a)
	create_with = |a| create_empty().push(a)

	length : Queue(a) -> U32
	length = |{ f, r }| f.length() + r.length()

	push : Queue(a), a -> Queue(a)
	push = |{ f, r }, a| { f, r: r.push(a) }

	pop : Queue(a) -> Try((Queue(a), a), [EmptyQueue])
	pop = |{ f, r }|
		match (f.is_empty(), r.is_empty()) {
			(False, _) => {
				# Front queue has something so pop it
				(f1, a) = f.pop() ? |_| EmptyQueue
				Ok(({ f: f1, r }, a))
			}
			(True, False) => {
				# Front queue is empty so reverse back queue
				pop({f: r.reverse(), r: f})
			}
			(True, True) => Err(EmptyQueue)
		}

	is_empty : Queue(a) -> Bool
	is_empty = |{ f, r }| f.is_empty() and r.is_empty()

	to_iter : Queue(a) -> Iter(a)
	to_iter = |q| {
		next = |q1| match q1.pop() {
			Err(_) => Err(NoMore)
			Ok((q2, a)) => Ok((a, q2))
		}
		Iter.custom(q, Err(Unknown), next)
	}
}

expect Queue.create_empty().length() == 0
expect Queue.create_with(42).length() == 1
expect Queue.create_with(42).push(3).length() == 2

expect Queue.create_empty().is_empty() == True
expect Queue.create_empty().push(42).is_empty() == False
expect Queue.create_with(42).is_empty() == False

expect Queue.create_empty().pop().is_err()
expect Queue.create_empty().pop().err_or(Fail) == EmptyQueue
expect Queue.create_empty().push(42).pop()?.1 == 42
expect Queue.create_empty().push(42).push(3).pop()?.1 == 42

expect Queue.create_empty().to_iter().collect() == []
expect Queue.create_empty().push(1).to_iter().collect() == [1]
expect [1,2,3,4].fold(Queue.create_empty(), Queue.push).to_iter().collect() == [1,2,3,4]
