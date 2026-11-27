import Lake
open Lake DSL

package «CardanoBlaster» where
  moreLeanArgs := #["--threads=4"]
  moreLinkArgs :=
    if System.Platform.isOSX then
      #["-Wl,-rpath,@loader_path", "-Wl,-rpath,@loader_path/../../packages/Blaster/.lake/build/lib"]
    else
      -- The shim is built against the host glibc. Resolve its symbols at load time.
      #["-Wl,--allow-shlib-undefined", "-Wl,-rpath,$ORIGIN",
        "-Wl,-rpath,$ORIGIN/../../packages/Blaster/.lake/build/lib"]

require Blaster from git "https://github.com/input-output-hk/Lean-blaster" @ "f3975dc322ced5c6aa4f974aec4e892f90baffc5"
require PlutusCore from git "https://github.com/input-output-hk/PlutusCoreBlaster" @ "89299b29aeebfe1e8c64b333cc297f005f33e9e2"
require CardanoLedgerApi from git "https://github.com/input-output-hk/CardanoLedgerApiBlaster" @ "c4711cfde34b49b163a627dafafee4526a3450fd"

input_file runtimeLock where
  path := "runtime-lock.json"
  text := true

lean_lib CardanoBlaster where
  needs := #[runtimeLock]

lean_lib CardanoBlasterTests where
  srcDir := "Tests"

lean_exe «native-tests» where
  root := `Tests.Main
  supportInterpreter := true

@[default_target]
lean_exe «cardano-blaster» where
  root := `CardanoBlaster.Main
  supportInterpreter := true
