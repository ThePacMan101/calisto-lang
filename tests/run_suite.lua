-- Runs every program in tests/suite through two compilers and checks that
-- the generated programs behave the same:
--
--   1. calisto.lua      -> gen1/<test>.lua
--   2. calisto-gen.lua  -> gen2/<test>.lua
--
-- calisto-gen.lua is rebuilt from calisto.lua on every run (calisto compiling
-- itself), so it always reflects the current state of the compiler.
-- For now the generated code is executed with lua, and the outputs are
-- compared with: diff <(lua gen1/<test>.lua) <(lua gen2/<test>.lua)
--
-- Since both compilers could generate the same wrong code, the output of
-- gen1/<test>.lua is also compared against running the original <test>.lua
-- directly with lua: diff <(lua <test>.lua) <(lua gen1/<test>.lua)
--
-- Usage (from anywhere): lua tests/run_suite.lua

local lua_bin = arg[-1] or "lua"
local tests_dir = arg[0]:match("^(.*)/[^/]*$") or "."
local suite_dir = tests_dir .. "/suite"
local calisto = tests_dir .. "/../calisto.lua"

local GREEN = "\27[32m"
local RED = "\27[31m"
local BOLD = "\27[1m"
local DIM = "\27[2m"
local RESET = "\27[0m"

local function quote(s)
   return "'" .. s:gsub("'", "'\\''") .. "'"
end

-- Runs a shell command with bash, returns its output and whether it succeeded
local function run(cmd)
   local p = io.popen("bash -c " .. quote(cmd .. " 2>&1"))
   local out = p:read("a")
   local ok = p:close()
   return out, ok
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

local tmp = run("mktemp -d"):gsub("%s+$", "")
run("mkdir -p " .. quote(tmp .. "/gen1") .. " " .. quote(tmp .. "/gen2"))

print(BOLD .. "\nCalisto test suite" .. RESET)
print(DIM .. "using " .. lua_bin .. ", work dir " .. tmp .. RESET .. "\n")

-- Step 0: bootstrap a fresh calisto-gen.lua
local calisto_gen = tmp .. "/calisto-gen.lua"
local out, ok = run(lua_bin .. " " .. quote(calisto) .. " " .. quote(calisto)
   .. " -pq=false > " .. quote(calisto_gen))
local compiles, err = check_compiles(calisto_gen)
if not ok or not compiles then
   print(RED .. "  ✘ could not build calisto-gen.lua from calisto.lua" .. RESET)
   print(indent((out or "") .. (err or ""), 20))
   run("rm -rf " .. quote(tmp))
   print(RED .. BOLD .. "\nTest suite aborted.\n" .. RESET)
   os.exit(1)
end
print(GREEN .. "  ✔ " .. RESET .. "built fresh calisto-gen.lua\n")

-- Collect the tests
local tests = {}
local ls = io.popen("ls -1 " .. quote(suite_dir))
for file in ls:lines() do
   if file:match("%.lua$") then
      tests[#tests + 1] = file
   end
end
ls:close()
table.sort(tests)

local passed = 0
local failures = {}

for _, file in ipairs(tests) do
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
      local diff, same = run("diff <(" .. lua_bin .. " " .. quote(gen1) .. " 2>&1)"
         .. " <(" .. lua_bin .. " " .. quote(gen2) .. " 2>&1)")
      if not same then
         reason = "outputs differ:\n" .. diff
      else
         diff, same = run("diff <(" .. lua_bin .. " " .. quote(src) .. " 2>&1)"
            .. " <(" .. lua_bin .. " " .. quote(gen1) .. " 2>&1)")
         if not same then
            reason = "output differs from running the original with lua"
               .. " (< lua, > calisto):\n" .. diff
         end
      end
   end

   if reason then
      failures[#failures + 1] = name
      print(RED .. "  ✘ " .. BOLD .. name .. RESET)
      print(indent(reason, 20))
   else
      passed = passed + 1
      print(GREEN .. "  ✔ " .. RESET .. name)
   end
end

run("rm -rf " .. quote(tmp))

print("\n" .. DIM .. string.rep("─", 40) .. RESET)
if #failures == 0 then
   print(GREEN .. BOLD .. "  All " .. passed .. " tests passed!" .. RESET .. "\n")
   os.exit(0)
else
   print(RED .. BOLD .. "  " .. #failures .. " of " .. #tests
      .. " tests failed: " .. RESET .. RED .. table.concat(failures, ", ")
      .. RESET .. "\n")
   os.exit(1)
end
