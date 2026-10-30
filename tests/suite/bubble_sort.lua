-- Bubble sort and insertion sort with early exit
local function bubble_sort(t)
   local n = #t
   local swaps = 0
   for i = 1, n - 1 do
      local swapped = false
      for j = 1, n - i do
         if t[j] > t[j + 1] then
            local tmp = t[j]
            t[j] = t[j + 1]
            t[j + 1] = tmp
            swapped = true
            swaps = swaps + 1
         end
      end
      if not swapped then
         break
      end
   end
   return swaps
end

local function insertion_sort(t, less)
   for i = 2, #t do
      local key = t[i]
      local j = i - 1
      while j >= 1 and less(key, t[j]) do
         t[j + 1] = t[j]
         j = j - 1
      end
      t[j + 1] = key
   end
end

local function show(t)
   print(table.concat(t, " "))
end

local a = {5, 1, 4, 2, 8, 0, -3, 7, 7, 2}
print("swaps:", bubble_sort(a))
show(a)

local sorted = {1, 2, 3, 4, 5}
print("swaps on sorted:", bubble_sort(sorted))

-- Pseudo-random data from a linear congruential generator
local seed = 12345
local function rand(n)
   seed = (seed * 1103515245 + 12345) % 2147483648
   return seed % n
end
local big = {}
for i = 1, 30 do
   big[i] = rand(100)
end
bubble_sort(big)
show(big)

local words = {"pear", "apple", "fig", "banana", "kiwi", "cherry"}
insertion_sort(words, function(x, y) return x < y end)
show(words)
insertion_sort(words, function(x, y) return #x < #y end)
show(words)
