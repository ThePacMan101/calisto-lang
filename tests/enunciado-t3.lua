local x = 10
local t = { a = 20 }
do
    local print = 40
    x = print
end
local w = 5
t.a = t.a + 5
print(x + t.a)
