(* Compiled with [-open-expose Bar]: [x] is [Bar.x], but [Bar] itself stays
   hidden. *)
let y = x
let z = Bar.x
