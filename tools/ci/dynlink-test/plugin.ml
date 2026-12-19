(* compiled to plugin.cmxs: exercises adrp/add global access, branch26 calls,
   pageoffset data refs in the dynlinked image *)
let large_table = Array.init 1024 (fun i -> i * 3 + 1)
let global_string = "arm64 dynlink relocation validation"
let rec fib n = if n < 2 then n else fib (n - 1) + fib (n - 2)
let compute () =
  let acc = ref 0 in
  for i = 0 to 100 do acc := !acc + large_table.(i mod 1024) done;
  !acc + fib 10 + String.length global_string
let () = Registry.register (fun () -> if compute () > 0 then 42 else 0)
