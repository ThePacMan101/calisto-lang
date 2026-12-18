-- A binary min-heap used as a priority queue, and heapsort
local Heap = {}
Heap.__index = Heap

function Heap.new(less)
   return setmetatable({items = {}, less = less}, Heap)
end

function Heap.size(self)
   return #self.items
end

function Heap.swap(self, i, j)
   local tmp = self.items[i]
   self.items[i] = self.items[j]
   self.items[j] = tmp
end

function Heap.push(self, v)
   local items = self.items
   items[#items + 1] = v
   local i = #items
   while i > 1 do
      local p = i // 2
      if self.less(items[i], items[p]) then
         self:swap(i, p)
         i = p
      else
         break
      end
   end
end

function Heap.pop(self)
   local items = self.items
   local n = #items
   if n == 0 then return nil end
   local top = items[1]
   items[1] = items[n]
   items[n] = nil
   n = n - 1
   local i = 1
   while true do
      local smallest = i
      local l = 2 * i
      local r = l + 1
      if l <= n and self.less(items[l], items[smallest]) then smallest = l end
      if r <= n and self.less(items[r], items[smallest]) then smallest = r end
      if smallest == i then break end
      self:swap(i, smallest)
      i = smallest
   end
   return top
end

local lt = function(a, b) return a < b end
local gt = function(a, b) return a > b end

local function heap_sort(t, less)
   local h = Heap.new(less)
   for i = 1, #t do h:push(t[i]) end
   local out = {}
   while h:size() > 0 do out[#out + 1] = h:pop() end
   return out
end

local data = {42, 7, 19, 3, 88, 3, 56, -1, 0, 23, 71, 15}
print(table.concat(heap_sort(data, lt), " "))
print(table.concat(heap_sort(data, gt), " "))

-- Task scheduling by priority, ties broken by insertion order
local tasks = Heap.new(function(a, b)
   if a.priority ~= b.priority then return a.priority < b.priority end
   return a.id < b.id
end)
local names = {"write tests", "fix lexer", "lunch", "fix parser", "deploy", "review"}
local prios = {2, 1, 5, 1, 4, 2}
for i = 1, #names do
   tasks:push({id = i, name = names[i], priority = prios[i]})
end
while tasks:size() > 0 do
   local t = tasks:pop()
   print(t.priority, t.name)
end

-- k smallest elements of a pseudo-random sequence
local h = Heap.new(lt)
local x = 7
for i = 1, 100 do
   x = (x * 37 + 11) % 1009
   h:push(x)
end
local smallest = {}
for i = 1, 8 do smallest[i] = h:pop() end
print(table.concat(smallest, " "), h:size())
