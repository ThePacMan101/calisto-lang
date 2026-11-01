-- String manipulation written by hand, character by character
local function pad_left(s, width, ch)
   return string.rep(ch, width - #s) .. s
end

local function center(s, width)
   local total = width - #s
   local left = total // 2
   return string.rep(" ", left) .. s .. string.rep(" ", total - left)
end

local function split(s, sep)
   local parts = {}
   local cur = ""
   for i = 1, #s do
      local c = s:sub(i, i)
      if c == sep then
         parts[#parts + 1] = cur
         cur = ""
      else
         cur = cur .. c
      end
   end
   parts[#parts + 1] = cur
   return parts
end

local function trim(s)
   local first = 1
   local last = #s
   while first <= last and s:sub(first, first) == " " do first = first + 1 end
   while last >= first and s:sub(last, last) == " " do last = last - 1 end
   return s:sub(first, last)
end

local function capitalize_words(s)
   local out = {}
   local prev_space = true
   for i = 1, #s do
      local c = s:sub(i, i)
      if prev_space then
         c = c:upper()
      end
      prev_space = c == " "
      out[#out + 1] = c
   end
   return table.concat(out)
end

local function run_length(s)
   local out = ""
   local i = 1
   while i <= #s do
      local c = s:sub(i, i)
      local j = i
      while s:sub(j + 1, j + 1) == c do j = j + 1 end
      out = out .. (j - i + 1) .. c
      i = j + 1
   end
   return out
end

print("[" .. pad_left("42", 6, "0") .. "]", "[" .. pad_left("abc", 2, "*") .. "]")
print("[" .. center("title", 11) .. "]", "[" .. center("ab", 7) .. "]")
local fields = split("name,age,,city", ",")
print(#fields, "[" .. table.concat(fields, "|") .. "]")
print("[" .. trim("   padded text  ") .. "]", "[" .. trim("     ") .. "]")
print(capitalize_words("the calisto compiler test suite"))
print(run_length("aaabccddddde"), run_length(""), run_length("xyz"))

-- Building a box around lines of text
local lines = {"calisto", "compiles", "lua"}
local width = 0
for i = 1, #lines do
   width = math.max(width, #lines[i])
end
print("+" .. string.rep("-", width + 2) .. "+")
for i = 1, #lines do
   print("| " .. lines[i] .. string.rep(" ", width - #lines[i]) .. " |")
end
print("+" .. string.rep("-", width + 2) .. "+")

-- Converting between characters and codes
local codes = {}
local word = "Lua5.5"
for i = 1, #word do
   codes[i] = word:byte(i)
end
print(table.concat(codes, " "), string.char(76, 117, 97))
print(tostring(12) .. tostring(3.5), tonumber("0x1F"), tonumber("  10  "), tonumber("z"))
