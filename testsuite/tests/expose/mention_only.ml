(* Compiled with [-no-alias-deps -expose Bar Foo]: [Foo] is only mentioned, its
   components are not accessed. *)
module X = Foo
