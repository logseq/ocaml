(* shared between host and plugin: plugin registers its implementation at load time *)
let impl : (unit -> int) option ref = ref None
let register f = impl := Some f
let run () = match !impl with Some f -> f () | None -> -1
