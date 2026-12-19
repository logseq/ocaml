let () =
  if not Dynlink.is_native then begin
    print_endline "SKIP: bytecode dynlink not exercised here"; exit 0
  end;
  try
    Dynlink.loadfile (Sys.argv.(1));
    print_endline "PASS: dynlink cmxs load";
    let v = Registry.run () in
    if v = 42 then print_endline "PASS: dynlink plugin execution correct"
    else Printf.printf "FAIL: plugin returned %d\n%!" v
  with Dynlink.Error e ->
    Printf.printf "FAIL: dynlink: %s\n%!" (Dynlink.error_message e)
