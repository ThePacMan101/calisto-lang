-- Backtracking: N-Queens and subset sums
local function solve_queens(n)
   local cols = {}
   local used_col = {}
   local used_d1 = {}
   local used_d2 = {}
   local count = 0
   local first = nil

   local function place(row)
      if row > n then
         count = count + 1
         if first == nil then
            first = {}
            for i = 1, n do first[i] = cols[i] end
         end
         return
      end
      for c = 1, n do
         if not used_col[c] and not used_d1[row + c] and not used_d2[row - c + n] then
            cols[row] = c
            used_col[c] = true
            used_d1[row + c] = true
            used_d2[row - c + n] = true
            place(row + 1)
            used_col[c] = false
            used_d1[row + c] = false
            used_d2[row - c + n] = false
         end
      end
   end

   place(1)
   return {count = count, first = first}
end

for n = 1, 8 do
   local r = solve_queens(n)
   print(n .. " queens: " .. r.count .. " solutions")
end

-- Draw the first solution for 8 queens
local board = solve_queens(8).first
for row = 1, 8 do
   local line = {}
   for c = 1, 8 do
      if board[row] == c then
         line[c] = "Q"
      else
         line[c] = "."
      end
   end
   print(table.concat(line, " "))
end

-- All subsets of a set that add up to a target
local function subset_sums(nums, target)
   local results = {}
   local chosen = {}
   local function go(i, remaining)
      if remaining == 0 then
         results[#results + 1] = "{" .. table.concat(chosen, ",") .. "}"
         return
      end
      if i > #nums or remaining < 0 then
         return
      end
      chosen[#chosen + 1] = nums[i]
      go(i + 1, remaining - nums[i])
      chosen[#chosen] = nil
      go(i + 1, remaining)
   end
   go(1, target)
   return results
end
print(table.concat(subset_sums({3, 34, 4, 12, 5, 2}, 9), " "))
print(table.concat(subset_sums({1, 2, 3, 4, 5, 6}, 10), " "))
print(#subset_sums({1, 1, 1, 1}, 2))
