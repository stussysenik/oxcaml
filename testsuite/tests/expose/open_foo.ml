(* Compiled with [-expose Bar Foo -open Foo]: the [-open] refers to the name
   exposed before it, so [x] is [Bar.x]. *)
let y = x
