(* Compiled with [-expose Outer.Bar Foo]: [Foo] is the submodule [Bar] of the
   hidden dependency [Outer]. [only_outer] exists only in [Outer.Bar]. *)
let y = Foo.only_outer
