local test_dir = "tests"
local lua_bin = arg[-1] or "lua"
local flags = table.concat(arg, " ")

local ls = io.popen('ls "'..test_dir..'"')
for file in ls:lines() do
    local path = test_dir.."/"..file
    print("============================================================")
    print("Testing for \""..path.."\"\n")
    os.execute(lua_bin..' calisto.lua "'..path..'" '..flags)
    print("\n\n")
end
ls:close()
