

--=============================


compiler_config = {["lexer_error_msgs"]=true, ["parser_error_msgs"]=true, ["lexer_quiet"]=true, ["parser_quiet"]=true, ["eval_expression"]=false, };
Lexer = {};
Lexer["init"] = function(file_name)
   if initialized then
      Lexer["pos"] = 1;
      Lexer["line"] = 1;
      Lexer["col"] = 1;
      Lexer["start_pos"] = 1;
      Lexer["start_line"] = 1;
      Lexer["start_col"] = 1;
      return true;
   end
   initialized = true;
   if (file_name == "stdin") then
      Lexer["code_string"] = io["read"]("*all");
   else
      local f = io["open"](file_name, "r");
      if (not f) then
         print(("Couldn\'t open \"" .. (file_name .. "\"")));
         os["exit"](1);
         return false;
      end
      Lexer["code_string"] = f["read"](f, "*all");
      f["close"](f);
   end
   Lexer["pos"] = 1;
   Lexer["line"] = 1;
   Lexer["col"] = 1;
   Lexer["start_pos"] = 1;
   Lexer["start_line"] = 1;
   Lexer["start_col"] = 1;
   is_alpha = {};
   is_alpha["a"] = true;
   is_alpha["b"] = true;
   is_alpha["c"] = true;
   is_alpha["d"] = true;
   is_alpha["e"] = true;
   is_alpha["f"] = true;
   is_alpha["g"] = true;
   is_alpha["h"] = true;
   is_alpha["i"] = true;
   is_alpha["j"] = true;
   is_alpha["k"] = true;
   is_alpha["l"] = true;
   is_alpha["m"] = true;
   is_alpha["n"] = true;
   is_alpha["o"] = true;
   is_alpha["p"] = true;
   is_alpha["q"] = true;
   is_alpha["r"] = true;
   is_alpha["s"] = true;
   is_alpha["t"] = true;
   is_alpha["u"] = true;
   is_alpha["v"] = true;
   is_alpha["w"] = true;
   is_alpha["x"] = true;
   is_alpha["y"] = true;
   is_alpha["z"] = true;
   is_alpha["A"] = true;
   is_alpha["B"] = true;
   is_alpha["C"] = true;
   is_alpha["D"] = true;
   is_alpha["E"] = true;
   is_alpha["F"] = true;
   is_alpha["G"] = true;
   is_alpha["H"] = true;
   is_alpha["I"] = true;
   is_alpha["J"] = true;
   is_alpha["K"] = true;
   is_alpha["L"] = true;
   is_alpha["M"] = true;
   is_alpha["N"] = true;
   is_alpha["O"] = true;
   is_alpha["P"] = true;
   is_alpha["Q"] = true;
   is_alpha["R"] = true;
   is_alpha["S"] = true;
   is_alpha["T"] = true;
   is_alpha["U"] = true;
   is_alpha["V"] = true;
   is_alpha["W"] = true;
   is_alpha["X"] = true;
   is_alpha["Y"] = true;
   is_alpha["Z"] = true;
   is_digit = {};
   is_digit["0"] = true;
   is_digit["1"] = true;
   is_digit["2"] = true;
   is_digit["3"] = true;
   is_digit["4"] = true;
   is_digit["5"] = true;
   is_digit["6"] = true;
   is_digit["7"] = true;
   is_digit["8"] = true;
   is_digit["9"] = true;
   is_hex_alpha = {};
   is_hex_alpha["a"] = true;
   is_hex_alpha["A"] = true;
   is_hex_alpha["b"] = true;
   is_hex_alpha["B"] = true;
   is_hex_alpha["c"] = true;
   is_hex_alpha["C"] = true;
   is_hex_alpha["d"] = true;
   is_hex_alpha["D"] = true;
   is_hex_alpha["e"] = true;
   is_hex_alpha["E"] = true;
   is_hex_alpha["f"] = true;
   is_hex_alpha["F"] = true;
   is_keyword = {};
   is_keyword["and"] = true;
   is_keyword["break"] = true;
   is_keyword["do"] = true;
   is_keyword["else"] = true;
   is_keyword["elseif"] = true;
   is_keyword["end"] = true;
   is_keyword["false"] = true;
   is_keyword["for"] = true;
   is_keyword["function"] = true;
   is_keyword["global"] = true;
   is_keyword["goto"] = true;
   is_keyword["if"] = true;
   is_keyword["in"] = true;
   is_keyword["local"] = true;
   is_keyword["nil"] = true;
   is_keyword["not"] = true;
   is_keyword["or"] = true;
   is_keyword["repeat"] = true;
   is_keyword["return"] = true;
   is_keyword["then"] = true;
   is_keyword["true"] = true;
   is_keyword["until"] = true;
   is_keyword["while"] = true;
   return true;
