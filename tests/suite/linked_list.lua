-- A singly linked list built from tables
local List = {}
List.__index = List

function List.new()
   return setmetatable({head = nil, length = 0}, List)
end

function List.push_front(self, value)
   self.head = {value = value, next = self.head}
   self.length = self.length + 1
end

function List.push_back(self, value)
   local node = {value = value, next = nil}
   if self.head == nil then
      self.head = node
   else
      local cur = self.head
      while cur.next do
         cur = cur.next
      end
      cur.next = node
   end
   self.length = self.length + 1
end

function List.remove(self, value)
   local prev = nil
   local cur = self.head
   while cur do
      if cur.value == value then
         if prev then
            prev.next = cur.next
         else
            self.head = cur.next
         end
         self.length = self.length - 1
         return true
      end
      prev = cur
      cur = cur.next
   end
   return false
end

function List.reverse(self)
   local prev = nil
   local cur = self.head
   while cur do
      local nxt = cur.next
      cur.next = prev
      prev = cur
      cur = nxt
   end
   self.head = prev
end

function List.to_string(self)
   local parts = {}
   local cur = self.head
   while cur do
      parts[#parts + 1] = tostring(cur.value)
      cur = cur.next
   end
   return "[" .. table.concat(parts, " -> ") .. "]"
end

local l = List.new()
print(l:to_string(), l.length)
for i = 1, 5 do
   l:push_back(i)
end
l:push_front(0)
l:push_front(-1)
print(l:to_string(), l.length)
print(l:remove(3), l:remove(42), l:remove(-1))
print(l:to_string(), l.length)
l:reverse()
print(l:to_string())

-- Recursive length and sum over the nodes
local function sum_nodes(node)
   if node == nil then
      return 0
   end
   return node.value + sum_nodes(node.next)
end
print("sum:", sum_nodes(l.head))

local words = List.new()
local text = {"linked", "lists", "are", "fun"}
for i = 1, #text do
   words:push_front(text[i])
end
print(words:to_string())
