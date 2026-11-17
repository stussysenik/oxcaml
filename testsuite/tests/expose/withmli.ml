(* References [Foo], resolved via [-expose Bar Foo]; checked against
   withmli.mli, which was also compiled with -expose. *)
let w = Foo.x
