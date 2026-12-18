-- Table constructors, indexing, nesting and the table library
local empty = {}
local list = {10, 20, 30, 40}
local rec = {x = 1, y = 2, ["z"] = 3, [10] = "ten"}
local mixed = {"a", "b", key = "value", "c", [2 + 2] = "d"}
local nested = {inner = {deeper = {value = 42}}, list = {{1, 2}, {3, 4}}}

print(#empty, #list, list[1], list[4], list[5])
print(rec.x, rec["y"], rec.z, rec[10], rec.w)
print(mixed[1], mixed[2], mixed[3], mixed[4], mixed.key)
print(nested.inner.deeper.value, nested["inner"]["deeper"]["value"])
print(nested.list[2][1], nested.list[1][2])

-- Mutation and growth
list[#list + 1] = 50
list[2] = list[2] * 2
rec.x = rec.x + 100
rec.new = "field"
print(table.concat(list, ","), rec.x, rec.new)

-- table.insert / table.remove
local t = {}
for i = 1, 5 do
   table.insert(t, i * i)
end
table.insert(t, 1, 0)
table.insert(t, 3, -1)
print(table.concat(t, " "))
print(table.remove(t), table.remove(t, 1), table.concat(t, " "))

-- Tables as keys and references
local k1 = {}
local k2 = {}
local map = {}
map[k1] = "first"
map[k2] = "second"
print(map[k1], map[k2], k1 == k2)
local alias = list
alias[1] = "changed"
print(list[1])

-- Matrix-like table built with loops
local grid = {}
for i = 1, 3 do
   grid[i] = {}
   for j = 1, 4 do
      grid[i][j] = i * 10 + j
   end
end
for i = 1, #grid do
   print(table.concat(grid[i], " "))
end

-- Counting with tables as dictionaries
local text = "abracadabra"
local counts = {}
for i = 1, #text do
   local c = text:sub(i, i)
   counts[c] = (counts[c] or 0) + 1
end
local letters = {"a", "b", "c", "d", "r"}
for i = 1, #letters do
   io.write(letters[i], "=", counts[letters[i]], " ")
end
print()

print(table.concat({1, 2, 3}, " "), #{"a", "b", "c"}, ({"a", "b", "c"})[2])
print(rawlen({1, 2}), rawequal(t, t), rawequal(k1, k2), rawget(rec, "x"), rawget(rec, "missing"))
