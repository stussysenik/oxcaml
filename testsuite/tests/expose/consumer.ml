(* Compiled WITHOUT [-expose]: [use_foo.cmi] does not mention [Foo], the type
   of [Use_foo.y] is recorded as [Bar.t]. *)
let z : Bar.t = Use_foo.y
