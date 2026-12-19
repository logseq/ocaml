(* Validation suite for OCaml Windows ARM64 - exercises the risky paths *)
let test name f =
  try f (); Printf.printf "PASS: %s\n%!" name
  with e -> Printf.printf "FAIL: %s: %s\n%!" name (Printexc.to_string e)

(* 1. deep recursion + fiber stack growth *)
let rec deep n = if n = 0 then 0 else 1 + deep (n - 1)

(* 2. stack overflow must raise, not crash - exercises the VEH handler *)
let rec infinite n = 1 + infinite (n + 1)

(* 3. GC stress with allocation *)
let gc_stress () =
  let acc = ref [] in
  for i = 1 to 100000 do acc := (i, string_of_int i) :: !acc done;
  Gc.full_major ();
  List.length !acc

(* 4. effects/effect handlers - fiber switching on arm64 *)
type _ Effect.t += Ask : int -> int Effect.t
let effects () =
  let open Effect.Deep in
  match_with (fun () -> 1 + Effect.perform (Ask 41)) ()
    { retc = (fun x -> x);
      exnc = (fun e -> raise e);
      effc = (fun (type a) (e : a Effect.t) ->
        match e with
        | Ask n -> Some (fun (k : (a, _) continuation) -> continue k n)
        | _ -> None) }

(* 5. callbacks and exceptions across frames *)
let exn_test () =
  let rec thrower n = if n = 0 then raise (Invalid_argument "deep") else thrower (n-1) in
  try ignore (thrower 50); -1 with Invalid_argument _ -> 42

let () =
  test "deep recursion 100k" (fun () -> assert (deep 100000 = 100000));
  test "gc stress" (fun () -> assert (gc_stress () = 100000));
  test "effects" (fun () -> assert (effects () = 42));
  test "deep exception" (fun () -> assert (exn_test () = 42));
  test "stack overflow raises" (fun () ->
    (try ignore (infinite 0); assert false
     with Stack_overflow -> ()));
  print_endline "ALL TESTS DONE"
