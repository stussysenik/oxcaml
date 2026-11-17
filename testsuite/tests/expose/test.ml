(* TEST
(* Tests the -expose and -open-expose flags.

   [-expose <module> <name>] lets the source of the compiled unit refer to the
   hidden dependency [<module>] as [<name>]. The unit's interface is
   unaffected: it mentions the module under its real name.

   [-open-expose <module>] opens the hidden dependency [<module>], which
   itself stays hidden.

   Module [Bar] (in subdirectory [lib]) is a hidden dependency, via [-H lib];
   the source refers to a module [Foo] that only exists via
   [-expose Bar Foo]. *)

 subdirectories = "lib";
 readonly_files =
   "use_foo.ml consumer.ml withmli.mli withmli.ml consumer_mli.ml \
    collide.ml collide_consumer.ml dup_expose.ml open_foo.ml \
    mention_only.ml mention_only_consumer.ml misspelt.ml old_name.ml \
    hide.ml dotted.ml open_dotted.ml";

 setup-ocamlc.byte-build-env;
 flags = "-nostdlib -nopervasives -I lib";
 module = "lib/bar.ml";
 ocamlc.byte;

 (* [-expose Bar Foo] lets [use_foo.ml] refer to [Foo]. *)
 flags = "-nostdlib -nopervasives -H lib -expose Bar Foo";
 module = "use_foo.ml";
 ocamlc.byte;

 (* A consumer compiled WITHOUT -expose sees [Use_foo.y : Bar.t]. *)
 flags = "-nostdlib -nopervasives -I lib";
 module = "consumer.ml";
 ocamlc.byte;

 {
   (* [-i] under [-expose] prints [val y : Bar.t]. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo -i";
   module = "use_foo.ml";
   ocamlc.byte;
   compiler_reference = "${test_source_directory}/expose_i.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* Without -expose, [Foo] is unbound. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib";
   module = "use_foo.ml";
   ocamlc_byte_exit_status = "2";
   ocamlc.byte;
   compiler_reference =
     "${test_source_directory}/unbound_foo.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* The module stays hidden under its own name. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo";
   module = "old_name.ml";
   ocamlc_byte_exit_status = "2";
   ocamlc.byte;
   compiler_reference = "${test_source_directory}/old_name.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* ... unless it is exposed under its own name. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Bar";
   module = "old_name.ml";
   ocamlc.byte;
 }{
   (* The module must be a hidden dependency. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -I lib -expose Bar Foo";
   module = "use_foo.ml";
   ocamlc_byte_exit_status = "2";
   ocamlc.byte;
   compiler_reference =
     "${test_source_directory}/not_hidden.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* Separate .mli and .ml, both compiled with -expose: the name resolves on
      both sides, and the implementation matches the interface. A consumer
      then uses [Withmli.w] without any flag. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo";
   module = "withmli.mli";
   ocamlc.byte;
   module = "withmli.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -I lib";
   module = "consumer_mli.ml";
   ocamlc.byte;
 }{
   (* The unit defines its own [Foo], which shadows [-expose Bar Foo]. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo";
   module = "collide.ml";
   ocamlc.byte;
   (* A consumer (no -expose) sees [Collide.Foo] as the unit's own generative
      functor. *)
   flags = "-nostdlib -nopervasives -I lib";
   module = "collide_consumer.ml";
   ocamlc.byte;
 }{
   (* Repeated [-expose] under the same name: the last one wins, so [Foo]
      resolves to [Baz] and [Foo.only_baz] (present only in [Baz])
      type-checks. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   module = "lib/baz.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo -expose Baz Foo";
   module = "dup_expose.ml";
   ocamlc.byte;
 }{
   (* [-expose] and [-open] are processed in command-line order: an [-open]
      can refer to a name exposed before it... *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo -open Foo";
   module = "open_foo.ml";
   ocamlc.byte;
 }{
   (* ... but not to one exposed after it. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -open Foo -expose Bar Foo";
   module = "open_foo.ml";
   ocamlc_byte_exit_status = "2";
   ocamlc.byte;
   compiler_reference =
     "${test_source_directory}/open_before_expose.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* [Foo] is only mentioned, under [-no-alias-deps]: a consumer still
      resolves the module. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -no-alias-deps -expose Bar Foo";
   module = "mention_only.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -I lib";
   module = "mention_only_consumer.ml";
   ocamlc.byte;
 }{
   (* Exposed names are offered as spelling suggestions. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Bar Foo";
   module = "misspelt.ml";
   ocamlc_byte_exit_status = "2";
   ocamlc.byte;
   compiler_reference = "${test_source_directory}/misspelt.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* [-open-expose Bar]: the contents of [Bar] are in scope, but [Bar] itself
      stays hidden. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/bar.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -open-expose Bar";
   module = "hide.ml";
   ocamlc_byte_exit_status = "2";
   ocamlc.byte;
   compiler_reference = "${test_source_directory}/hide.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* The exposed module can be a path into a hidden dependency. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/outer.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -expose Outer.Bar Foo -i";
   module = "dotted.ml";
   ocamlc.byte;
   compiler_reference = "${test_source_directory}/dotted.ocamlc.reference";
   check-ocamlc.byte-output;
 }{
   (* Likewise for [-open-expose]. *)
   setup-ocamlc.byte-build-env;
   flags = "-nostdlib -nopervasives -I lib";
   module = "lib/outer.ml";
   ocamlc.byte;
   flags = "-nostdlib -nopervasives -H lib -open-expose Outer.Bar";
   module = "open_dotted.ml";
   ocamlc.byte;
 }
*)
