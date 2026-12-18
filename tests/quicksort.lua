-- Quicksort (Lomuto partition) and merge sort
local function partition(t, lo, hi)
   local pivot = t[hi]
   local i = lo - 1
   for j = lo, hi - 1 do
      if t[j] <= pivot then
         i = i + 1
         local tmp = t[i]
         t[i] = t[j]
         t[j] = tmp
      end
   end
   local tmp = t[i + 1]
   t[i + 1] = t[hi]
   t[hi] = tmp
   return i + 1
end

local function quicksort(t, lo, hi)
   if lo < hi then
      local p = partition(t, lo, hi)
      quicksort(t, lo, p - 1)
      quicksort(t, p + 1, hi)
   end
end

local function merge_sort(t)
   if #t <= 1 then
      return t
   end
   local mid = #t // 2
   local left = {}
   local right = {}
   for i = 1, mid do
      left[#left + 1] = t[i]
   end
   for i = mid + 1, #t do
      right[#right + 1] = t[i]
   end
   left = merge_sort(left)
   right = merge_sort(right)
   local result = {}
   local i = 1
   local j = 1
   while i <= #left and j <= #right do
      if left[i] <= right[j] then
         result[#result + 1] = left[i]
         i = i + 1
      else
         result[#result + 1] = right[j]
         j = j + 1
      end
   end
   while i <= #left do
      result[#result + 1] = left[i]
      i = i + 1
   end
   while j <= #right do
      result[#result + 1] = right[j]
      j = j + 1
   end
   return result
end

local data = {38, 27, 43, 3, 9, 82, 10, 3, -5, 0, 100, 55}
local copy = {}
for i = 1, #data do
   copy[i] = data[i]
end

quicksort(data, 1, #data)
print(table.concat(data, " "))
print(table.concat(merge_sort(copy), " "))
print(table.concat(copy, " "))

-- Compare against the standard library sort
local check = {}
for i = 1, 200 do
   check[i] = (i * 7919) % 211
end
local check2 = merge_sort(check)
quicksort(check, 1, #check)
table.sort(copy, function(a, b) return a > b end)
local same = true
for i = 1, #check do
   if check[i] ~= check2[i] then
      same = false
   end
end
print("quicksort == mergesort:", same)
print(check[1], check[100], check[200])
print(table.concat(copy, " "))
