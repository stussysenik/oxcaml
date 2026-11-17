(* [-expose Bar Foo -expose Baz Foo]: the later one shadows the earlier one, so
   [Foo] resolves to [Baz]. [Foo.only_baz] exists only in [Baz]. *)
let y = Foo.only_baz
