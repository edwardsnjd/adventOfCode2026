#! /usr/bin/env roc

import lib/LinkedList

main! = |_args| {
  var $l = LinkedList.create_empty()
  echo!("${$l.length().to_str()}\n")

  $l = $l.push(42)
  echo!("${$l.length().to_str()}\n")

  Ok({})
}