end
;
Lexer["peek"] = function(n)
   n = (n or 0);
   if ((Lexer["pos"] + n) > (# Lexer["code_string"])) then
      return nil;
   end
   return string["sub"](Lexer["code_string"], (Lexer["pos"] + n), (Lexer["pos"] + n));
end
;
Lexer["print_token"] = function(tok)
   if compiler_config["lexer_quiet"] then
      return nil;
   end
   if (not tok) then
      print(Lexer["start_line"], Lexer["start_col"]);
      return nil;
   end
   print(Lexer["start_line"], Lexer["start_col"], tok["tag"]);
   if tok["val"] then
      print(tok["val"]);
   end
end
;
Lexer["next"] = function()
   if (Lexer["peek"]() == "\n") then
      Lexer["line"] = (Lexer["line"] + 1);
      Lexer["col"] = 1;
   else
      Lexer["col"] = (Lexer["col"] + 1);
   end
   Lexer["pos"] = (Lexer["pos"] + 1);
end
;
Lexer["get_text_at_line"] = function(line)
   local skip_line = string["gmatch"](Lexer["code_string"], "[^\n]*");
   local text = nil;
   for _ = 1 , line , 1 do
      text = skip_line();
   end
   return text;
end
;
Lexer["synchronize"] = function(char_list)
   char_list = (char_list or {[1]="\n", [2]=nil, });
   local should_stop = function(char)
      if (char == nil) then
         return true;
      end
      for i = 1 , (# char_list) , 1 do
         if (char == char_list[i]) then
            return true;
         end
      end
      return false;
   end
;
   while (not should_stop(Lexer["peek"]())) do
      Lexer["next"]();
   end
end
;
Lexer["error"] = function(err_msg)
   if (not compiler_config["lexer_error_msgs"]) then
      return nil;
   end
   print(("[SYNTAX ERROR] " .. (err_msg .. (" at line " .. (Lexer["start_line"] .. (" position " .. Lexer["start_col"]))))));
   local err_line = Lexer["get_text_at_line"](Lexer["start_line"]);
   local offset = (Lexer["start_col"] - 1);
   if ((# err_line) > 80) then
      local starting_col = (Lexer["start_col"] - 40);
      local ending_col = (Lexer["start_col"] + 40);
      local head = "";
      local tail = "";
      if (starting_col <= 1) then
         starting_col = 1;
      else
         head = "...";
      end
      if (ending_col >= (# err_line)) then
         ending_col = (# err_line);
      else
         tail = "...";
      end
      offset = ((# head) + (Lexer["start_col"] - starting_col));
      err_line = (head .. (string["sub"](err_line, starting_col, ending_col) .. tail));
   end
   print(("near " .. err_line));
   io["write"]("     ");
   for _ = 1 , offset , 1 do
      io["write"](" ");
   end
   print("^");
   os["exit"]();
end
;
Lexer["Token"] = function(tag, val)
   return {["tag"]=tag, ["val"]=val, };
end
;
Lexer["skip_multi_line_comments"] = function(equals_signs)
   while (Lexer["peek"]() ~= "]") do
      Lexer["next"]();
      if (Lexer["peek"]() == nil) then
         return nil;
      end
   end
   Lexer["next"]();
   local closing_equals_signs = 0;
   while (Lexer["peek"]() == "=") do
      closing_equals_signs = (closing_equals_signs + 1);
      Lexer["next"]();
   end
   if ((closing_equals_signs == equals_signs) and (Lexer["peek"]() == "]")) then
      Lexer["next"]();
   else
      Lexer["skip_multi_line_comments"](equals_signs);
   end
end
;
Lexer["number"] = function(curr_char)
   local starting_pos = Lexer["pos"];
   if ((curr_char == "0") and ((Lexer["peek"](1) == "x") or (Lexer["peek"](1) == "X"))) then
      Lexer["next"]();
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      while (is_digit[curr_char] or is_hex_alpha[curr_char]) do
         Lexer["next"]();
         curr_char = Lexer["peek"]();
      end
      if (curr_char == ".") then
         Lexer["next"]();
         curr_char = Lexer["peek"]();
         while (is_digit[curr_char] or is_hex_alpha[curr_char]) do
            Lexer["next"]();
            curr_char = Lexer["peek"]();
         end
      end
      if ((curr_char == "p") or (curr_char == "P")) then
         Lexer["next"]();
         if ((Lexer["peek"]() == "+") or (Lexer["peek"]() == "-")) then
            Lexer["next"]();
         end
         curr_char = Lexer["peek"]();
         if (not is_digit[curr_char]) then
            local malformed = string["sub"](Lexer["code_string"], starting_pos, Lexer["pos"]);
            Lexer["error"](("Malformed number \"" .. (malformed .. "\"")));
            return nil;
         end
         while is_digit[curr_char] do
            Lexer["next"]();
            curr_char = Lexer["peek"]();
         end
      end
      local value = string["sub"](Lexer["code_string"], starting_pos, (Lexer["pos"] - 1));
      local num = tonumber(value);
      if (not num) then
         Lexer["error"](("Malformed number \"" .. (value .. "\"")));
         return nil;
      end
      return Lexer["Token"]("NUMBER", tonumber(value));
   end
   while is_digit[curr_char] do
      Lexer["next"]();
      curr_char = Lexer["peek"]();
   end
   if (curr_char == ".") then
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      while is_digit[curr_char] do
         Lexer["next"]();
         curr_char = Lexer["peek"]();
      end
   end
   if ((curr_char == "e") or (curr_char == "E")) then
      Lexer["next"]();
      if ((Lexer["peek"]() == "+") or (Lexer["peek"]() == "-")) then
         Lexer["next"]();
      end
      curr_char = Lexer["peek"]();
      if (not is_digit[curr_char]) then
         local malformed = string["sub"](Lexer["code_string"], starting_pos, Lexer["pos"]);
         Lexer["error"](("Malformed number \"" .. (malformed .. "\"")));
         return nil;
      end
      while is_digit[curr_char] do
         Lexer["next"]();
         curr_char = Lexer["peek"]();
      end
   end
   local value = string["sub"](Lexer["code_string"], starting_pos, (Lexer["pos"] - 1));
   return Lexer["Token"]("NUMBER", tonumber(value));
end
;
Lexer["get_token"] = function()
   Lexer["start_col"] = Lexer["col"];
   Lexer["start_line"] = Lexer["line"];
   Lexer["start_pos"] = Lexer["pos"];
   local curr_char = Lexer["peek"]();
   if (curr_char == nil) then
      return Lexer["Token"]("EOF");
   elseif (curr_char == "+") then
      Lexer["next"]();
      return Lexer["Token"]("+");
   elseif (curr_char == "*") then
      Lexer["next"]();
      return Lexer["Token"]("*");
   elseif (curr_char == "%") then
      Lexer["next"]();
      return Lexer["Token"]("%");
   elseif (curr_char == "^") then
      Lexer["next"]();
      return Lexer["Token"]("^");
   elseif (curr_char == "#") then
      Lexer["next"]();
      return Lexer["Token"]("#");
   elseif (curr_char == "&") then
      Lexer["next"]();
      return Lexer["Token"]("&");
   elseif (curr_char == "|") then
      Lexer["next"]();
      return Lexer["Token"]("|");
   elseif (curr_char == "(") then
      Lexer["next"]();
      return Lexer["Token"]("(");
   elseif (curr_char == ")") then
      Lexer["next"]();
      return Lexer["Token"](")");
   elseif (curr_char == "{") then
      Lexer["next"]();
      return Lexer["Token"]("{");
   elseif (curr_char == "}") then
      Lexer["next"]();
      return Lexer["Token"]("}");
   elseif (curr_char == "]") then
      Lexer["next"]();
      return Lexer["Token"]("]");
   elseif (curr_char == ";") then
      Lexer["next"]();
      return Lexer["Token"](";");
   elseif (curr_char == ",") then
      Lexer["next"]();
      return Lexer["Token"](",");
   elseif (curr_char == ":") then
      Lexer["next"]();
      if (Lexer["peek"]() == ":") then
         Lexer["next"]();
         return Lexer["Token"]("::");
      else
         return Lexer["Token"](":");
      end
   elseif (curr_char == "/") then
      Lexer["next"]();
      if (Lexer["peek"]() == "/") then
         Lexer["next"]();
         return Lexer["Token"]("//");
      else
         return Lexer["Token"]("/");
      end
   elseif (curr_char == "~") then
      Lexer["next"]();
      if (Lexer["peek"]() == "=") then
         Lexer["next"]();
         return Lexer["Token"]("~=");
      else
         return Lexer["Token"]("~");
      end
   elseif (curr_char == "=") then
      Lexer["next"]();
      if (Lexer["peek"]() == "=") then
         Lexer["next"]();
         return Lexer["Token"]("==");
      else
         return Lexer["Token"]("=");
      end
   elseif (curr_char == "<") then
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      if (curr_char == "<") then
         Lexer["next"]();
         return Lexer["Token"]("<<");
      elseif (curr_char == "=") then
         Lexer["next"]();
         return Lexer["Token"]("<=");
      else
         return Lexer["Token"]("<");
      end
   elseif (curr_char == ">") then
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      if (curr_char == ">") then
         Lexer["next"]();
         return Lexer["Token"](">>");
      elseif (curr_char == "=") then
         Lexer["next"]();
         return Lexer["Token"](">=");
      else
         return Lexer["Token"](">");
      end
   elseif (curr_char == ".") then
      if is_digit[Lexer["peek"](1)] then
         return Lexer["number"](curr_char);
      end
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      if (curr_char == ".") then
         Lexer["next"]();
         if (Lexer["peek"]() == ".") then
            Lexer["next"]();
            return Lexer["Token"]("...");
         else
            return Lexer["Token"]("..");
         end
      else
         return Lexer["Token"](".");
      end
   elseif ((((curr_char == " ") or (curr_char == "\t")) or (curr_char == "\r")) or (curr_char == "\n")) then
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      while ((((curr_char == " ") or (curr_char == "\t")) or (curr_char == "\r")) or (curr_char == "\n")) do
         Lexer["next"]();
         curr_char = Lexer["peek"]();
      end
      return Lexer["get_token"]();
   elseif (curr_char == "-") then
      Lexer["next"]();
      if (Lexer["peek"]() == "-") then
         Lexer["next"]();
         if (Lexer["peek"]() == "[") then
            Lexer["next"]();
            local equals_signs = 0;
            while (Lexer["peek"]() == "=") do
               equals_signs = (equals_signs + 1);
               Lexer["next"]();
            end
            if (Lexer["peek"]() == "[") then
               Lexer["skip_multi_line_comments"](equals_signs);
               return Lexer["get_token"]();
            end
         end
         while ((Lexer["peek"]() ~= "\n") and (Lexer["peek"]() ~= nil)) do
            Lexer["next"]();
         end
         Lexer["next"]();
         return Lexer["get_token"]();
      else
         return Lexer["Token"]("-");
      end
   elseif (is_alpha[curr_char] or (curr_char == "_")) then
      local starting_pos = Lexer["pos"];
      curr_char = Lexer["peek"]();
      while ((is_alpha[curr_char] or (curr_char == "_")) or is_digit[curr_char]) do
         Lexer["next"]();
         curr_char = Lexer["peek"]();
      end
      local value = string["sub"](Lexer["code_string"], starting_pos, (Lexer["pos"] - 1));
      if is_keyword[value] then
         return Lexer["Token"](value);
      end
      return Lexer["Token"]("NAME", value);
   elseif ((curr_char == "\"") or (curr_char == "\'")) then
      local opening_quote = curr_char;
      Lexer["next"]();
      local value = "";
      local starting_pos = Lexer["pos"];
      while true do
         curr_char = Lexer["peek"]();
         if ((curr_char == nil) or (curr_char == "\n")) then
            Lexer["error"]("Unterminated string");
            Lexer["next"]();
            return nil;
         elseif (curr_char == "\\") then
            value = (value .. string["sub"](Lexer["code_string"], starting_pos, (Lexer["pos"] - 1)));
            Lexer["next"]();
            curr_char = Lexer["peek"]();
            if (curr_char == "n") then
               value = (value .. "\n");
            elseif (curr_char == "t") then
               value = (value .. "\t");
            elseif (curr_char == "r") then
               value = (value .. "\r");
            elseif (curr_char == "a") then
               value = (value .. "");
            elseif (curr_char == "b") then
               value = (value .. "");
            elseif (curr_char == "f") then
               value = (value .. "");
            elseif (curr_char == "v") then
               value = (value .. "\v");
            elseif (curr_char == "\\") then
               value = (value .. "\\");
            elseif (curr_char == "\"") then
               value = (value .. "\"");
            elseif (curr_char == "\'") then
               value = (value .. "\'");
            else
               Lexer["error"](("Unknown espace sequence \"\\" .. (curr_char .. "\" in string")));
               Lexer["next"]();
               return nil;
            end
            starting_pos = (Lexer["pos"] + 1);
         elseif (curr_char == opening_quote) then
            value = (value .. string["sub"](Lexer["code_string"], starting_pos, (Lexer["pos"] - 1)));
            Lexer["next"]();
            return Lexer["Token"]("STRING", value);
         end
         Lexer["next"]();
      end
   elseif (curr_char == "[") then
      local equals_signs = 0;
      local closing_equals_signs = 0;
      Lexer["next"]();
      curr_char = Lexer["peek"]();
      local next_char = curr_char;
      while (next_char == "=") do
         equals_signs = (equals_signs + 1);
         next_char = Lexer["peek"](equals_signs);
      end
      if (next_char == "[") then
         for _ = 1 , equals_signs , 1 do
            Lexer["next"]();
         end
         Lexer["next"]();
         local starting_pos = Lexer["pos"];
         while true do
            curr_char = Lexer["peek"]();
            local ending_pos = (Lexer["pos"] - 1);
            if (not curr_char) then
               Lexer["error"]("Unterminated string");
               return nil;
            elseif (curr_char == "]") then
               Lexer["next"]();
               curr_char = Lexer["peek"]();
               next_char = curr_char;
               while (next_char == "=") do
                  closing_equals_signs = (closing_equals_signs + 1);
                  next_char = Lexer["peek"](closing_equals_signs);
               end
               if ((closing_equals_signs == equals_signs) and (next_char == "]")) then
                  local value = string["sub"](Lexer["code_string"], starting_pos, ending_pos);
                  for _ = 1 , equals_signs , 1 do
                     Lexer["next"]();
                  end
                  Lexer["next"]();
                  return Lexer["Token"]("STRING", value);
               else
                  closing_equals_signs = 0;
                  Lexer["next"]();
               end
            else
               Lexer["next"]();
            end
         end
      else
         return Lexer["Token"]("[");
      end
   elseif is_digit[curr_char] then
      return Lexer["number"](curr_char);
   else
      Lexer["error"](("Unknown token \"" .. (Lexer["peek"]() .. "\"")));
      Lexer["synchronize"]();
      return nil;
   end
end
;
AST = {};
AST["NameExpr"] = function(name)
   return {["tag"]="NameExpr", ["name"]=name, };
end
;
AST["NilExpr"] = function()
   return {["tag"]="NilExpr", };
end
;
AST["TrueExpr"] = function()
   return {["tag"]="TrueExpr", };
end
;
AST["FalseExpr"] = function()
   return {["tag"]="FalseExpr", };
end
;
AST["NumberExpr"] = function(number)
   return {["tag"]="NumberExpr", ["number"]=number, };
end
;
AST["StringExpr"] = function(str)
   return {["tag"]="StringExpr", ["str"]=str, };
end
;
AST["TableConsExpr"] = function(keyvalues)
   return {["tag"]="TableConsExpr", ["keyvalues"]=keyvalues, };
end
;
AST["TableIndexExpr"] = function(table, index)
   return {["tag"]="TableIndexExpr", ["table"]=table, ["index"]=index, };
end
;
AST["BinExpr"] = function(op, e1, e2)
   return {["tag"]="BinExpr", ["op"]=op, ["e1"]=e1, ["e2"]=e2, };
end
;
AST["UnaryExpr"] = function(op, e)
   return {["tag"]="UnaryExpr", ["op"]=op, ["e"]=e, };
end
;
AST["LambdaExpr"] = function(params, body)
   return {["tag"]="LambdaExpr", ["params"]=params, ["body"]=body, };
end
;
AST["FuncCallExpr"] = function(func, args)
   return {["tag"]="FuncCallExpr", ["func"]=func, ["args"]=args, };
end
;
AST["FuncCallStmt"] = function(func, args)
   return {["tag"]="FuncCallStmt", ["func"]=func, ["args"]=args, };
end
;
AST["AttributionStmt"] = function(target, value)
   return {["tag"]="AttributionStmt", ["target"]=target, ["value"]=value, };
end
;
AST["BreakStmt"] = function()
   return {["tag"]="BreakStmt", };
end
;
AST["WhileStmt"] = function(condition, block)
   return {["tag"]="WhileStmt", ["condition"]=condition, ["block"]=block, };
end
;
AST["IfStmt"] = function(condition, then_branch, else_branch)
   return {["tag"]="IfStmt", ["condition"]=condition, ["then_branch"]=then_branch, ["else_branch"]=else_branch, };
end
;
AST["LocalStmt"] = function(name, value, remainder)
   return {["tag"]="LocalStmt", ["name"]=name, ["value"]=value, ["remainder"]=remainder, };
end
;
AST["ReturnStmt"] = function(value)
   return {["tag"]="ReturnStmt", ["value"]=value, };
end
;
AST["BlockStmt"] = function(stmts)
   stmts["tag"] = "BlockStmt";
   return stmts;
end
;
AST["ForStmt"] = function(idx, fst, lst, inc, block)
   return {["tag"]="ForStmt", ["idx"]=idx, ["fst"]=fst, ["lst"]=lst, ["inc"]=inc, ["block"]=block, };
end
;
AST["Chunk"] = function(block)
   block["tag"] = "Chunk";
   return block;
end
;
escape_string = function(str)
   local new_str = {};
   for i = 1 , (# str) , 1 do
      local char = string["sub"](str, i, i);
      if (char == "\n") then
         new_str[i] = "\\n";
      elseif (char == "\r") then
         new_str[i] = "\\r";
      elseif (char == "\t") then
         new_str[i] = "\\t";
      elseif (char == "\v") then
         new_str[i] = "\\v";
      elseif (char == "\'") then
         new_str[i] = "\\\'";
      elseif (char == "\"") then
         new_str[i] = "\\\"";
      elseif (char == "\\") then
         new_str[i] = "\\\\";
      else
         new_str[i] = char;
      end
   end
   return table["concat"](new_str);
end
;
AST["print"] = function(ast, identation)
   identation = (identation or 0);
   local ident = nil;
   ident = function(n)
      for _ = 1 , n , 1 do
         io["write"](" ");
      end
   end
;
   if (ast == nil) then
      io["write"]("--[ERROR]: Invalid ast node is nil\n");
   elseif (ast["tag"] == nil) then
      io["write"]("--[ERROR]: Trying to show an untagged ast node\n");
   elseif (ast["tag"] == "NameExpr") then
      io["write"](ast["name"]);
   elseif (ast["tag"] == "NilExpr") then
      io["write"]("nil");
   elseif (ast["tag"] == "TrueExpr") then
      io["write"]("true");
   elseif (ast["tag"] == "FalseExpr") then
      io["write"]("false");
   elseif (ast["tag"] == "NumberExpr") then
      io["write"](ast["number"]);
   elseif (ast["tag"] == "StringExpr") then
      io["write"](("\"" .. (escape_string(ast["str"]) .. "\"")));
   elseif (ast["tag"] == "TableConsExpr") then
      io["write"]("{");
      for i = 1 , (# ast["keyvalues"]) , 1 do
         local key = ast["keyvalues"][i]["key"];
         local val = ast["keyvalues"][i]["val"];
         io["write"]("[");
         AST["print"](key, identation);
         io["write"]("]=");
         AST["print"](val, identation);
         io["write"](", ");
      end
      io["write"]("}");
   elseif (ast["tag"] == "TableIndexExpr") then
      AST["print"](ast["table"], identation);
      io["write"]("[");
      AST["print"](ast["index"], identation);
      io["write"]("]");
   elseif (ast["tag"] == "BinExpr") then
      io["write"]("(");
      AST["print"](ast["e1"], identation);
      io["write"]((" " .. (ast["op"] .. " ")));
      AST["print"](ast["e2"], identation);
      io["write"](")");
   elseif (ast["tag"] == "UnaryExpr") then
      io["write"]("(");
      io["write"]((ast["op"] .. " "));
      AST["print"](ast["e"], identation);
      io["write"](")");
   elseif (ast["tag"] == "LambdaExpr") then
      io["write"]("function(");
      if ((# ast["params"]) == 0) then
         io["write"](")\n");
      else
         io["write"](ast["params"][1]);
         for i = 2 , (# ast["params"]) , 1 do
            io["write"]((", " .. ast["params"][i]));
         end
         io["write"](")\n");
      end
      for i = 1 , (# ast["body"]) , 1 do
         AST["print"](ast["body"][i], (identation + 3));
      end
      ident(identation);
      io["write"]("end\n");
   elseif (ast["tag"] == "FuncCallExpr") then
      AST["print"](ast["func"], identation);
      if ((# ast["args"]) == 0) then
         io["write"]("()");
      else
         io["write"]("(");
         AST["print"](ast["args"][1], identation);
         for i = 2 , (# ast["args"]) , 1 do
            io["write"](", ");
            AST["print"](ast["args"][i], identation);
         end
         io["write"](")");
      end
   elseif (ast["tag"] == "FuncCallStmt") then
      ident(identation);
      AST["print"](ast["func"], identation);
      if ((# ast["args"]) == 0) then
         io["write"]("();\n");
      else
         io["write"]("(");
         AST["print"](ast["args"][1], identation);
         for i = 2 , (# ast["args"]) , 1 do
            io["write"](", ");
            AST["print"](ast["args"][i], identation);
         end
         io["write"](")");
         io["write"](";\n");
      end
   elseif (ast["tag"] == "AttributionStmt") then
      ident(identation);
      AST["print"](ast["target"], identation);
      io["write"](" = ");
      AST["print"](ast["value"], identation);
      io["write"](";\n");
   elseif (ast["tag"] == "BreakStmt") then
      ident(identation);
      io["write"]("break");
      io["write"](";\n");
   elseif (ast["tag"] == "WhileStmt") then
      ident(identation);
      io["write"]("while ");
      AST["print"](ast["condition"], identation);
      io["write"](" do\n");
      for i = 1 , (# ast["block"]) , 1 do
         AST["print"](ast["block"][i], (identation + 3));
      end
      ident(identation);
      io["write"]("end\n");
   elseif (ast["tag"] == "IfStmt") then
      ident(identation);
      io["write"]("if ");
      AST["print"](ast["condition"]);
      io["write"](" then\n");
      for i = 1 , (# ast["then_branch"]) , 1 do
         AST["print"](ast["then_branch"][i], (identation + 3));
      end
      local node = ast;
      while ((# node["else_branch"]) ~= 0) do
         if (((# node["else_branch"]) == 1) and (node["else_branch"][1]["tag"] == "IfStmt")) then
            node = node["else_branch"][1];
            ident(identation);
            io["write"]("elseif ");
            AST["print"](node["condition"], identation);
            io["write"](" then\n");
            for i = 1 , (# node["then_branch"]) , 1 do
               AST["print"](node["then_branch"][i], (identation + 3));
            end
         else
            ident(identation);
            io["write"]("else\n");
            for i = 1 , (# node["else_branch"]) , 1 do
               AST["print"](node["else_branch"][i], (identation + 3));
            end
            break;
         end
      end
      ident(identation);
      io["write"]("end\n");
   elseif (ast["tag"] == "LocalStmt") then
      ident(identation);
      io["write"](("local " .. (ast["name"] .. " = ")));
      AST["print"](ast["value"], identation);
      io["write"](";\n");
      for i = 1 , (# ast["remainder"]) , 1 do
         AST["print"](ast["remainder"][i], identation);
      end
   elseif (ast["tag"] == "ReturnStmt") then
      ident(identation);
      io["write"]("return ");
      AST["print"](ast["value"], identation);
      io["write"](";\n");
   elseif (ast["tag"] == "BlockStmt") then
      ident(identation);
      io["write"]("do\n");
      for i = 1 , (# ast) , 1 do
         AST["print"](ast[i], (identation + 3));
      end
      ident(identation);
      io["write"]("end\n");
   elseif (ast["tag"] == "ForStmt") then
      ident(identation);
      io["write"](("for " .. (ast["idx"] .. " = ")));
      AST["print"](ast["fst"]);
      io["write"](" , ");
      AST["print"](ast["lst"]);
      io["write"](" , ");
      AST["print"](ast["inc"]);
      io["write"](" do\n");
      for i = 1 , (# ast["block"]) , 1 do
         AST["print"](ast["block"][i], (identation + 3));
      end
      ident(identation);
      io["write"]("end\n");
   elseif (ast["tag"] == "Chunk") then
      for i = 1 , (# ast) , 1 do
         AST["print"](ast[i], 0);
      end
   else
      io["write"](("-- [ERROR]: Unhandled AST node with tag" .. (ast["tag"] .. "\n")));
   end
end
;
Parser = {};
Parser["init"] = function()
   Parser["had_errors"] = false;
   Parser["line"] = Lexer["start_line"];
   Parser["col"] = Lexer["start_col"];
   Parser["curr_tok"] = (Lexer["get_token"]() or Lexer["Token"]("Error"));
   Parser["next_line"] = Lexer["start_line"];
   Parser["next_col"] = Lexer["start_col"];
   Parser["next_tok"] = (Lexer["get_token"]() or Lexer["Token"]("Error"));
end
;
Parser["nicefy_expected"] = function(tag)
   local nice_message = ("a \"" .. (tag .. "\""));
   if (tag == "NAME") then
      nice_message = "a identifier";
   elseif (tag == "STRING") then
      nice_message = "a string";
   elseif (tag == "NUMBER") then
      nice_message = "a number";
   elseif (tag == "EOF") then
      nice_message = "to reach the end of file";
   end
   return nice_message;
end
;
Parser["nicefy_received"] = function(tok)
   local nice_message = ("got a \"" .. (tok["tag"] .. "\""));
   if (tok["tag"] == "NAME") then
      nice_message = ("got a identifier \"" .. (tok["val"] .. "\""));
   elseif (tok["tag"] == "STRING") then
      local val = tok["val"];
      if ((# val) > 30) then
         val = (string["sub"](val, 1, 25) .. "[...]");
      end
      nice_message = ("got the string \"" .. (val .. "\""));
   elseif (tok["tag"] == "NUMBER") then
      nice_message = ("got the number \"" .. (tok["val"] .. "\""));
   elseif (tok["tag"] == "EOF") then
      nice_message = "reached the end of file";
   elseif (tok["tag"] == "Error") then
      nice_message = "got a syntax error";
   end
   return nice_message;
end
;
Parser["error"] = function(err_msg)
   Parser["had_errors"] = true;
   if (not compiler_config["parser_error_msgs"]) then
      return nil;
   end
   local line = Parser["line"];
   local col = Parser["col"];
   print(("[PARSER ERROR] " .. (err_msg .. (" at line " .. (line .. (" position " .. col))))));
   local err_line = Lexer["get_text_at_line"](line);
   local offset = (col - 1);
   if ((# err_line) > 80) then
      local starting_col = (col - 40);
      local ending_col = (col + 40);
      local head = "";
      local tail = "";
      if (starting_col <= 1) then
         starting_col = 1;
      else
         head = "...";
      end
      if (ending_col >= (# err_line)) then
         ending_col = (# err_line);
      else
         tail = "...";
      end
      offset = ((# head) + (col - starting_col));
      err_line = (head .. (string["sub"](err_line, starting_col, ending_col) .. tail));
   end
   print(("near " .. err_line));
   io["write"]("     ");
   for _ = 1 , offset , 1 do
      io["write"](" ");
   end
   print("^");
   os["exit"]();
end
;
Parser["peek"] = function(tag)
   return (tag == Parser["curr_tok"]["tag"]);
end
;
Parser["peek_next"] = function(tag)
   return (tag == Parser["next_tok"]["tag"]);
end
;
Parser["advance"] = function()
   Parser["curr_tok"] = Parser["next_tok"];
   Parser["line"] = Parser["next_line"];
   Parser["col"] = Parser["next_col"];
   Parser["next_line"] = Lexer["start_line"];
   Parser["next_col"] = Lexer["start_col"];
   Parser["next_tok"] = (Lexer["get_token"]() or Lexer["Token"]("Error"));
end
;
Parser["match"] = function(tag)
   if Parser["peek"](tag) then
      Parser["advance"]();
      return true;
   else
      local nice_tag = Parser["nicefy_expected"](tag);
      local nice_err = Parser["nicefy_received"](Parser["curr_tok"]);
      Parser["error"](("Expected " .. (nice_tag .. (", but " .. (nice_err .. " instead")))), 1);
      return false;
   end
end
;
Parser["expr12"] = function()
   local e1 = Parser["simpleexpr"]();
   if Parser["peek"]("^") then
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr11"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr11"] = function()
   if (((Parser["peek"]("-") or Parser["peek"]("not")) or Parser["peek"]("#")) or Parser["peek"]("~")) then
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e = Parser["expr11"]();
      return AST["UnaryExpr"](op, e);
   end
   return Parser["expr12"]();
end
;
Parser["expr10"] = function()
   local e1 = Parser["expr11"]();
   while (((Parser["peek"]("*") or Parser["peek"]("/")) or Parser["peek"]("//")) or Parser["peek"]("%")) do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr11"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr9"] = function()
   local e1 = Parser["expr10"]();
   while (Parser["peek"]("+") or Parser["peek"]("-")) do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr10"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr8"] = function()
   local e1 = Parser["expr9"]();
   if Parser["peek"]("..") then
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr8"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr7"] = function()
   local e1 = Parser["expr8"]();
   while (Parser["peek"]("<<") or Parser["peek"](">>")) do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr8"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr6"] = function()
   local e1 = Parser["expr7"]();
   while Parser["peek"]("&") do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr7"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr5"] = function()
   local e1 = Parser["expr6"]();
   while Parser["peek"]("~") do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr6"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr4"] = function()
   local e1 = Parser["expr5"]();
   while Parser["peek"]("|") do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr5"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr3"] = function()
   local e1 = Parser["expr4"]();
   while (((((Parser["peek"](">") or Parser["peek"](">=")) or Parser["peek"]("<")) or Parser["peek"]("<=")) or Parser["peek"]("==")) or Parser["peek"]("~=")) do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr4"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr2"] = function()
   local e1 = Parser["expr3"]();
   while Parser["peek"]("and") do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr3"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr1"] = function()
   local e1 = Parser["expr2"]();
   while Parser["peek"]("or") do
      local op = Parser["curr_tok"]["tag"];
      Parser["advance"]();
      local e2 = Parser["expr2"]();
      e1 = AST["BinExpr"](op, e1, e2);
   end
   return e1;
end
;
Parser["expr"] = function()
   return Parser["expr1"]();
end
;
Parser["keyvalue"] = function(next_index)
   local key = nil;
   local val = nil;
   if (Parser["peek"]("NAME") and Parser["peek_next"]("=")) then
      key = AST["StringExpr"](Parser["curr_tok"]["val"]);
      Parser["advance"]();
      Parser["advance"]();
      val = Parser["expr"]();
   elseif Parser["peek"]("[") then
      Parser["advance"]();
      key = Parser["expr"]();
      Parser["match"]("]");
      Parser["match"]("=");
      val = Parser["expr"]();
   elseif (((((((((((((Parser["peek"]("nil") or Parser["peek"]("false")) or Parser["peek"]("true")) or Parser["peek"]("NUMBER")) or Parser["peek"]("not")) or Parser["peek"]("-")) or Parser["peek"]("#")) or Parser["peek"]("~")) or Parser["peek"]("STRING")) or Parser["peek"]("...")) or Parser["peek"]("function")) or Parser["peek"]("NAME")) or Parser["peek"]("(")) or Parser["peek"]("{")) then
      key = AST["NumberExpr"](next_index["val"]);
      next_index["val"] = (next_index["val"] + 1);
      val = Parser["expr"]();
   else
      return Parser["error"]("Invalid table field inside constructor");
   end
   return {["key"]=key, ["val"]=val, };
end
;
Parser["keyvalues"] = function()
   local next_index = {["val"]=1, };
   local keyvalues = {[1]=Parser["keyvalue"](next_index), };
   while (Parser["peek"](",") or Parser["peek"](";")) do
      Parser["advance"]();
      if Parser["peek"]("}") then
         break;
      end
      keyvalues[((# keyvalues) + 1)] = Parser["keyvalue"](next_index);
   end
   return keyvalues;
end
;
Parser["exprs"] = function()
   local exprs = {};
   exprs[1] = Parser["expr"]();
   while Parser["peek"](",") do
      Parser["advance"]();
      exprs[((# exprs) + 1)] = Parser["expr"]();
   end
   return exprs;
end
;
Parser["primaryexpr"] = function()
   if Parser["peek"]("(") then
      Parser["advance"]();
      local expr = Parser["expr"]();
      Parser["match"](")");
      return expr;
   elseif Parser["peek"]("NAME") then
      local expr = AST["NameExpr"](Parser["curr_tok"]["val"]);
      Parser["advance"]();
      return expr;
   end
   return Parser["error"](("Expected a name or parenthesized expression, but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead")));
end
;
Parser["args"] = function()
   if Parser["peek"]("(") then
      Parser["advance"]();
      if Parser["peek"](")") then
         Parser["advance"]();
         return {};
      end
      local args = Parser["exprs"]();
      Parser["match"](")");
      return args;
   elseif Parser["peek"]("{") then
      Parser["advance"]();
      local keyvalues = nil;
      if Parser["peek"]("}") then
         keyvalues = {};
      else
         keyvalues = Parser["keyvalues"]();
      end
      Parser["match"]("}");
      return {[1]=AST["TableConsExpr"](keyvalues), };
   elseif Parser["peek"]("STRING") then
      local val = Parser["curr_tok"]["val"];
      Parser["advance"]();
      return {[1]=AST["StringExpr"](val), };
   else
      return Parser["error"](("Expected arguments for a function or method, " .. ("but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead"))), 1);
   end
end
;
Parser["suffixedexpr"] = function()
   local expr = Parser["primaryexpr"]();
   while (((((Parser["peek"]("[") or Parser["peek"](".")) or Parser["peek"](":")) or Parser["peek"]("(")) or Parser["peek"]("STRING")) or Parser["peek"]("{")) do
      if Parser["peek"]("[") then
         Parser["advance"]();
         local index = Parser["expr"]();
         Parser["match"]("]");
         expr = AST["TableIndexExpr"](expr, index);
      elseif ((Parser["peek"]("(") or Parser["peek"]("STRING")) or Parser["peek"]("{")) then
         local args = Parser["args"]();
         expr = AST["FuncCallExpr"](expr, args);
      elseif Parser["peek"](":") then
         Parser["advance"]();
         local method_name = nil;
         if Parser["peek"]("NAME") then
            method_name = Parser["curr_tok"]["val"];
         end
         Parser["match"]("NAME");
         local caller = AST["TableIndexExpr"](expr, AST["StringExpr"](method_name));
         Parser["match"]("(");
         local args = {};
         if (not Parser["peek"](")")) then
            args = Parser["exprs"]();
         end
         Parser["match"](")");
         local new_args = {[1]=expr, };
         for i = 1 , (# args) , 1 do
            new_args[(1 + i)] = args[i];
         end
         expr = AST["FuncCallExpr"](caller, new_args);
      elseif Parser["peek"](".") then
         Parser["advance"]();
         local field = nil;
         if Parser["peek"]("NAME") then
            field = Parser["curr_tok"]["val"];
         end
         Parser["match"]("NAME");
         expr = AST["TableIndexExpr"](expr, AST["StringExpr"](field));
      end
   end
   return expr;
end
;
Parser["simpleexpr"] = function()
   if Parser["peek"]("nil") then
      Parser["advance"]();
      return AST["NilExpr"]();
   elseif Parser["peek"]("false") then
      Parser["advance"]();
      return AST["FalseExpr"]();
   elseif Parser["peek"]("true") then
      Parser["advance"]();
      return AST["TrueExpr"]();
   elseif Parser["peek"]("NUMBER") then
      local val = Parser["curr_tok"]["val"];
      Parser["advance"]();
      return AST["NumberExpr"](val);
   elseif Parser["peek"]("STRING") then
      local val = Parser["curr_tok"]["val"];
      Parser["advance"]();
      return AST["StringExpr"](val);
   elseif Parser["peek"]("function") then
      Parser["advance"]();
      return Parser["funcbody"]();
   elseif (Parser["peek"]("NAME") or Parser["peek"]("(")) then
      return Parser["suffixedexpr"]();
   elseif Parser["peek"]("{") then
      Parser["advance"]();
      if Parser["peek"]("}") then
         Parser["advance"]();
         return AST["TableConsExpr"]({});
      end
      local keyvalues = nil;
      if Parser["peek"]("}") then
         keyvalues = {};
      else
         keyvalues = Parser["keyvalues"]();
      end
      Parser["match"]("}");
      return AST["TableConsExpr"](keyvalues);
   else
      return Parser["error"](("Expected an expression, but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead")), 1);
   end
end
;
Parser["funcname"] = function()
   local identifier = nil;
   if (not Parser["peek"]("NAME")) then
      return Parser["error"](("Expected a function identifier, but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead")));
   end
   identifier = AST["NameExpr"](Parser["curr_tok"]["val"]);
   Parser["advance"]();
   while Parser["peek"](".") do
      Parser["advance"]();
      if Parser["peek"]("NAME") then
         local idx = AST["StringExpr"](Parser["curr_tok"]["val"]);
         Parser["advance"]();
         identifier = AST["TableIndexExpr"](identifier, idx);
      else
         return Parser["error"](("Expected a name after \'.\', but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead")));
      end
   end
   return identifier;
end
;
Parser["funcbody"] = function()
   Parser["match"]("(");
   local params = {};
   if (not Parser["peek"](")")) then
      if Parser["peek"]("NAME") then
         params[((# params) + 1)] = Parser["curr_tok"]["val"];
      end
      Parser["match"]("NAME");
      while Parser["peek"](",") do
         Parser["advance"]();
         if Parser["peek"]("NAME") then
            params[((# params) + 1)] = Parser["curr_tok"]["val"];
         end
         Parser["match"]("NAME");
      end
   end
   Parser["match"](")");
   local body = Parser["block"]();
   Parser["match"]("end");
   return AST["LambdaExpr"](params, body);
end
;
Parser["elsestmt"] = function()
   Parser["match"]("else");
   return Parser["block"]();
end
;
Parser["elseifstmt"] = function()
   if Parser["peek"]("else") then
      return Parser["elsestmt"]();
   end
   Parser["match"]("elseif");
   local condition = Parser["expr"]();
   Parser["match"]("then");
   local then_branch = Parser["block"]();
   local else_branch = {};
   if Parser["peek"]("elseif") then
      else_branch = Parser["elseifstmt"]();
   elseif Parser["peek"]("else") then
      else_branch = Parser["elsestmt"]();
   end
   return AST["BlockStmt"]({[1]=AST["IfStmt"](condition, then_branch, else_branch), });
end
;
Parser["ifstmt"] = function()
   Parser["match"]("if");
   local condition = Parser["expr"]();
   Parser["match"]("then");
   local then_branch = Parser["block"]();
   local else_branch = {};
   if (Parser["peek"]("elseif") or Parser["peek"]("else")) then
      else_branch = Parser["elseifstmt"]();
   end
   Parser["match"]("end");
   return AST["IfStmt"](condition, then_branch, else_branch);
end
;
Parser["stmt"] = function()
   if Parser["peek"]("break") then
      Parser["advance"]();
      return AST["BreakStmt"]();
   elseif Parser["peek"]("do") then
      Parser["advance"]();
      local block = Parser["block"]();
      Parser["match"]("end");
      return block;
   elseif Parser["peek"]("while") then
      Parser["advance"]();
      local condition = Parser["expr"]();
      Parser["match"]("do");
      local body = Parser["block"]();
      Parser["match"]("end");
      return AST["WhileStmt"](condition, body);
   elseif Parser["peek"]("if") then
      return Parser["ifstmt"]();
   elseif Parser["peek"]("for") then
      Parser["advance"]();
      if (Parser["peek"]("NAME") and Parser["peek_next"]("=")) then
         local idx_name = Parser["curr_tok"]["val"];
         Parser["advance"]();
         Parser["advance"]();
         local fst = Parser["expr"]();
         Parser["match"](",");
         local lst = Parser["expr"]();
         local inc = AST["NumberExpr"](1);
         if Parser["peek"](",") then
            Parser["advance"]();
            inc = Parser["expr"]();
         end
         Parser["match"]("do");
         local block = Parser["block"]();
         Parser["match"]("end");
         return AST["ForStmt"](idx_name, fst, lst, inc, block);
      else
         return Parser["error"]("Invalid for loop iterator");
      end
   elseif Parser["peek"]("function") then
      Parser["advance"]();
      local identifier_expr = Parser["funcname"]();
      local lambda_expr = Parser["funcbody"]();
      return AST["AttributionStmt"](identifier_expr, lambda_expr);
   elseif Parser["peek"]("local") then
      Parser["advance"]();
      if Parser["peek"]("function") then
         Parser["advance"]();
         local identifier = nil;
         if Parser["peek"]("NAME") then
            identifier = AST["NameExpr"](Parser["curr_tok"]["val"]);
         end
         Parser["match"]("NAME");
         local lambda_expr = Parser["funcbody"]();
         local remainder = Parser["block"]();
         local new_remainder = {[1]=AST["AttributionStmt"](identifier, lambda_expr), };
         for i = 1 , (# remainder) , 1 do
            new_remainder[(1 + i)] = remainder[i];
         end
         local local_foo_stmt = AST["LocalStmt"](identifier["name"], AST["NilExpr"](), new_remainder);
         return local_foo_stmt;
      elseif Parser["peek"]("NAME") then
         local identifier = Parser["curr_tok"]["val"];
         Parser["advance"]();
         local value = AST["NilExpr"]();
         if Parser["peek"]("=") then
            Parser["advance"]();
            value = Parser["expr"]();
         end
         local remainder = Parser["block"]();
         return AST["LocalStmt"](identifier, value, remainder);
      else
         return Parser["error"](("Expected a variable or a function declaration" .. (" after \"local\", but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead"))));
      end
   elseif (Parser["peek"]("NAME") or Parser["peek"]("(")) then
      local identifier = Parser["suffixedexpr"]();
      if (identifier["tag"] == "FuncCallExpr") then
         return AST["FuncCallStmt"](identifier["func"], identifier["args"]);
      elseif ((identifier["tag"] == "TableIndexExpr") or (identifier["tag"] == "NameExpr")) then
         Parser["match"]("=");
         local value = Parser["expr"]();
         return AST["AttributionStmt"](identifier, value);
      else
         return Parser["error"](("Expected a attribution or function call but, " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead")));
      end
   else
      return Parser["error"](("Expected a Statement, but " .. (Parser["nicefy_received"](Parser["curr_tok"]) .. " instead")));
   end
end
;
Parser["stmts"] = function()
   local stmts = {};
   while ((((((((((Parser["peek"]("local") or Parser["peek"]("function")) or Parser["peek"]("for")) or Parser["peek"]("if")) or Parser["peek"]("repeat")) or Parser["peek"]("while")) or Parser["peek"]("do")) or Parser["peek"]("break")) or Parser["peek"]("NAME")) or Parser["peek"]("(")) or Parser["peek"](";")) do
      if Parser["peek"](";") then
         Parser["advance"]();
      else
         local stmt = Parser["stmt"]();
         if (stmt["tag"] ~= nil) then
            stmts[((# stmts) + 1)] = stmt;
         else
            for i = 1 , (# stmt) , 1 do
               stmts[((# stmts) + 1)] = stmt[i];
            end
         end
      end
   end
   return stmts;
end
;
Parser["block"] = function()
   local stmts = Parser["stmts"]();
   if Parser["peek"]("return") then
      Parser["advance"]();
      if ((((((((((((Parser["peek"]("nil") or Parser["peek"]("(")) or Parser["peek"]("-")) or Parser["peek"]("#")) or Parser["peek"]("not")) or Parser["peek"]("~")) or Parser["peek"]("false")) or Parser["peek"]("true")) or Parser["peek"]("NUMBER")) or Parser["peek"]("STRING")) or Parser["peek"]("function")) or Parser["peek"]("NAME")) or Parser["peek"]("{")) then
         stmts[((# stmts) + 1)] = AST["ReturnStmt"](Parser["expr"]());
      else
         stmts[((# stmts) + 1)] = AST["ReturnStmt"](AST["NilExpr"]());
      end
   end
   if Parser["peek"](";") then
      Parser["advance"]();
   end
   return AST["BlockStmt"](stmts);
end
;
Parser["chunk"] = function()
   local chunk = AST["Chunk"](Parser["block"]());
   Parser["match"]("EOF");
   return chunk;
end
;
runtime_error = function(err_msg)
   print(("[RUNTIME ERROR]: " .. err_msg));
   os["exit"](0);
end
;
check_number = function(val)
   val_as_number = tonumber(val);
   if (val == nil) then
      runtime_error((type(val) .. " found where a number was expected"));
   end
   return val_as_number;
end
;
check_integral = function(val)
   val_as_integral = math["tointeger"](val);
   if (val_as_integral == nil) then
      runtime_error("number has no integer representation");
   end
   return val_as_integral;
end
;
AST["eval"] = function(node, env)
   env = (env or {});
   if (node["tag"] == "TableConstructor") then
      local tab = {};
      local field_list = node["fieldlist"];
      local array_len = 0;
      while (field_list["tag"] ~= "Empty") do
         local head = field_list["head"];
         if (head["key"]["tag"] == "Empty") then
            tab[(array_len + 1)] = AST["eval"](head["val"], env);
            array_len = (array_len + 1);
         else
            local key = AST["eval"](head["key"], env);
            local val = AST["eval"](head["val"], env);
            tab[key] = val;
         end
         field_list = field_list["tail"];
      end
      return tab;
   elseif (node["tag"] == "Name") then
      return env[node["identifier"]];
   elseif (node["tag"] == "TableIndex") then
      local tab = AST["eval"](node["identifier"], env);
      if (tab == nil) then
         runtime_error("Attempted to index a nil value");
      end
      local index = AST["eval"](node["index"], env);
      return tab[index];
   elseif (node["tag"] == "FunctionCall") then
      local func = AST["eval"](node["identifier"], env);
      if (func == nil) then
         runtime_error("Attempted to call a nil value");
      end
      local args = {};
      local arg_list = node["args"];
      while (arg_list["tag"] ~= "Empty") do
         local head = arg_list["head"];
         args[((# args) + 1)] = AST["eval"](head, env);
         arg_list = arg_list["tail"];
      end
      return func(table["unpack"](args));
   elseif (node["tag"] == "Nil") then
      return nil;
   elseif (node["tag"] == "True") then
      return true;
   elseif (node["tag"] == "False") then
      return false;
   elseif (node["tag"] == "Number") then
      return node["val"];
   elseif (node["tag"] == "String") then
      return node["val"];
   elseif (node["tag"] == "BinExpr") then
      local binop = node["binop"];
      if (binop == "+") then
         return (check_number(AST["eval"](node["e1"], env)) + check_number(AST["eval"](node["e2"], env)));
      elseif (binop == "-") then
         return (check_number(AST["eval"](node["e1"], env)) - check_number(AST["eval"](node["e2"], env)));
      elseif (binop == "*") then
         return (check_number(AST["eval"](node["e1"], env)) * check_number(AST["eval"](node["e2"], env)));
      elseif (binop == "/") then
         local e1 = check_number(AST["eval"](node["e1"], env));
         local e2 = check_number(AST["eval"](node["e2"], env));
         if (e2 == 0) then
            runtime_error(("Attempted to perform " .. (e1 .. (binop .. e2))));
         end
         return (e1 / e2);
      elseif (binop == "//") then
         local e1 = check_number(AST["eval"](node["e1"], env));
         local e2 = check_number(AST["eval"](node["e2"], env));
         if (e2 == 0) then
            runtime_error(("Attempted to perform " .. (e1 .. (binop .. e2))));
         end
         return (e1 // e2);
      elseif (binop == "^") then
         return (check_number(AST["eval"](node["e1"], env)) ^ check_number(AST["eval"](node["e2"], env)));
      elseif (binop == "%") then
         local e1 = check_number(AST["eval"](node["e1"], env));
         local e2 = check_number(AST["eval"](node["e2"], env));
         if (e2 == 0) then
            runtime_error(("Attempted to perform " .. (e1 .. (binop .. e2))));
         end
         return (e1 % e2);
      elseif (binop == "&") then
         return (check_integral(AST["eval"](node["e1"], env)) & check_integral(AST["eval"](node["e2"], env)));
      elseif (binop == "~") then
         return (check_integral(AST["eval"](node["e1"], env)) ~ check_integral(AST["eval"](node["e2"], env)));
      elseif (binop == "|") then
         return (check_integral(AST["eval"](node["e1"], env)) | check_integral(AST["eval"](node["e2"], env)));
      elseif (binop == ">>") then
         return (check_integral(AST["eval"](node["e1"], env)) >> check_integral(AST["eval"](node["e2"], env)));
      elseif (binop == "<<") then
         return (check_integral(AST["eval"](node["e1"], env)) << check_integral(AST["eval"](node["e2"], env)));
      elseif (binop == "..") then
         local e1 = AST["eval"](node["e1"], env);
         local e2 = AST["eval"](node["e2"], env);
         if (((type(e1) ~= "number") and (type(e1) ~= "string")) or ((type(e2) ~= "number") and (type(e2) ~= "string"))) then
            local wrong_type = nil;
            if (type(e1) == "string") then
               wrong_type = type(e2);
            else
               wrong_type = type(e1);
            end
            runtime_error(("Attempted to concatenate a " .. (wrong_type .. " value")));
         end
         return (e1 .. e2);
      elseif (binop == "<") then
         return (check_number(AST["eval"](node["e1"], env)) < check_number(AST["eval"](node["e2"], env)));
      elseif (binop == "<=") then
         return (check_number(AST["eval"](node["e1"], env)) <= check_number(AST["eval"](node["e2"], env)));
      elseif (binop == ">") then
         return (check_number(AST["eval"](node["e1"], env)) > check_number(AST["eval"](node["e2"], env)));
      elseif (binop == ">=") then
         return (check_number(AST["eval"](node["e1"], env)) >= check_number(AST["eval"](node["e2"], env)));
      elseif (binop == "==") then
         return (AST["eval"](node["e1"], env) == AST["eval"](node["e2"], env));
      elseif (binop == "~=") then
         return (AST["eval"](node["e1"], env) ~= AST["eval"](node["e2"], env));
      elseif (binop == "and") then
         return (AST["eval"](node["e1"], env) and AST["eval"](node["e2"], env));
      elseif (binop == "or") then
         return (AST["eval"](node["e1"], env) or AST["eval"](node["e2"], env));
      end
   elseif (node["tag"] == "UnaryExpr") then
      local unop = node["unop"];
      if (unop == "-") then
         return (- check_number(AST["eval"](node["e"], env)));
      elseif (unop == "not") then
         kkk = 1;
         return (not AST["eval"](node["e"], env));
      elseif (unop == "#") then
         local val = AST["eval"](node["e"], env);
         if (type(val) ~= "table") then
            runtime_error(("Attempted to get length of " .. (type(val) .. " value")));
         end
         return (# val);
      elseif (unop == "~") then
         return (~ check_integral(AST["eval"](node["e"], env)));
      end
   else
      print("Couldn\'t parse a expression");
   end
end
;
Generator = {};
Generator["init"] = function()
   Generator["env"] = {};
   Generator["consts"] = {};
   Generator["cmds"] = {};
end
;
Generator["new"] = function(cmd_name, arg1, arg2, arg3)
   local instruction = cmd_name;
   if (arg1 ~= nil) then
      instruction = (instruction .. (" " .. arg1));
   end
   if (arg2 ~= nil) then
      instruction = (instruction .. (" " .. arg2));
   end
   if (arg3 ~= nil) then
      instruction = (instruction .. (" " .. arg3));
   end
   Generator["cmds"][((# Generator["cmds"]) + 1)] = instruction;
end
;
Generator["error"] = function(err_msg)
   print(("[CODEGEN ERROR] " .. err_msg));
   Generator["new"]("INVALID");
end
;
Generator["LocalDecl"] = function(node)
   if (node["var_list"]["tail"]["tag"] ~= "Empty") then
      Generator["error"]("Multiple attribution is not yet implemented");
   end
   if (node["expr_list"] == "Empty") then
      Generator["new"]("NULL");
   else
      Generator["gen"](node["expr_list"]);
   end
   Generator["gen"](node["var_list"]["head"]);
end
;
Generator["gen"] = function(node)
   if (node["tag"] == "Error") then
      Generator["error"](("Tried Generating code " .. "after a Parse or Syntax Error has ocurred"));
   elseif (node["tag"] == "TableConstructor") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Name") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "TableIndex") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "FunctionCall") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Nil") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "True") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "False") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Number") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "String") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Elipsis") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "FuncDef") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "BinExpr") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "UnaryExpr") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "ExprList") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Empty") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "VarList") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "AttrbStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "StmtList") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Block") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Chunk") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Params") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "NameList") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "VarArgParam") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Field") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "FieldList") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "LabelStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "Break") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "GotoStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "DoStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "WhileStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "RepeatStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "IfStmt") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "GlobalDecl") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "GlobalDecl") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "GlobalStar") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
   elseif (node["tag"] == "LocalDecl") then
      Generator["error"](("Code Generation for " .. ("AST Nodes with tag " .. (node["tag"] .. "are not yet implemented"))));
      Generator["LocalDecl"](node);
   else
      Generator["error"](("Invalid Instruction Found" .. ("near an AST Node with tag " .. node["tag"])));
   end
end
;
help_message = "\nUsage:\n    lua compiler.lua [ file_name {flags} ]\n\nUsing no file_name implies the input is stdin\n\nTo use a flag, set it to true or false. e.g.:\n\n    lua compiler.lua program.lua -le=true -ex=false\n\nYou can also just mention it, and it will set it to true. e.g.:\n\n    lua compiler.lua program.lua -ex\n\nThe available flags are:\n\n    -le or --lexer_error_msgs: default true\n\n        Shows syntax errors\n\n    -pe or --parser_error_msgs: default true\n\n        Shows parse errors\n\n    -lq or --lexer_quiet: default true\n\n        Supresses Lexer output, i.e. the Token list\n\n    -pq or --parser_quiet: default true\n\n        Supresses Parser output, i.e. the AST\n\n    -ex or --eval_expression:default false\n        Lexes, Parses and Evaluates a single expression.\n\n";
handle_flags = function(start)
   local get_handler = {};
   local make_entry = function(field, value, flag_list)
      for i = 1 , (# flag_list) , 1 do
         local flag = flag_list[i];
         get_handler[flag] = function()
            compiler_config[field] = value;
         end
;
      end
   end
;
   local create_flag = function(flag_name, fn)
      make_entry(flag_name, true, {[1]=("-" .. fn), [2]=("-" .. (fn .. "=true")), [3]=("--" .. flag_name), [4]=("--" .. (flag_name .. "=true")), });
      make_entry(flag_name, false, {[1]=("-" .. (fn .. "=false")), [2]=("--" .. (flag_name .. "=false")), });
   end
;
   get_handler["-h"] = function()
      print(help_message);
      os["exit"]();
   end
;
   get_handler["--help"] = function()
      print(help_message);
      os["exit"]();
   end
;
   get_handler["-help"] = function()
      print(help_message);
      os["exit"]();
   end
;
   create_flag("lexer_error_msgs", "le");
   create_flag("parser_error_msgs", "pe");
   create_flag("lexer_quiet", "lq");
   create_flag("parser_quiet", "pq");
   create_flag("eval_expression", "ex");
   for i = start , (# arg) , 1 do
      local handle = get_handler[arg[i]];
      if handle then
         handle();
      else
         print(("Unavailable flag: " .. arg[i]));
         print("Try using -h");
      end
   end
end
;
main = function()
   local file_name = nil;
   if ((# arg) == 0) then
      file_name = "stdin";
   elseif ((# arg) >= 1) then
      if (arg[1]["sub"](arg[1], 1, 1) == "-") then
         file_name = "stdin";
         handle_flags(1);
      else
         file_name = arg[1];
         handle_flags(2);
      end
   end
   local env = {["ceil"]=math["ceil"], ["floor"]=math["floor"], ["sin"]=math["sin"], ["cos"]=math["cos"], ["tan"]=math["tan"], ["pi"]=math["pi"], ["deg"]=math["deg"], ["rad"]=math["rad"], ["exp"]=math["exp"], ["log"]=math["log"], ["abs"]=math["abs"], ["sqrt"]=math["sqrt"], ["huge"]=math["huge"], ["maxinteger"]=math["maxinteger"], ["mininteger"]=math["mininteger"], };
   Lexer["init"](file_name);
   if (not compiler_config["lexer_quiet"]) then
      local tok = nil;
      print("\n\n--=============================\n\n");
      while true do
         tok = Lexer["get_token"]();
         Lexer["print_token"](tok);
         if (tok and (tok["tag"] == "EOF")) then
            break;
         end
      end
      print("\n--=============================\n");
      Lexer["init"](file_name);
   end
   Parser["init"]();
   local ast = nil;
   if compiler_config["eval_expression"] then
      ast = Parser["expr"]();
      if (not Parser["match"]("EOF")) then
         return nil;
      end
      print(AST["eval"](ast, env));
   else
      ast = Parser["chunk"]();
   end
   if (not compiler_config["parser_quiet"]) then
      print("\n\n--=============================\n\n");
      AST["print"](ast);
      print("\n\n--=============================\n\n");
   end
end
;
main();


--=============================


