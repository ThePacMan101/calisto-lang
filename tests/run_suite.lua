-- Calisto test suite. It has three parts:
--
-- 1. Lua backend (tests/suite)
--    Every program is compiled to lua by two compilers and the outputs of the
--    generated programs are compared:
--
--      calisto.lua      -> gen1/<test>.lua
--      calisto-gen.lua  -> gen2/<test>.lua
--
--    calisto-gen.lua is rebuilt from calisto.lua on every run (calisto
--    compiling itself), so it always reflects the current state of the
--    compiler. The outputs are compared with:
--      diff <(lua gen1/<test>.lua) <(lua gen2/<test>.lua)
--    Since both compilers could generate the same wrong code, gen1/<test>.lua
--    is also compared against running the original <test>.lua with lua:
--      diff <(lua <test>.lua) <(lua gen1/<test>.lua)
--
-- 2. Bytecode generator (tests/suite and tests/vm_suite)
--    Every program is compiled to bytecode with -gq=false. This only checks
--    that the generator doesn't crash and prints an .Instructions section.
--
-- 3. VM (tests/vm_suite)
--    The VM is built from core.c and vm.c, then every program in
--    tests/vm_suite is compiled to bytecode and run on it. A test passes when
--    both `lua <test>.lua` and the VM exit with status 0 and print exactly the
--    same thing on stdout:
--      diff <(lua <test>.lua) <(./vm <test>.byte)
--    Some programs also check themselves and crash if a check fails, which
--    makes the VM exit with an error.
--
-- Usage (from anywhere): lua tests/run_suite.lua [lua] [gen] [vm]
--   With no arguments every part runs. Otherwise only the named parts run,
--   e.g. `lua tests/run_suite.lua vm` only tests the VM.

local lua_bin = arg[-1] or "lua"
local tests_dir = arg[0]:match("^(.*)/[^/]*$") or "."
local root_dir = tests_dir .. "/.."
local suite_dir = tests_dir .. "/suite"
local vm_suite_dir = tests_dir .. "/vm_suite"
local calisto = root_dir .. "/calisto.lua"

-- Seconds a program may run on the VM before it counts as an infinite loop
local VM_TIMEOUT = 5

-- Instructions the VM doesn't implement yet. A VM test whose bytecode uses
-- one of them fails right away with a clear message, instead of failing in
-- some confusing way later. Remove entries as you implement them.
local vm_unsupported = {
   INVALID = true -- functions and return statements
}

local GREEN = "\27[32m"
local RED = "\27[31m"
local BOLD = "\27[1m"
local DIM = "\27[2m"
local RESET = "\27[0m"

local function quote(s)
   return "'" .. s:gsub("'", "'\\''") .. "'"
end

-- Runs a shell command with bash, returns its output, whether it succeeded
-- and its exit code
local function run(cmd)
   local p = io.popen("bash -c " .. quote(cmd .. " 2>&1"))
   local out = p:read("a")
   local ok, _, code = p:close()
   return out, ok, code
end

