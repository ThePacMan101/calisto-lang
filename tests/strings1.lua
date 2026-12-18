-- String literals, escapes, long strings and concatenation
local s1 = "double quoted"
local s2 = 'single quoted'
local s3 = "it's \"quoted\" inside"
local s4 = 'tab\there, newline\nthere'
local s5 = "back\\slash"
print(s1)
print(s2)
print(s3)
print(s4)
print(s5)

local long = [[
This is a long string.
It spans "multiple" lines
and keeps 'quotes' and \backslashes\ as they are.]]
print(long)

local long2 = [==[
with ]] inside it]==]
print(long2)

print("con" .. "cat" .. "en" .. "ation")
print(1 .. 2, 3 .. "", "x" .. 4.5)
print(#s1, #long, #"")

local greeting = "Hello"
local name = "Calisto"
local msg = greeting .. ", " .. name .. "!"
print(msg)

local parts = ""
for i = 1, 5 do
   parts = parts .. i .. ";"
end
print(parts)
print("empty:" .. "" .. ":end")
