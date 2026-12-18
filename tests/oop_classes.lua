-- Classes and inheritance with metatables
local Animal = {}
Animal.__index = Animal

function Animal.new(name, sound)
   local self = setmetatable({}, Animal)
   self.name = name
   self.sound = sound
   return self
end

function Animal.speak(self)
   return self.name .. " says " .. self.sound
end

function Animal.get_name(self)
   return self.name
end

local Dog = setmetatable({}, {__index = Animal})
Dog.__index = Dog

function Dog.new(name, trick)
   local self = Animal.new(name, "woof")
   self.trick = trick
   return setmetatable(self, Dog)
end

function Dog.perform(self)
   return self:get_name() .. " performs " .. self.trick
end

function Dog.speak(self)
   return Animal.speak(self) .. "!!"
end

local cat = Animal.new("Tom", "meow")
local dog = Dog.new("Rex", "roll over")
print(cat:speak())
print(dog:speak())
print(dog:perform())
print(getmetatable(dog) == Dog, getmetatable(cat) == Animal)

-- A stack class
local Stack = {}
Stack.__index = Stack

function Stack.new()
   return setmetatable({items = {}, size = 0}, Stack)
end

function Stack.push(self, v)
   self.size = self.size + 1
   self.items[self.size] = v
end

function Stack.pop(self)
   if self.size == 0 then
      return nil
   end
   local v = self.items[self.size]
   self.items[self.size] = nil
   self.size = self.size - 1
   return v
end

function Stack.peek(self)
   return self.items[self.size]
end

local s = Stack.new()
for i = 1, 5 do
   s:push(i * 11)
end
print(s:pop(), s:pop(), s:peek(), s.size)

-- Balanced brackets using the stack
local function balanced(str)
   local st = Stack.new()
   local pairs_of = {[")"] = "(", ["]"] = "[", ["}"] = "{"}
   for i = 1, #str do
      local c = str:sub(i, i)
      if c == "(" or c == "[" or c == "{" then
         st:push(c)
      elseif pairs_of[c] then
         if st:pop() ~= pairs_of[c] then
            return false
         end
      end
   end
   return st.size == 0
end
print(balanced("{[()()]}"), balanced("([)]"), balanced("(("), balanced(""))