local function indent(text, max_lines)
   local lines = {}
   for line in text:gmatch("[^\n]*") do
      if #lines == max_lines then
         lines[#lines + 1] = "      " .. DIM .. "..." .. RESET
         break
      end
      if line ~= "" then
         lines[#lines + 1] = "      " .. DIM .. "│ " .. RESET .. line
      end
   end
   return table.concat(lines, "\n")
end

-- A file "compiles" if lua can load it. When calisto reports a lexer or
-- parser error it prints the message instead of code, so this catches it.
local function check_compiles(path)
   local f, err = loadfile(path)
   return f ~= nil, err
end

local function list_tests(dir)
   local tests = {}
   local ls = io.popen("ls -1 " .. quote(dir))
   for file in ls:lines() do
      if file:match("%.lua$") then
         tests[#tests + 1] = file
      end
   end
   ls:close()
   table.sort(tests)
   return tests
end

local function read_file(path)
   local f = io.open(path, "r")
   if not f then return "" end
   local content = f:read("a")
   f:close()
   return content
end

-- Which parts to run
local parts = {}
if #arg == 0 then
   parts = {lua = true, gen = true, vm = true}
else
   for i = 1, #arg do
      if arg[i] ~= "lua" and arg[i] ~= "gen" and arg[i] ~= "vm" then
         print("Unknown part: " .. arg[i] .. " (expected lua, gen or vm)")
         os.exit(1)
      end
      parts[arg[i]] = true
   end
end

local tmp = run("mktemp -d"):gsub("%s+$", "")
run("mkdir -p " .. quote(tmp .. "/gen1") .. " " .. quote(tmp .. "/gen2")
   .. " " .. quote(tmp .. "/byte"))

print(BOLD .. "\nCalisto test suite" .. RESET)
print(DIM .. "using " .. lua_bin .. ", work dir " .. tmp .. RESET)

local total = 0
local failures = {}

local function pass(name)
   total = total + 1
   print(GREEN .. "  ✔ " .. RESET .. name)
end

local function fail(part, name, reason)
   total = total + 1
   failures[#failures + 1] = part .. "/" .. name
   print(RED .. "  ✘ " .. BOLD .. name .. RESET)
   print(indent(reason, 20))
end

local function header(title)
   print(BOLD .. "\n" .. title .. RESET)
end

local function abort(msg, out)
   print(RED .. "  ✘ " .. msg .. RESET)
   print(indent(out, 20))
   run("rm -rf " .. quote(tmp))
   print(RED .. BOLD .. "\nTest suite aborted.\n" .. RESET)
   os.exit(1)
end

-- Compiles src to bytecode at dst. Returns nil on success, or the reason it
-- failed.
local function gen_bytecode(src, dst)
   local out, ok = run(lua_bin .. " " .. quote(calisto) .. " " .. quote(src)
      .. " -gq=false > " .. quote(dst))
   local byte = read_file(dst)
   if not ok then
      return "the generator exited with an error:\n" .. out .. byte
   elseif not byte:find("%.Instructions") then
      return "the generator didn't print an .Instructions section:\n"
         .. out .. byte
   end
   return nil
end

-- Part 1: Lua backend ---------------------------------------------------------

if parts.lua then
   header("Lua backend (tests/suite)")

   local calisto_gen = tmp .. "/calisto-gen.lua"
   local out, ok = run(lua_bin .. " " .. quote(calisto) .. " " .. quote(calisto)
      .. " -pq=false > " .. quote(calisto_gen))
   local compiles, err = check_compiles(calisto_gen)
   if not ok or not compiles then
      abort("could not build calisto-gen.lua from calisto.lua",
         (out or "") .. (err or ""))
   end
   print(GREEN .. "  ✔ " .. RESET .. "built fresh calisto-gen.lua")

   for _, file in ipairs(list_tests(suite_dir)) do
      local src = suite_dir .. "/" .. file
      local gen1 = tmp .. "/gen1/" .. file
      local gen2 = tmp .. "/gen2/" .. file
      local name = file:gsub("%.lua$", "")

      run(lua_bin .. " " .. quote(calisto) .. " " .. quote(src)
         .. " -pq=false > " .. quote(gen1))
      run(lua_bin .. " " .. quote(calisto_gen) .. " " .. quote(src)
         .. " -pq=false > " .. quote(gen2))

      local reason
      local ok1, err1 = check_compiles(gen1)
      local ok2, err2 = check_compiles(gen2)
      if not ok1 then
         reason = "calisto.lua did not generate valid code:\n" .. err1
      elseif not ok2 then
         reason = "calisto-gen.lua did not generate valid code:\n" .. err2
      else
         local diff, same = run("diff <(" .. lua_bin .. " " .. quote(gen1)
            .. " 2>&1) <(" .. lua_bin .. " " .. quote(gen2) .. " 2>&1)")
         if not same then
            reason = "outputs differ:\n" .. diff
         else
            diff, same = run("diff <(" .. lua_bin .. " " .. quote(src)
               .. " 2>&1) <(" .. lua_bin .. " " .. quote(gen1) .. " 2>&1)")
            if not same then
               reason = "output differs from running the original with lua"
                  .. " (< lua, > calisto):\n" .. diff
            end
         end
      end

      if reason then fail("lua", name, reason) else pass(name) end
   end
end

-- Part 2: Bytecode generator --------------------------------------------------

if parts.gen then
   header("Bytecode generator (tests/suite, tests/vm_suite)")

   for _, dir in ipairs({suite_dir, vm_suite_dir}) do
      local dir_name = dir:match("([^/]*)$")
      for _, file in ipairs(list_tests(dir)) do
         local name = dir_name .. "/" .. file:gsub("%.lua$", "")
         local reason = gen_bytecode(dir .. "/" .. file,
            tmp .. "/byte/gen-check.byte")
         if reason then fail("gen", name, reason) else pass(name) end
      end
   end
end

-- Part 3: VM ------------------------------------------------------------------

if parts.vm then
   header("VM (tests/vm_suite)")

   local vm = tmp .. "/vm"
   local out, ok = run("gcc " .. quote(root_dir .. "/core.c") .. " "
      .. quote(root_dir .. "/vm.c") .. " -o " .. quote(vm) .. " -lm")
   if not ok then
      abort("could not build the VM from core.c and vm.c", out)
   end
   print(GREEN .. "  ✔ " .. RESET .. "built the VM")

   local signals = {
      [124] = "timed out after " .. VM_TIMEOUT .. "s (infinite loop?)",
      [134] = "aborted (SIGABRT)",
      [136] = "crashed with a floating point exception (SIGFPE)",
      [139] = "crashed with a segmentation fault (SIGSEGV)",
   }

   for _, file in ipairs(list_tests(vm_suite_dir)) do
      local src = vm_suite_dir .. "/" .. file
      local name = file:gsub("%.lua$", "")
      local byte = tmp .. "/byte/" .. name .. ".byte"
      local repro = "to reproduce: " .. lua_bin .. " calisto.lua "
         .. "tests/vm_suite/" .. file .. " -gq=false | ./vm"

      -- stdout of each run goes to these files and is compared at the end.
      -- stderr isn't compared, it's only shown when a test fails.
      local expected = tmp .. "/byte/" .. name .. ".expected"
      local actual = tmp .. "/byte/" .. name .. ".actual"

      local reason
      -- The subshell keeps run()'s 2>&1 from sending stderr into the file
      local lua_err, lua_ok = run("( " .. lua_bin .. " " .. quote(src)
         .. " > " .. quote(expected) .. " )")
      if not lua_ok then
         reason = "the test itself is wrong, it fails when run with lua:\n"
            .. read_file(expected) .. lua_err
      end

      if not reason then
         reason = gen_bytecode(src, byte)
      end

      if not reason then
         local used = {}
         for op in read_file(byte):gmatch("\n%x+:\t(%u+)") do
            if vm_unsupported[op] and not used[op] then
               used[op] = true
               used[#used + 1] = op
            end
         end
         if #used > 0 then
            reason = "the bytecode uses instructions the VM doesn't implement"
               .. " yet: " .. table.concat(used, ", ")
         end
      end

      if not reason then
         local vm_err, vm_ok, code = run("( timeout " .. VM_TIMEOUT .. " "
            .. quote(vm) .. " " .. quote(byte) .. " > " .. quote(actual)
            .. " )")
         if not vm_ok then
            reason = (signals[code] or ("the VM exited with status " .. code))
               .. "\n" .. read_file(actual) .. vm_err .. repro
         elseif read_file(expected) ~= read_file(actual) then
            local diff = run("diff " .. quote(expected) .. " " .. quote(actual))
            reason = "output differs from running it with lua"
               .. " (< lua, > vm):\n" .. diff .. vm_err .. repro
         end
      end

      if reason then fail("vm", name, reason) else pass(name) end
   end
end

run("rm -rf " .. quote(tmp))

print("\n" .. DIM .. string.rep("─", 40) .. RESET)
if #failures == 0 then
   print(GREEN .. BOLD .. "  All " .. total .. " tests passed!" .. RESET .. "\n")
   os.exit(0)
else
   print(RED .. BOLD .. "  " .. #failures .. " of " .. total
      .. " tests failed: " .. RESET .. RED .. table.concat(failures, ", ")
      .. RESET .. "\n")
   os.exit(1)
end
