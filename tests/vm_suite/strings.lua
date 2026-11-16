-- Concatenation and length
local s = "hello" .. " " .. "world"
if s ~= "hello world" then local _ = nil + 1 end

local n = "n=" .. 42
if n ~= "n=42" then local _ = nil + 1 end

local f = 3.5 .. "!"
if f ~= "3.5!" then local _ = nil + 1 end

if #"hello" ~= 5 then local _ = nil + 1 end
if #"" ~= 0 then local _ = nil + 1 end
if #("ab" .. "cd") ~= 4 then local _ = nil + 1 end

local escapes = "a\tb\nc\\d\"e"
if #escapes ~= 9 then local _ = nil + 1 end

do
    local s = "sum: " .. 2 + 3
    print(s)
    print("a" .. "b" .. "c")

    print(not nil, not false, not 0, not "")

    print(10 == 10, 10 ~= 20, 5 < 10, 10 <= 10, 20 > 10, 10 >= 15)
    print("abc" == "abc", "abc" ~= "def")
end
