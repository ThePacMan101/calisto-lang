

--=============================


local s = "The quick brown fox jumps over the lazy dog";
(print)(((string)["upper"])(s));
(print)(((s)["lower"])(s));
(print)(((s)["len"])(s), (# s));
(print)(((s)["sub"])(s, 5, 9), ((s)["sub"])(s, (- 3)), ((s)["sub"])(s, (- 8), (- 5)));
(print)(((string)["rep"])("ab", 4), (("-")["rep"])("-", 10), (("x")["rep"])("x", 3, ","));
(print)(((s)["find"])(s, "fox"), ((s)["find"])(s, "cat"));
(print)(((s)["match"])(s, "(%a+) dog"));
(print)(((string)["byte"])("A"), ((string)["char"])(72, 105));
(print)((("hello")["reverse"])("hello"));
(print)(((string)["format"])("%d|%5d|%-5d|%05d", 42, 42, 42, 42));
(print)(((string)["format"])("%.2f|%8.3f|%e", 3.14159, 2.71828, 12345.678));
(print)(((string)["format"])("%s and %q", "plain", "quoted"));
(print)(((string)["format"])("%x %X %o", 255, 255, 8));
local count_words = nil;
count_words = (function(str)
   local count = 0;
   local in_word = false;
   for i = 1 , (# str) , 1 do
      local c = ((str)["sub"])(str, i, i);
      if (c == " ") then
         in_word = false;
      elseif (not in_word) then
         in_word = true;
         count = (count + 1);
      end
   end
   return count;
end)
;
(print)((count_words)(s), (count_words)("  spaced   out  "));
local caesar = nil;
caesar = (function(str, shift)
   local out = {};
   for i = 1 , (# str) , 1 do
      local b = ((str)["byte"])(str, i);
      if ((b >= 97) and (b <= 122)) then
         b = ((((b - 97) + shift) % 26) + 97);
      elseif ((b >= 65) and (b <= 90)) then
         b = ((((b - 65) + shift) % 26) + 65);
      end
      (out)[((# out) + 1)] = ((string)["char"])(b);
   end
   return ((table)["concat"])(out);
end)
;
local enc = (caesar)("Hello, World", 3);
(print)(enc, (caesar)(enc, (- 3)));
local is_palindrome = nil;
is_palindrome = (function(str)
   local clean = ((((str)["lower"])(str))["gsub"])(((str)["lower"])(str), "[^%a]", "");
   return (clean == ((clean)["reverse"])(clean));
end)
;
(print)((is_palindrome)("A man, a plan, a canal: Panama"), (is_palindrome)("calisto"));


--=============================


