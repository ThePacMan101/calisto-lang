--[================================================================================[
 ▄████████    ▄████████  ▄█        ▄█     ▄████████     ███      ▄██████▄
███    ███   ███    ███ ███       ███    ███    ███ ▀█████████▄ ███    ███
███    █▀    ███    ███ ███       ███▌   ███    █▀     ▀███▀▀██ ███    ███
███          ███    ███ ███       ███▌   ███            ███   ▀ ███    ███
███        ▀███████████ ███       ███▌ ▀███████████     ███     ███    ███
███    █▄    ███    ███ ███       ███           ███     ███     ███    ███
███    ███   ███    ███ ███▌    ▄ ███     ▄█    ███     ███     ███    ███
████████▀    ███    █▀  █████▄▄██ █▀    ▄████████▀     ▄████▀    ▀██████▀
                        ▀
]================================================================================]
compiler_config = {
    lexer_error_msgs = true,
    parser_error_msgs = true,
    lexer_quiet  = true,
    generator_quiet = false,
    parser_quiet  = true,
    eval_expression  = false
}

Lexer = {}

Lexer.init = function(file_name)
    if initialized then
        Lexer.pos = 1
        Lexer.line = 1
        Lexer.col = 1
        Lexer.start_pos = 1
        Lexer.start_line = 1
        Lexer.start_col = 1
        return true
    end
    initialized = true
    if file_name == "stdin" then
        Lexer.code_string = io.read("*all")
    else
        local f = io.open(file_name,"r")
        if not f then
            print("Couldn't open \""..file_name.."\"")
            os.exit(1)
            return false
        end
        Lexer.code_string = f:read("*all")
        f:close()
    end
    Lexer.pos = 1
    Lexer.line = 1
    Lexer.col = 1
    Lexer.start_pos = 1
    Lexer.start_line = 1
    Lexer.start_col = 1

    is_alpha = {}
    is_alpha["a"] = true;is_alpha["b"] = true;is_alpha["c"] = true;is_alpha["d"] = true;
    is_alpha["e"] = true;is_alpha["f"] = true;is_alpha["g"] = true;is_alpha["h"] = true;
    is_alpha["i"] = true;is_alpha["j"] = true;is_alpha["k"] = true;is_alpha["l"] = true;
    is_alpha["m"] = true;is_alpha["n"] = true;is_alpha["o"] = true;is_alpha["p"] = true;
    is_alpha["q"] = true;is_alpha["r"] = true;is_alpha["s"] = true;is_alpha["t"] = true;
    is_alpha["u"] = true;is_alpha["v"] = true;is_alpha["w"] = true;is_alpha["x"] = true;
    is_alpha["y"] = true;is_alpha["z"] = true;

    is_alpha["A"] = true;is_alpha["B"] = true;is_alpha["C"] = true;is_alpha["D"] = true;
    is_alpha["E"] = true;is_alpha["F"] = true;is_alpha["G"] = true;is_alpha["H"] = true;
    is_alpha["I"] = true;is_alpha["J"] = true;is_alpha["K"] = true;is_alpha["L"] = true;
    is_alpha["M"] = true;is_alpha["N"] = true;is_alpha["O"] = true;is_alpha["P"] = true;
    is_alpha["Q"] = true;is_alpha["R"] = true;is_alpha["S"] = true;is_alpha["T"] = true;
    is_alpha["U"] = true;is_alpha["V"] = true;is_alpha["W"] = true;is_alpha["X"] = true;
    is_alpha["Y"] = true;is_alpha["Z"] = true;

    is_digit = {}
    is_digit["0"] = true;is_digit["1"] = true;is_digit["2"] = true;is_digit["3"] = true;
    is_digit["4"] = true;is_digit["5"] = true;is_digit["6"] = true;is_digit["7"] = true;
    is_digit["8"] = true;is_digit["9"] = true;

    is_hex_alpha = {}
    is_hex_alpha["a"] = true;is_hex_alpha["A"] = true;
    is_hex_alpha["b"] = true;is_hex_alpha["B"] = true;
    is_hex_alpha["c"] = true;is_hex_alpha["C"] = true;
    is_hex_alpha["d"] = true;is_hex_alpha["D"] = true;
    is_hex_alpha["e"] = true;is_hex_alpha["E"] = true;
    is_hex_alpha["f"] = true;is_hex_alpha["F"] = true;

    is_keyword = {}
    is_keyword["and"] = true;is_keyword["break"] = true;is_keyword["do"] = true;
    is_keyword["else"] = true;is_keyword["elseif"] = true;is_keyword["end"] = true;
    is_keyword["false"] = true;is_keyword["for"] = true;is_keyword["function"] = true;
    is_keyword["global"] = true;is_keyword["goto"] = true;is_keyword["if"] = true;
    is_keyword["in"] = true;is_keyword["local"] = true;is_keyword["nil"] = true;
    is_keyword["not"] = true;is_keyword["or"] = true;is_keyword["repeat"] = true;
    is_keyword["return"] = true;is_keyword["then"] = true;is_keyword["true"] = true;
    is_keyword["until"] = true;is_keyword["while"] = true;

    return true
end

Lexer.peek = function(n)
    n = n or 0
    if Lexer.pos+n > #Lexer.code_string then
        return nil
    end
    return string.sub(Lexer.code_string , Lexer.pos+n , Lexer.pos+n )
end

Lexer.print_token = function(tok)
    if compiler_config.lexer_quiet then return end
    if not tok then
        print(Lexer.start_line,Lexer.start_col)
        return
    end
    print(Lexer.start_line,Lexer.start_col,tok.tag)
    if tok.val then
        print(tok.val)
    end
end

Lexer.next = function()
    if Lexer.peek() == "\n" then
        Lexer.line = Lexer.line+1
        Lexer.col = 1
    else
        Lexer.col = Lexer.col+1
    end
    Lexer.pos = Lexer.pos+1
end

Lexer.get_text_at_line = function(line)
    local skip_line = string.gmatch(Lexer.code_string,"[^\n]*")
    local text
    for _=1,line do
        text = skip_line()
    end
    return text
end
Lexer.error = function(err_msg)
    if not compiler_config.lexer_error_msgs then return end
    print("[SYNTAX ERROR] "..err_msg .." at line ".. Lexer.start_line .." position ".. Lexer.start_col)
    local err_line = Lexer.get_text_at_line(Lexer.start_line)
    local offset = Lexer.start_col-1

    if #err_line > 80 then
        -- Error line is too big, so we truncate
        local starting_col = Lexer.start_col - 40
        local ending_col = Lexer.start_col + 40
        local head = ""
        local tail = ""

        if starting_col <= 1 then
            starting_col = 1
        else
            head = "..."
        end

        if ending_col >= #err_line then
            ending_col = #err_line
        else
            tail = "..."
        end

        offset = #head + (Lexer.start_col - starting_col)
        err_line = head..string.sub(err_line,starting_col,ending_col)..tail
    end

    print("near "..err_line)
    io.write("     ")
    for _=1,offset do
        io.write(" ")
    end
    print("^")

    os.exit()
end

Lexer.Token = function(tag,val)
    return {tag=tag,val=val}
end

Lexer.skip_multi_line_comments = function(equals_signs)
    -- I skip everything until I find a "]", at which point I try
    -- to end the multiline comment, If I fail, I keep skipping until
    -- I find another "]" and then try again, and so goes on

    -- skip everything until you find a ]
    while Lexer.peek() ~= "]" do
        Lexer.next()
        if Lexer.peek() == nil then
            return
        end
    end
    Lexer.next() -- skip ]

    -- count how many equals signs after ]
    local closing_equals_signs = 0
    while Lexer.peek() == "=" do
        closing_equals_signs = closing_equals_signs + 1
        Lexer.next()
    end
    if (closing_equals_signs == equals_signs) and Lexer.peek() == "]" then
        Lexer.next();
    else
        Lexer.skip_multi_line_comments(equals_signs)
    end
end

Lexer.number = function(curr_char)
    local starting_pos = Lexer.pos
    -- first check for Hexadecimal number (obs: this could be a floating point still!)
    if curr_char == "0" and (Lexer.peek(1) == "x" or Lexer.peek(1) == "X") then
        Lexer.next() -- skip "0"
        Lexer.next() -- skip "x/X"
        curr_char = Lexer.peek()
        while is_digit[curr_char] or is_hex_alpha[curr_char] do
            Lexer.next()
            curr_char = Lexer.peek()
        end
        if curr_char == "." then
            Lexer.next() -- Skip "."
            curr_char = Lexer.peek()
            while is_digit[curr_char] or is_hex_alpha[curr_char] do
                Lexer.next()
                curr_char = Lexer.peek()
            end
        end

       -- there could still be a scientific notation!
        if curr_char == "p" or curr_char == "P" then
            -- if the number end with e, we expect + or - and a whole number afterwards
            -- otherwise, there is a syntax error
            Lexer.next() -- skip "p/P"
            if Lexer.peek() == "+" or Lexer.peek() == "-" then
                Lexer.next() -- skip "+/-"
            end
            curr_char = Lexer.peek()
            if not is_digit[curr_char] then
                local malformed = string.sub(Lexer.code_string,starting_pos,Lexer.pos)
                Lexer.error("Malformed number \""..malformed.."\"")
                return nil
            end
            while is_digit[curr_char] do
                Lexer.next()
                curr_char = Lexer.peek()
            end
        end
        local value = string.sub(Lexer.code_string,starting_pos,Lexer.pos-1)
        local num = tonumber(value)
        if not num then
            Lexer.error("Malformed number \""..value.."\"")
            return nil
        end
        return Lexer.Token("NUMBER",tonumber(value))
    end
    -- if we get here, its either an integral or a floating point number,
    -- we first need to read the part before "." and then try reading the rest
    while is_digit[curr_char] do -- i.e. read the part before "."
        Lexer.next()
        curr_char = Lexer.peek()
    end
    if curr_char == "." then -- read the floating point half
        Lexer.next() -- skip "."
        curr_char = Lexer.peek()
        while is_digit[curr_char] do -- i.e. read the part after "."
            Lexer.next()
            curr_char = Lexer.peek()
        end
    end
    -- there could still be a scientific notation!
    if curr_char == "e" or curr_char == "E" then
        -- if the number end with e, we expect + or - and a whole number afterwards
        -- otherwise, there is a syntax error
        Lexer.next() -- skip "e/E"
        if Lexer.peek() == "+" or Lexer.peek() == "-" then
            Lexer.next() -- skip "+/-"
        end
        curr_char = Lexer.peek()
        if not is_digit[curr_char] then
            local malformed = string.sub(Lexer.code_string,starting_pos,Lexer.pos)
            Lexer.error("Malformed number \""..malformed.."\"")
            return nil
        end
        while is_digit[curr_char] do
            Lexer.next()
            curr_char = Lexer.peek()
        end
    end
    local value = string.sub(Lexer.code_string,starting_pos,Lexer.pos-1)
    return Lexer.Token("NUMBER",tonumber(value))
end

Lexer.get_token = function()
    Lexer.start_col = Lexer.col
    Lexer.start_line = Lexer.line
    Lexer.start_pos = Lexer.pos
    -- consume chars until I have a full token and return that
    -- while at it, update pos, col and line.

    local curr_char = Lexer.peek()
    -- EOF
    if curr_char == nil then
        return Lexer.Token("EOF")
    -- +
    elseif curr_char == "+" then
        Lexer.next()
        return Lexer.Token("+")
    -- *
    elseif curr_char == "*" then
        Lexer.next()
        return Lexer.Token("*")
    -- %
    elseif curr_char == "%" then
        Lexer.next()
        return Lexer.Token("%")
    -- ^
    elseif curr_char == "^" then
        Lexer.next()
        return Lexer.Token("^")
    -- #
    elseif curr_char == "#" then
        Lexer.next()
        return Lexer.Token("#")
    -- &
    elseif curr_char == "&" then
        Lexer.next()
        return Lexer.Token("&")
    -- |
    elseif curr_char == "|" then
        Lexer.next()
        return Lexer.Token("|")
    -- (
    elseif curr_char == "(" then
        Lexer.next()
        return Lexer.Token("(")
    -- )
    elseif curr_char == ")" then
        Lexer.next()
        return Lexer.Token(")")
    -- {
    elseif curr_char == "{" then
        Lexer.next()
        return Lexer.Token("{")
    -- }
    elseif curr_char == "}" then
        Lexer.next()
        return Lexer.Token("}")
    -- ]
    elseif curr_char == "]" then
        Lexer.next()
        return Lexer.Token("]")
    -- ;
    elseif curr_char == ";" then
        Lexer.next()
        return Lexer.Token(";")
    -- ,
    elseif curr_char == "," then
        Lexer.next()
        return Lexer.Token(",")

    -- : , ::
    elseif curr_char == ":" then
        Lexer.next()
        if Lexer.peek() == ":" then
            Lexer.next()
            return Lexer.Token("::")
        else
            return Lexer.Token(":")
        end

    -- / , //
    elseif curr_char == "/" then
        Lexer.next()
        if Lexer.peek() == "/" then
            Lexer.next()
            return Lexer.Token("//")
        else
            return Lexer.Token("/")
        end

    -- ~ , ~=
    elseif curr_char == "~" then
        Lexer.next()
        if Lexer.peek() == "=" then
            Lexer.next()
            return Lexer.Token("~=")
        else
            return Lexer.Token("~")
        end

    -- = , ==
    elseif curr_char == "=" then
        Lexer.next()
        if Lexer.peek() == "=" then
            Lexer.next()
            return Lexer.Token("==")
        else
            return Lexer.Token("=")
        end

    -- < , <<, <=
    elseif curr_char == "<" then
        Lexer.next()
        curr_char = Lexer.peek()
        if curr_char == "<" then
            Lexer.next()
            return Lexer.Token("<<")
        elseif curr_char == "=" then
            Lexer.next()
            return Lexer.Token("<=")
        else
            return Lexer.Token("<")
        end

    -- > , >>, >=
    elseif curr_char == ">" then
        Lexer.next()
        curr_char = Lexer.peek()
        if curr_char == ">" then
            Lexer.next()
            return Lexer.Token(">>")
        elseif curr_char == "=" then
            Lexer.next()
            return Lexer.Token(">=")
        else
            return Lexer.Token(">")
        end

    -- . , .. , ... , floating point numbers starting with "."
    elseif curr_char == "." then
        if is_digit[Lexer.peek(1)] then
            return Lexer.number(curr_char)
        end
        Lexer.next()
        curr_char = Lexer.peek()
        if curr_char == "." then
            Lexer.next()
            if Lexer.peek() == "." then
                Lexer.next()
                return Lexer.Token("...")
            else
                return Lexer.Token("..")
            end
        else
            return Lexer.Token(".")
        end

    -- invisible characters
    elseif curr_char == " "
        or curr_char == "\t"
        or curr_char == "\r"
        or curr_char == "\n" then
        Lexer.next()
        curr_char = Lexer.peek()
        while curr_char == " " or
              curr_char == "\t" or
              curr_char == "\r" or
              curr_char == "\n" do
            Lexer.next()
            curr_char = Lexer.peek()
        end

        return Lexer.get_token()

    -- minus (-) , single line comments , multi line comments
    elseif curr_char == "-" then
        Lexer.next()
        if Lexer.peek() == "-" then
            Lexer.next()
            if Lexer.peek() == "[" then
                Lexer.next()
                local equals_signs = 0
                while Lexer.peek() == "=" do
                    equals_signs = equals_signs + 1
                    Lexer.next()
                end
                if Lexer.peek() == "[" then -- I'm at a multi line comment
                    Lexer.skip_multi_line_comments(equals_signs)
                    return Lexer.get_token()
                end
            end
            while Lexer.peek() ~= "\n" and Lexer.peek() ~= nil do
                Lexer.next()
            end
            Lexer.next()
            return Lexer.get_token()
        else
            return Lexer.Token("-")
        end

    -- identifiers and keywords
    elseif is_alpha[curr_char] or curr_char == "_" then
        local starting_pos = Lexer.pos
        curr_char = Lexer.peek()
        while is_alpha[curr_char] or curr_char == "_" or is_digit[curr_char] do
            Lexer.next()
            curr_char = Lexer.peek()
        end
        local value = string.sub(Lexer.code_string,starting_pos,Lexer.pos-1)
        if is_keyword[value] then -- value is a keyword!
            return Lexer.Token(value)
        end
        return Lexer.Token("NAME",value)

    -- simple strings
    elseif curr_char == "\"" or curr_char == "\'" then
        local opening_quote = curr_char -- we store this so we can close correctly
        Lexer.next() -- skip " or '
        local value = ""
        local starting_pos = Lexer.pos
        while true do
            curr_char = Lexer.peek()
            -- unterminated string error
            if curr_char == nil or curr_char == "\n" then
                Lexer.error("Unterminated string")
                Lexer.next() -- skip current character to keep consistency for next token
                -- current string is invalid anyway
                return nil
            -- writing a special character
            elseif curr_char == "\\" then
                value = value .. string.sub(Lexer.code_string,starting_pos,Lexer.pos-1)
                Lexer.next() -- skip \
                curr_char = Lexer.peek()
                if curr_char == "n" then
                    value = value .. "\n"
                elseif curr_char == "t" then
                    value = value .. "\t"
                elseif curr_char == "r" then
                    value = value .. "\r"
                elseif curr_char == "a" then
                    value = value .. "\a"
                elseif curr_char == "b" then
                    value = value .. "\b"
                elseif curr_char == "f" then
                    value = value .. "\f"
                elseif curr_char == "v" then
                    value = value .. "\v"
                elseif curr_char == "\\" then
                    value = value .. "\\"
                elseif curr_char == "\"" then
                    value = value .. "\""
                elseif curr_char == "\'" then
                    value = value .. "\'"
                else
                    Lexer.error("Unknown espace sequence \"\\"..curr_char.."\" in string")
                    Lexer.next() -- skip unknown escape sequence to keep consistency for next token
                    return nil
                end
                starting_pos = Lexer.pos+1
                -- finish string
            elseif curr_char == opening_quote then
                value = value .. string.sub(Lexer.code_string,starting_pos,Lexer.pos-1)
                Lexer.next()
                return Lexer.Token("STRING",value)
            end

            Lexer.next()
        end
    -- [ , multi line strings
    elseif curr_char == "[" then
        local equals_signs = 0
        local closing_equals_signs = 0
        Lexer.next()
        curr_char = Lexer.peek()
        local next_char = curr_char
        while next_char == "=" do
            equals_signs = equals_signs + 1
            next_char = Lexer.peek(equals_signs)
        end
        if next_char == "[" then
            -- If after jumping 0 or more "=" I see
            -- another "[", I'm at a multiline string
            for _=1,equals_signs do
                Lexer.next() -- skip every "="
            end
            Lexer.next() -- skip "["
            -- if the multiline string starts
            -- with a linebreak it doesn't belong
            -- in the string
            if Lexer.peek() == "\n" then
                Lexer.next()
            end
            local starting_pos = Lexer.pos
            while true do
                curr_char = Lexer.peek()
                local ending_pos = Lexer.pos-1
                if not curr_char then
                    Lexer.error("Unterminated string")
                    return nil
                elseif curr_char == "]" then
                    Lexer.next() -- skip "]"
                    curr_char = Lexer.peek()
                    next_char = curr_char
                    while next_char == "=" do
                        closing_equals_signs = closing_equals_signs + 1
                        next_char = Lexer.peek(closing_equals_signs)
                    end
                    if closing_equals_signs == equals_signs
                    and next_char == "]" then
                        local value = string.sub(Lexer.code_string,starting_pos,ending_pos)
                        for _=1,equals_signs do
                            Lexer.next() -- skip "="
                        end
                        Lexer.next() -- skip "]"
                        return Lexer.Token("STRING",value)
                    else
                        closing_equals_signs = 0
                        Lexer.next()
                    end
                else
                    Lexer.next()
                end
            end

        else
            return Lexer.Token("[")
        end

    -- other numbers (also see numbers starting with ".")
    elseif is_digit[curr_char] then
        return Lexer.number(curr_char)
    else
        Lexer.error("Unknown token \"".. Lexer.peek().."\"")
        Lexer.synchronize() -- skip until you find something not weird
        return nil
    end
end

AST = {}

-- AST constructors

-- Expressions
AST.NameExpr = function(name)
    -- name : string
    return {tag="NameExpr",
    name=name}
end
AST.NilExpr = function()
    return {tag="NilExpr"}
end
AST.TrueExpr = function()
    return {tag="TrueExpr"}
end
AST.FalseExpr = function()
    return {tag="FalseExpr"}
end
AST.NumberExpr = function(number)
    -- number : number
    return {tag="NumberExpr",
    number=number}
end
AST.StringExpr = function(str)
    -- str : string
    return {tag="StringExpr",
    str=str}
end
AST.TableConsExpr = function(keyvalues)
    -- keyvalues = {{key=key,val=val}}
    -- key : expr
    -- val : expr
    return {tag="TableConsExpr",
    keyvalues=keyvalues}
end
AST.TableIndexExpr = function(table,index)
    -- table : expr
    -- index : expr
    return {tag="TableIndexExpr",
    table=table,index=index}
end
AST.BinExpr = function(op,e1,e2)
    -- op in {+,-,*,/,//,^,%,&,~,|,>>,<<,..,<,<=,>,>=,==,~=,and,or}
    -- e1 : expr
    -- e2 : expr
    return {tag="BinExpr",
    op=op,e1=e1,e2=e2}
end
AST.UnaryExpr = function(op,e)
    -- op in {-,not,#,~}
    -- e : expr
    return {tag="UnaryExpr",
    op=op,e=e}
end
AST.LambdaExpr = function(params,body)
    -- params : {string}
    -- body : {stmt}
    return {tag="LambdaExpr",
    params=params,body=body}
end
AST.FuncCallExpr = function(func,args)
    -- func : expr
    -- args = {expr}
    return {tag="FuncCallExpr",
    func=func,args=args}
end

-- Statements
AST.FuncCallStmt = function(func,args)
    -- func : expr
    -- args : {expr}
    return {tag="FuncCallStmt",
    func=func,args=args}
end
AST.AttributionStmt = function(target,value)
    -- target : expr
    -- value : expr
    return {tag="AttributionStmt",
    target=target,value=value}
end
AST.BreakStmt = function()
    return {tag="BreakStmt"}
end
AST.WhileStmt = function(condition,block)
    -- condition : expr
    -- block : {stmt}
    return {tag="WhileStmt",
    condition=condition,block=block}
end
AST.IfStmt = function(condition,then_branch,else_branch)
    -- condition : expr
    -- then_branch : {stmt}
    -- else_branch : {stmt}
    return {tag="IfStmt",
    condition=condition,then_branch=then_branch,else_branch=else_branch}
end
AST.LocalStmt = function(name,value,remainder)
    -- name : string
    -- value : expr
    -- remainder : {stmt}
    return {tag="LocalStmt",
    name=name,value=value,remainder=remainder}
end
AST.ReturnStmt = function(value)
    -- value : expr
    return {tag="ReturnStmt",
    value=value}
end
AST.BlockStmt = function(stmts)
    -- stmts : {stmt} untagged
    stmts.tag="BlockStmt"
    return stmts
end
AST.ForStmt = function(idx,fst,lst,inc,block)
    -- idx : string
    -- fst : expr
    -- lst : expr
    -- inc : expr
    -- block : {stmt}
    return {tag="ForStmt",
    idx=idx,fst=fst,lst=lst,inc=inc,block=block}
end
AST.Chunk = function(block)
    block.tag = "Chunk"
    return block
end

escape_string = function(str)
    local new_str = {}
    for i = 1,#str do
        local char = string.sub(str,i,i)
        if     char == "\n" then
            new_str[i] = "\\n"
        elseif char == "\r" then
            new_str[i] = "\\r"
        elseif char == "\t" then
            new_str[i] = "\\t"
        elseif char == "\v" then
            new_str[i] = "\\v"
        elseif char == "\b" then
            new_str[i] = "\\b"
        elseif char == "\a" then
            new_str[i] = "\\a"
        elseif char == "\f" then
            new_str[i] = "\\f"
        elseif char == "\'" then
            new_str[i] = "\\\'"
        elseif char == "\"" then
            new_str[i] = "\\\""
        elseif char == "\\" then
            new_str[i] = "\\\\"
        else
            new_str[i] = char
        end
    end
    return table.concat(new_str)
end

AST.print = function(ast,identation)
    identation = identation or 0


    local function ident(n)
        for _=1,n do
            io.write(" ")
        end
    end

    if ast == nil then
        io.write("--[ERROR]: Invalid ast node is nil\n")
    elseif ast.tag == nil then
        io.write("--[ERROR]: Trying to show an untagged ast node\n")
    elseif ast.tag == "NameExpr" then
        io.write(ast.name)
    elseif ast.tag == "NilExpr" then
        io.write("nil")
    elseif ast.tag == "TrueExpr" then
        io.write("true")
    elseif ast.tag == "FalseExpr" then
        io.write("false")
    elseif ast.tag == "NumberExpr" then
        io.write(ast.number)
    elseif ast.tag == "StringExpr" then
        io.write("\""..escape_string(ast.str).."\"")
    elseif ast.tag == "TableConsExpr" then
        io.write("{")
        for i = 1,#ast.keyvalues do
            local key = ast.keyvalues[i].key
            local val = ast.keyvalues[i].val
            io.write("[")
            AST.print(key,identation)
            io.write("]=")
            AST.print(val,identation)
            io.write(", ")
        end
        io.write("}")
    elseif ast.tag == "TableIndexExpr" then
        io.write("(")
        AST.print(ast.table,identation)
        io.write(")")
        io.write("[")
        AST.print(ast.index,identation)
        io.write("]")
    elseif ast.tag == "BinExpr" then
        io.write("(")
        AST.print(ast.e1,identation)
        io.write(" "..ast.op.." ")
        AST.print(ast.e2,identation)
        io.write(")")
    elseif ast.tag == "UnaryExpr" then
        io.write("(")
        io.write(ast.op.." ")
        AST.print(ast.e,identation)
        io.write(")")
    elseif ast.tag == "LambdaExpr" then
        io.write("(function(")
        if #ast.params == 0 then
            io.write(")\n")
        else
            io.write(ast.params[1])
            for i=2,#ast.params do
                io.write(", "..ast.params[i])
            end
            io.write(")\n")
        end
        for i=1,#ast.body do
            AST.print(ast.body[i],identation+3)
        end
        ident(identation)
        io.write("end)\n")
    elseif ast.tag == "FuncCallExpr" then
        -- as calisto just suports 1 return value for functions
        -- maybe we should wrap functioncalls around a parenthesis
        -- to discard other return values beyond the first
        -- io.write("(")
        io.write("(")
        AST.print(ast.func,identation)
        io.write(")")
        if #ast.args == 0 then
            io.write("()")
        else
            io.write("(")
            AST.print(ast.args[1],identation)
            for i=2,#ast.args do
                io.write(", ")
                AST.print(ast.args[i],identation)
            end
            io.write(")")
        end
        -- io.write(")")
    elseif ast.tag == "FuncCallStmt" then
        ident(identation)
        io.write("(")
        AST.print(ast.func,identation)
        io.write(")")
        if #ast.args == 0 then
            io.write("();\n")
        else
            io.write("(")
            AST.print(ast.args[1],identation)
            for i=2,#ast.args do
                io.write(", ")
                AST.print(ast.args[i],identation)
            end
            io.write(")")
            io.write(";\n")
        end
    elseif ast.tag == "AttributionStmt" then
        ident(identation)
        AST.print(ast.target,identation)
        io.write(" = ")
        AST.print(ast.value,identation)
        io.write(";\n")
    elseif ast.tag == "BreakStmt" then
        ident(identation)
        io.write("break")
        io.write(";\n")
    elseif ast.tag == "WhileStmt" then
        ident(identation)
        io.write("while ")
        AST.print(ast.condition,identation)
        io.write(" do\n")
        for i=1,#ast.block do
            AST.print(ast.block[i],identation+3)
        end
        ident(identation)
        io.write("end\n")
    elseif ast.tag == "IfStmt" then
        ident(identation)
        io.write("if ")
        AST.print(ast.condition)
        io.write(" then\n")
        for i=1,#ast.then_branch do
            AST.print(ast.then_branch[i],identation+3)
        end
        local node = ast
        while #node.else_branch ~=0 do
            if #node.else_branch == 1 and node.else_branch[1].tag == "IfStmt" then
                node = node.else_branch[1]
                ident(identation)
                io.write("elseif ")
                AST.print(node.condition,identation)
                io.write(" then\n")
                for i=1,#node.then_branch do
                    AST.print(node.then_branch[i],identation+3)
                end
            else
                ident(identation)
                io.write("else\n")
                for i=1,#node.else_branch do
                    AST.print(node.else_branch[i],identation+3)
                end
                break
            end
        end
        ident(identation)
        io.write("end\n")
    elseif ast.tag == "LocalStmt"  then
        ident(identation)
        io.write("local "..ast.name.." = ")
        AST.print(ast.value,identation)
        io.write(";\n")
        for i=1,#ast.remainder do
            AST.print(ast.remainder[i],identation)
        end
    elseif ast.tag == "ReturnStmt" then
        ident(identation)
        io.write("return ")
        AST.print(ast.value,identation)
        io.write(";\n")
    elseif ast.tag == "BlockStmt" then
        ident(identation)
        io.write("do\n")
        for i=1,#ast do
            AST.print(ast[i],identation+3)
        end
        ident(identation)
        io.write("end\n")
    elseif ast.tag == "ForStmt" then
        ident(identation)
        io.write("for "..ast.idx.." = ")
        AST.print(ast.fst)
        io.write(" , ")
        AST.print(ast.lst)
        io.write(" , ")
        AST.print(ast.inc)
        io.write(" do\n")
        for i=1,#ast.block do
            AST.print(ast.block[i],identation+3)
        end
        ident(identation)
        io.write("end\n")
    elseif ast.tag == "Chunk" then
        for i=1,#ast do
            AST.print(ast[i],0)
        end
    else
        io.write("-- [ERROR]: Unhandled AST node with tag"..ast.tag.."\n")
    end
end

-- Parser = {curr_tok,next_tok,line,col}
Parser = {}

Parser.init = function()
    Parser.had_errors = false
    Parser.line = Lexer.start_line
    Parser.col = Lexer.start_col
    Parser.curr_tok = Lexer.get_token() or Lexer.Token("Error")
    Parser.next_line = Lexer.start_line
    Parser.next_col = Lexer.start_col
    Parser.next_tok = Lexer.get_token() or Lexer.Token("Error")
    Parser.loop_count = 0
end

Parser.nicefy_expected = function(tag)
    local nice_message = "a \""..tag.."\""
    if tag == "NAME" then
        nice_message = "a identifier"
    elseif tag == "STRING" then
        nice_message = "a string"
    elseif tag == "NUMBER" then
        nice_message = "a number"
    elseif tag == "EOF" then
        nice_message = "to reach the end of file"
    end
    return nice_message
end
Parser.nicefy_received = function(tok)
    local nice_message = "got a \""..tok.tag.."\""
    if tok.tag == "NAME" then
        nice_message = "got a identifier \""..tok.val.."\""
    elseif tok.tag == "STRING" then
        local val = tok.val
        if #val > 30 then
            val = string.sub(val,1,25).."[...]"
        end
        nice_message = "got the string \""..val.."\""
    elseif tok.tag == "NUMBER" then
        nice_message = "got the number \""..tok.val.."\""
    elseif tok.tag == "EOF" then
        nice_message = "reached the end of file"
    elseif tok.tag == "Error" then
        nice_message = "got a syntax error"
    end
    return nice_message
end
Parser.error = function(err_msg)
    Parser.had_errors = true
    if not compiler_config.parser_error_msgs then
        return
    end
    local line = Parser.line
    local col = Parser.col

    print("[PARSER ERROR] "..err_msg .." at line ".. line .." position ".. col)
    local err_line = Lexer.get_text_at_line(line)
    local offset = col-1
    if #err_line > 80 then
        -- Error line is too big, so we truncate
        local starting_col = col - 40
        local ending_col = col + 40
        local head = ""
        local tail = ""

        if starting_col <= 1 then
            starting_col = 1
        else
            head = "..."
        end

        if ending_col >= #err_line then
            ending_col = #err_line
        else
            tail = "..."
        end

        offset = #head + (col - starting_col)
        err_line = head..string.sub(err_line,starting_col,ending_col)..tail
    end

    print("near "..err_line)
    io.write("     ")
    for _=1,offset do
        io.write(" ")
    end
    print("^")
    os.exit()
end

Parser.peek = function(tag)
    return tag == Parser.curr_tok.tag
end

Parser.peek_next = function(tag)
    return tag == Parser.next_tok.tag
end

Parser.advance = function()
    Parser.curr_tok  = Parser.next_tok
    Parser.line = Parser.next_line
    Parser.col = Parser.next_col
    Parser.next_line = Lexer.start_line
    Parser.next_col = Lexer.start_col
    Parser.next_tok  = Lexer.get_token() or Lexer.Token("Error")
end
Parser.match = function(tag)
    if Parser.peek(tag) then
        Parser.advance()
        return true
    else
        local nice_tag = Parser.nicefy_expected(tag)
        local nice_err = Parser.nicefy_received(Parser.curr_tok)
        Parser.error("Expected "..nice_tag..", but "..nice_err.." instead",1)
        return false
    end
end

Parser.expr12 = function()
    local e1 = Parser.simpleexpr()
    if Parser.peek("^") then
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr11()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr11 = function()
    if Parser.peek("-")
    or Parser.peek("not")
    or Parser.peek("#")
    or Parser.peek("~") then
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e = Parser.expr11()
        return AST.UnaryExpr(op,e)
    end
    return Parser.expr12()
end

Parser.expr10 = function()
    local e1 = Parser.expr11()
    while Parser.peek("*")
    or    Parser.peek("/")
    or    Parser.peek("//")
    or    Parser.peek("%") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr11()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr9 = function()
    local e1 = Parser.expr10()
    while Parser.peek("+")
    or    Parser.peek("-") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr10()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1

end

Parser.expr8 = function()
    local e1 = Parser.expr9()
    if Parser.peek("..") then
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr8()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr7 = function()
    local e1 = Parser.expr8()
    while Parser.peek("<<")
    or    Parser.peek(">>") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr8()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr6 = function()
    local e1 = Parser.expr7()
    while Parser.peek("&") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr7()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr5 = function()
    local e1 = Parser.expr6()
    while Parser.peek("~") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr6()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr4 = function()
    local e1 = Parser.expr5()
    while Parser.peek("|") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr5()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr3 = function()
    local e1 = Parser.expr4()
    while Parser.peek(">")
    or    Parser.peek(">=")
    or    Parser.peek("<")
    or    Parser.peek("<=")
    or    Parser.peek("==")
    or    Parser.peek("~=") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr4()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr2 = function()
    local e1 = Parser.expr3()
    while Parser.peek("and") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr3()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr1 = function()
    local e1 = Parser.expr2()
    while Parser.peek("or") do
        local op = Parser.curr_tok.tag
        Parser.advance()
        local e2 = Parser.expr2()
        e1 = AST.BinExpr(op,e1,e2)
    end
    return e1
end

Parser.expr = function()
    return Parser.expr1()
end

Parser.keyvalue = function(next_index)
    -- Name `=` exp
    local key
    local val
    if Parser.peek("NAME") and Parser.peek_next("=") then
        key = AST.StringExpr(Parser.curr_tok.val)
        Parser.advance() -- Skip "NAME"
        Parser.advance() -- Skip "="
        val = Parser.expr()
    -- `[` exp `]` `=` exp
    elseif Parser.peek("[") then
        Parser.advance() -- Skip "["
        key = Parser.expr()
        Parser.match("]")
        Parser.match("=")
        val = Parser.expr()
    -- expr
    elseif Parser.peek("nil") or Parser.peek("false")
    or     Parser.peek("true") or Parser.peek("NUMBER")
    or     Parser.peek("not") or Parser.peek("-")
    or     Parser.peek("#") or Parser.peek("~")
    or     Parser.peek("STRING") or Parser.peek("...")
    or     Parser.peek("function") or Parser.peek("NAME")
    or     Parser.peek("(") or Parser.peek("{") then
        key = AST.NumberExpr(next_index.val)
        next_index.val = next_index.val + 1
        val = Parser.expr()
    else
        return Parser.error("Invalid table field inside constructor")
    end
    return {key=key,val=val}
end

Parser.keyvalues = function()
    local next_index = {val=1}
    local keyvalues = {Parser.keyvalue(next_index)}
    while Parser.peek(",") or Parser.peek(";") do
        Parser.advance()
        if Parser.peek("}") then
            break
        end
        keyvalues[#keyvalues+1] = Parser.keyvalue(next_index)
    end
    return keyvalues
end

Parser.exprs = function()
    local exprs = {}
    exprs[1] = Parser.expr()
    while Parser.peek(",") do
        Parser.advance()
        exprs[#exprs+1] = Parser.expr()
    end

    return exprs
end

Parser.primaryexpr = function()
    -- name or (expr)
    if Parser.peek("(") then
        Parser.advance()
        local expr = Parser.expr()
        Parser.match(")")
        return expr
    elseif Parser.peek("NAME") then
        local expr = AST.NameExpr(Parser.curr_tok.val)
        Parser.advance()
        return expr
    end

    return Parser.error("Expected a name or parenthesized expression, but "..
    Parser.nicefy_received(Parser.curr_tok).." instead")
end

Parser.args = function()
    if Parser.peek("(") then
        Parser.advance() -- skip "("
        if Parser.peek(")") then
            Parser.advance()
            return {}
        end
        local args = Parser.exprs()
        Parser.match(")")
        return args
    elseif Parser.peek("{") then
        Parser.advance() -- skip "{"

        local keyvalues
        if Parser.peek("}") then
            keyvalues = {}
        else
            keyvalues = Parser.keyvalues()
        end
        Parser.match("}")
        return {AST.TableConsExpr(keyvalues)}
    elseif Parser.peek("STRING") then
        local val = Parser.curr_tok.val
        Parser.advance()
        return {AST.StringExpr(val)}
    else
        return Parser.error(
        "Expected arguments for a function or method, "..
        "but "..Parser.nicefy_received(Parser.curr_tok).." instead",1)
    end
end

Parser.suffixedexpr = function()
    -- primary that could be succeded by [idx] (expr) .field or :
    local expr = Parser.primaryexpr()

    while Parser.peek("[")
    or Parser.peek(".")
    or Parser.peek(":")
    or Parser.peek("(")
    or Parser.peek("STRING")
    or Parser.peek("{") do
        if Parser.peek("[") then
            Parser.advance()
            local index = Parser.expr()
            Parser.match("]")
            expr = AST.TableIndexExpr(expr,index)
        elseif Parser.peek("(") or Parser.peek("STRING") or Parser.peek("{") then

            local args = Parser.args()
            expr = AST.FuncCallExpr(expr,args)

        elseif Parser.peek(":") then
            Parser.advance()
            local method_name
            if Parser.peek("NAME") then
                method_name = Parser.curr_tok.val
            end
            Parser.match("NAME")
            local caller = AST.TableIndexExpr(expr,AST.StringExpr(method_name))
            Parser.match("(")
            local args = {}
            if not Parser.peek(")") then
                args = Parser.exprs()
            end
            Parser.match(")")
            local new_args = {expr}
            for i=1,#args do
                new_args[1+i] = args[i]
            end
            expr = AST.FuncCallExpr(caller,new_args)
        elseif Parser.peek(".") then
            Parser.advance()
            local field
            if Parser.peek("NAME") then
                field = Parser.curr_tok.val
            end
            Parser.match("NAME")
            expr = AST.TableIndexExpr(expr,AST.StringExpr(field))
        end
    end

    return expr
end

Parser.simpleexpr = function()
    -- literals, functioncalls ,tablecons, lambdas, suffixedexprs, etc
    if Parser.peek("nil") then
        Parser.advance()
        return AST.NilExpr()
    elseif Parser.peek("false") then
        Parser.advance()
        return AST.FalseExpr()
    elseif Parser.peek("true") then
        Parser.advance()
        return AST.TrueExpr()
    elseif Parser.peek("NUMBER") then
        local val = Parser.curr_tok.val
        Parser.advance()
        return AST.NumberExpr(val)
    elseif Parser.peek("STRING") then
        local val = Parser.curr_tok.val
        Parser.advance()
        return AST.StringExpr(val)
    elseif Parser.peek("function") then
        Parser.advance() -- Skip "function"
        return Parser.funcbody()
    elseif Parser.peek("NAME") or Parser.peek("(") then
        return Parser.suffixedexpr()
    elseif Parser.peek("{") then
        Parser.advance() -- skip "{"
        if Parser.peek("}") then
            Parser.advance()
            return AST.TableConsExpr({})
        end
        local keyvalues
        if Parser.peek("}") then
            keyvalues = {}
        else
            keyvalues = Parser.keyvalues()
        end
        Parser.match("}")
        return AST.TableConsExpr(keyvalues)
    else
        return Parser.error(
            "Expected an expression, but "
            ..Parser.nicefy_received(Parser.curr_tok).." instead",1)
    end
end

Parser.funcname = function()
    --- only name { . name}
    local identifier
    if not Parser.peek("NAME") then
        return Parser.error("Expected a function identifier, but "..
        Parser.nicefy_received(Parser.curr_tok).." instead")
    end
    identifier = AST.NameExpr(Parser.curr_tok.val)
    Parser.advance()
    while Parser.peek(".") do
        Parser.advance()
        if Parser.peek("NAME") then
            local idx = AST.StringExpr(Parser.curr_tok.val)
            Parser.advance()
            identifier = AST.TableIndexExpr(identifier,idx)
        else
            return Parser.error("Expected a name after '.', but "..
            Parser.nicefy_received(Parser.curr_tok)..
            " instead")
        end
    end
    return identifier
end

Parser.funcbody = function()
    Parser.match("(")
    local params = {}
    if not Parser.peek(")") then
        if Parser.peek("NAME") then
            params[#params+1] = Parser.curr_tok.val
        end
        Parser.match("NAME")
        while Parser.peek(",") do
            Parser.advance()
            if Parser.peek("NAME") then
                params[#params+1] = Parser.curr_tok.val
            end
            Parser.match("NAME")
        end
    end
    Parser.match(")")
    local old_loop_count = Parser.loop_count
    Parser.loop_count = 0
    local body = Parser.block()
    Parser.loop_count = old_loop_count
    Parser.match("end")
    return AST.LambdaExpr(params,body)
end

Parser.elsestmt = function()
    Parser.match("else")
    return Parser.block()
end

Parser.elseifstmt = function()
    if Parser.peek("else") then
        return Parser.elsestmt()
    end
    Parser.match("elseif")
    local condition = Parser.expr()
    Parser.match("then")
    local then_branch = Parser.block()
    local else_branch = {}
    if Parser.peek("elseif") then
        else_branch = Parser.elseifstmt()
    elseif Parser.peek("else") then
        else_branch = Parser.elsestmt()
    end
    return AST.BlockStmt({AST.IfStmt(condition,then_branch,else_branch)})
end

Parser.ifstmt = function()
    Parser.match("if")
    local condition = Parser.expr()
    Parser.match("then")
    local then_branch = Parser.block()
    local else_branch = {}
    if Parser.peek("elseif") or Parser.peek("else") then
        else_branch = Parser.elseifstmt()
    end
    Parser.match("end")
    return AST.IfStmt(condition,then_branch,else_branch)
end

Parser.stmt = function()
    if     Parser.peek("break") then
        Parser.advance()
        if Parser.loop_count == 0 then
            return Parser.error("Caught a break statement outside of a loop")
        end
        return AST.BreakStmt()
    elseif Parser.peek("do") then
        Parser.advance() -- Skip "do"
        local block = Parser.block()
        Parser.match("end")
        return block
    elseif Parser.peek("while") then
        Parser.advance() -- Skip "while"
        local condition = Parser.expr()
        Parser.match("do")
        Parser.loop_count = Parser.loop_count+1
        local body = Parser.block()
        Parser.loop_count = Parser.loop_count-1
        Parser.match("end")
        return AST.WhileStmt(condition,body)
    elseif Parser.peek("if") then
        return Parser.ifstmt()
    elseif Parser.peek("for") then
        Parser.advance() -- Skip "for"
        if Parser.peek("NAME") and Parser.peek_next("=") then
            local idx_name = Parser.curr_tok.val
            Parser.advance() -- Skip "NAME"
            Parser.advance() -- Skip "="
            local fst = Parser.expr()
            Parser.match(",")
            local lst = Parser.expr()
            local inc = AST.NumberExpr(1)
            if Parser.peek(",") then
                Parser.advance() -- Skip ","
                inc = Parser.expr()
            end
            Parser.match("do")
            Parser.loop_count = Parser.loop_count + 1
            local block = Parser.block()
            Parser.loop_count = Parser.loop_count - 1
            Parser.match("end")

            return AST.ForStmt(idx_name,fst,lst,inc,block)
        else
            return Parser.error("Invalid for loop iterator")
        end
    elseif Parser.peek("function") then
        -- tranlates:
        -- function foo() body end
        -- to:
        -- foo = function() body end

        Parser.advance() -- Skip "function"

        local identifier_expr = Parser.funcname()

        local lambda_expr = Parser.funcbody()

        return AST.AttributionStmt(identifier_expr,lambda_expr)
    elseif Parser.peek("local") then
        Parser.advance() -- Skip "local"
        if Parser.peek("function") then
            Parser.advance() -- Skip "function"
            local identifier
            if Parser.peek("NAME") then
                identifier = AST.NameExpr(Parser.curr_tok.val)
            end
            Parser.match("NAME")
            local lambda_expr = Parser.funcbody()
            -- translates:
            -- local function foo() body end
            -- to:
            -- local foo; foo = function() body end

            -- the local function foo is in scope for all of remainder
            local remainder = Parser.block()

            -- but consider the following snippet:
            -- local function foo() body end
            -- |  x = x + foo()
            -- |- z = 10

            -- It should look like:

            -- local foo
            -- |  foo = function() body end
            -- |  x = x + foo()
            -- |- z = 10

            -- So I need to insert the foo attribution statement at
            -- the start of the new remainder

            local new_remainder = {AST.AttributionStmt(identifier,lambda_expr)}
            for i=1,#remainder do
                new_remainder[1+i] = remainder[i]
            end

            local local_foo_stmt = AST.LocalStmt(
            identifier.name, AST.NilExpr(),
            AST.BlockStmt(new_remainder))

            return local_foo_stmt
        elseif Parser.peek("NAME") then
            local identifier = Parser.curr_tok.val
            Parser.advance()
            local value = AST.NilExpr()

            if Parser.peek("=") then
                Parser.advance()
                value = Parser.expr()
            end

            local remainder = Parser.block()

            return AST.LocalStmt(identifier,value,remainder)
        else
            return Parser.error(
                "Expected a variable or a function declaration"..
                " after \"local\", but "
                ..Parser.nicefy_received(Parser.curr_tok).." instead")
        end
    elseif Parser.peek("NAME") or Parser.peek("(") then
        -- If while parsing a statement, I enconunter a identifier
        -- or an opening parenthesis, that could only mean one of three
        -- things: 1. A function call, 2. An attribution statement, 3. A parse error
        -- A strategy to parse this correctly is to parse a expression, then
        -- We check the next token, If the next token is a "=", it means
        -- the expression must evaluate to something attributable, that is, a variable name
        -- or a table field access. If it's neither, that's an error. In case the next token
        -- is not a "=", then the expression must be a function/method call, othewise it's a parser
        -- error. In any other cases, it's a parser error.
        local identifier = Parser.suffixedexpr()
        if identifier.tag == "FuncCallExpr" then
            return AST.FuncCallStmt(identifier.func,identifier.args)
        elseif identifier.tag == "TableIndexExpr"
        or identifier.tag == "NameExpr" then
            Parser.match("=")
            local value = Parser.expr()
            return AST.AttributionStmt(identifier,value)
        else
            return Parser.error("Expected a attribution or function call but, "..
            Parser.nicefy_received(Parser.curr_tok).." instead")
        end
    else
        return Parser.error("Expected a Statement, but "..
        Parser.nicefy_received(Parser.curr_tok).." instead")
    end
end

Parser.stmts = function()
    local stmts = {}

    while Parser.peek("local")
    or    Parser.peek("function")
    or    Parser.peek("for")
    or    Parser.peek("if")
    or    Parser.peek("repeat")
    or    Parser.peek("while")
    or    Parser.peek("do")
    or    Parser.peek("break")
    or    Parser.peek("NAME")
    or    Parser.peek("(")
    or    Parser.peek(";") do
        if Parser.peek(";") then
            Parser.advance()
        else
            local stmt = Parser.stmt()
            -- For syntatic sugaring reasons stmt could be a list
            -- os stmts instead of a single stmt. So in that case
            -- I concatenate.
            if stmt.tag ~= nil then
                stmts[#stmts+1] = stmt
            else
                for i=1,#stmt do
                    stmts[#stmts+1] = stmt[i]
                end
            end
        end
    end

    return stmts
end

Parser.block = function()
    local stmts = Parser.stmts()
    if Parser.peek("return") then
        Parser.advance() -- Skip "return"
        -- if there is an expression, that is the return value
        -- otherwise, just return nil
        if Parser.peek("nil")
        or Parser.peek("(")
        or Parser.peek("-")
        or Parser.peek("#")
        or Parser.peek("not")
        or Parser.peek("~")
        or Parser.peek("false")
        or Parser.peek("true")
        or Parser.peek("NUMBER")
        or Parser.peek("STRING")
        or Parser.peek("function")
        or Parser.peek("NAME")
        or Parser.peek("{") then
            stmts[#stmts+1] = AST.ReturnStmt(Parser.expr())
        else
            stmts[#stmts+1] = AST.ReturnStmt(AST.NilExpr())
        end
    end
    if Parser.peek(";") then
        Parser.advance() -- Skip ";"
    end
    return AST.BlockStmt(stmts)
end

Parser.chunk = function()
    local chunk = AST.Chunk(Parser.block())
    Parser.match("EOF")
    return chunk
end

runtime_error = function(err_msg)
    print("[RUNTIME ERROR]: "..err_msg)
    os.exit()
end
check_number = function(val)
    local val_as_number = tonumber(val)
    if val_as_number == nil then
        runtime_error(type(val).." found where a number was expected")
    end
    return val_as_number
end
check_integral = function(val)
    val_as_integral = math.tointeger(val)
    if val_as_integral == nil then
        runtime_error("number has no integer representation")
    end
    return val_as_integral
end
check_concatenable = function(val)
    if type(val) == "string" or type(val) == "number" then
        return val
    else
        runtime_error("can't concatenate a "..type(val))
    end
end
check_table = function(val)
    if type(val) == "table" then
        return val
    else
        runtime_error("expected a table, but got a "..type(val))
    end
end
check_function = function(val)
    if type(val) == "function" then
        return val
    else
        runtime_error("expected a function, but got a "..type(val))
    end
end
AST.evalexpr = function(node,env)
    env = env or {}

    if node.tag == nil then
        print("Invalid AST node in expression")
        os.exit()
    end

    if     node.tag == "NameExpr" then
        return env[node.name]
    elseif node.tag == "NilExpr" then
        return nil
    elseif node.tag == "TrueExpr" then
        return true
    elseif node.tag == "FalseExpr" then
        return false
    elseif node.tag == "NumberExpr" then
        return node.number
    elseif node.tag == "StringExpr" then
        return node.str
    elseif node.tag == "TableConsExpr" then
        local kvs = node.keyvalues
        local tab = {}
        for i=1,#kvs do
            local key = AST.evalexpr(kvs[i].key,env)
            local val = AST.evalexpr(kvs[i].val,env)
            tab[key] = val
        end
        return tab
    elseif node.tag == "TableIndexExpr" then
        local tab = check_table(AST.evalexpr(node.table,env))
        if tab == nil then
            runtime_error("Attempted to index a nil value")
        end
        local index = AST.evalexpr(node.index,env)
        return tab[index]
    elseif node.tag == "BinExpr" then
        local op = node.op
        local e1 = AST.evalexpr(node.e1,env)
        if     op == "+" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) + check_number(e2)
        elseif op == "-" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) - check_number(e2)
        elseif op == "*" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) * check_number(e2)
        elseif op == "/" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) / check_number(e2)
        elseif op == "//" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) // check_number(e2)
        elseif op == "^" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) ^ check_number(e2)
        elseif op == "%" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_number(e1) ^ check_number(e2)
        elseif op == "&" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_integral(e1) & check_integral(e2)
        elseif op == "~" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_integral(e1) ~ check_integral(e2)
        elseif op == "|" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_integral(e1) | check_integral(e2)
        elseif op == ">>" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_integral(e1) >> check_integral(e2)
        elseif op == "<<" then
            local e2 = AST.evalexpr(node.e2,env)
            return check_integral(e1) << check_integral(e2)
        elseif op == ".." then
            local e2 = AST.evalexpr(node.e2,env)
            return check_concatenable(e1) .. check_concatenable(e2)
        elseif op == "<" then
            local e2 = AST.evalexpr(node.e2,env)
            return e1 <  e2
        elseif op == "<=" then
            local e2 = AST.evalexpr(node.e2,env)
            return e1 <= e2
        elseif op == ">" then
            local e2 = AST.evalexpr(node.e2,env)
            return e1 >  e2
        elseif op == ">=" then
            local e2 = AST.evalexpr(node.e2,env)
            return e1 >= e2
        elseif op == "==" then
            local e2 = AST.evalexpr(node.e2,env)
            return e1 == e2
        elseif op == "~=" then
            local e2 = AST.evalexpr(node.e2,env)
            return e1 ~= e2
        elseif op == "and" then
            return e1 and AST.evalexpr(node.e2,env)
        elseif op == "or" then
            return e1 or AST.evalexpr(node.e2,env)
        end
    elseif node.tag == "UnaryExpr" then
        local op = node.op
        local e = AST.evalexpr(node.e,env)
        if op == "-" then
            return - check_number(e)
        elseif op == "not" then
            return not check_number(e)
        elseif op == "#" then
            return # check_table(e)
        elseif op == "~" then
            return ~ check_integral(e)
        end
    -- elseif node.tag == "LambdaExpr" then -- lambdas are not implemented
    elseif node.tag == "FuncCallExpr" then
        local func = check_function(AST.evalexpr(node.func,env))
        local args = {}
        for i=1,#node.args do
            args[i] = AST.evalexpr(node.args[i],env)
        end
        return func(table.unpack(args))
    else
        print("Invalid AST node in expression")
        os.exit()
    end
end

Generator = {}

Generator.init = function()
    Generator.consts = {} -- : {string}
    Generator.opcodes = {} -- : {integer}
    Generator.forloop_count = 0
    Generator.popstack = {}
    Generator.funcdefs = {}
    Generator.parentfuncdef = {}
    Generator.n_local_vars = 0
    Generator.upper_env = nil
    Generator.upvals = nil
    -- INVALID
    -- If the compiler generates this, there's a bug!

    -- Constants
    -- INT
    -- 		Gets the number as an int32 as its
    -- 		argument and pushes the number onto the stack
    -- FLOAT
    -- 		Gets the number as an float32 as its
    -- 		argument and pushes the number onto the stack
    -- STRING
    -- 		Gets a reference (int) to the constant table as
    -- 		its argument and pushes the string onto the stack
    -- NEWTABLE
    -- 		Gets an integer n as an argument, POPs 2*n values from the
    -- 		stack, each pair becomes, in order, a key and a value in the
    -- 		produced table, then pushes the table onto the stack
    -- TRUE
    -- 		Pushes true onto the stack
    -- FALSE
    -- 		Pushes false onto the stack

    -- Binary Operators
    -- Each instruction pops two numbers n2 and n1 from the stack
    -- and pushes the result of n1 op n2
    -- (15-20)
    -- INT 10       | [15]
    -- INT 20       | [15,20]
    -- SUB          | [-5]

    -- ADD      +
    -- SUB      -
    -- MUL      *
    -- DIV      /
    -- DIVINT   //
    -- POW      ^
    -- MOD      %
    -- BAND     &
    -- XOR      ~
    -- BOR      |
    -- RSHIFT   >>
    -- LSHIFT   <<
    -- CAT      ..
    -- LT       <
    -- LEQ      <=
    -- GT       >
    -- GEQ      >=
    -- EQ       ==
    -- NEQ      ~=

    -- Unary Operators
    -- Each operator pops a number from the stack and pushes
    -- the result of operating on it
    -- (not (-10))
    -- INT 10       | [10]
    -- NEG          | [-10]
    -- LNOT         | [false]

    -- NEG   -
    -- LNOT  not
    -- SIZE  #
    -- BNOT  ~

    -- Other Operators

    -- DUP
    --      Pushes the value on top of the stack onto the stack again
    -- POP
    --      Removes the value on top of the stack
    -- JMP n
    --      Jumps n lines foward or backwards if negative. JMP 0 is
    --      an infinite loop command.
    -- JMPTRUE n
    --      Pops the top of the stack, if the value is truthy, jump
    --      n lines foward/backwards.
    -- JMPFALSE n
    --      Pops the top of the stack, if the alue is falsy, jump
    --      n lines foward/backwards.
    -- GETLOCAL
    -- 		Gets a stack pointer (int) as an argument, pushes onto
    -- 		the stack the value at that was at the pointed position
    -- SETLOCAL
    -- 		Gets a stack pointer (int) as an argument, pops a value
    -- 		from the stack and sets the value on the stack in the
    -- 		pointed position
    -- 		local x = 10
    -- 		x = x + 20
    -- 		INT 10       | [10]
    -- 		GETLOCAL 1   | [10,10]
    -- 		INT 20       | [10,10,20]
    -- 		ADD          | [10,30]
    -- 		SETLOCAL 1   | [30]
    -- GETGLOBAL
    -- 		Gets a stack pointer (int) as an argument, pushes onto
    -- 		the stack the value at that was at the pointed position
    -- SETGLOBAL
    -- 		Gets a stack pointer (int) as an argument, pops a value
    -- 		from the stack and sets the value on the stack in the
    -- 		pointed position?
    -- 		x = 10
    -- 		x = x + 20
    -- 		INT 10       | [10]
    -- 		SETGLOBAL 1  | [] -- x is set to 10
    -- 		GETGLOBAL 1  | [10]
    -- 		INT 20       | [10,20]
    -- 		ADD          | [30]
    -- 		SETGLOBAL 1  | [] -- x is set to 30
    -- SETTABLE
    -- 		Pops a value and a table and a index from the
    --      stack and sets the table at the index to the given value
    -- 		tab["x"] = 10
    -- 		INT 10               | [tab{},10]
    -- 		GETLOCAL 1 -- tab    | [tab{},10,tab{}]
    -- 		STRING 1   -- "x"    | [tab{},10,tab{},"x"]
    -- 		SETTABLE             | [tab{x=10}]
    -- GETTABLE
    --      Pops a table and a index from the stack and pushes the value
    --      of the table at that index to the stack.
    --      local n = tab.x.y
    --      GETLOCAL 1 -- tab           | [tab{},tab{}]
    --      STRING 1   -- "x"           | [tab{},tab{},"x"]
    --      GETTABLE                    | [tab{},tab.x{}]
    --      STRING 2   -- "y"           | [tab{},tab.x{},"y"]
    --      GETTABLE   -- n is tab.x.y  | [tab{},tab.x.y]
    -- CALL
    -- 		Gets an integer n as an argument. Pops a function
    -- 		from the stack, then pops n arguments from the stack.
    -- 		Calls the function with those arguments in order
    -- 		and pushes the return value onto the stack.
    --      If the function is not builtin, it allocates
    --      a new stack to call the function with the arguments on it.
    --      It, then, jumps to the address of the nonbuiltin function called
    -- RET
    --      Returns the value at the top of the stack and
    --      moves the stack pointer back to the caller of
    --      the function.
    -- NEMLMB
    --      Gets an integer n as an argument. Looks up the n'th value in
    --      the table of function definitions. Pushes a function onto the stack.
end
Generator.error = function(err_msg)
    print("[ERROR]: "..err_msg)
    Generator.new("INVALID")
    os.exit(1)
end
Generator.new = function(instruction_name,opt)
    -- instruction_name : string
    -- opt : integer
    local complement = (opt and (" "..opt) or (""))
    Generator.opcodes[#Generator.opcodes+1] = instruction_name .. complement
end

remove_duplicates = function(xs)
    local seen = {}
    local j = 1
    for i = 1, #xs do
        local x = xs[i]
        if not seen[x] then
            seen[x] = true
            xs[j] = x
            j = j + 1
        end
    end
    for k = #xs, j, -1 do
        xs[k] = nil
    end
end

funcdefs_push = function(nparams,addr,capturelist)
    local funcdef = {nparams=nparams,addr=addr}
    for i=1,#capturelist do
        funcdef[i] = capturelist[i]
    end

    local idx = #Generator.funcdefs

    -- We need to fix the capturelist of our ancestor functions
    -- If we have ancestors, for each one of them, we update the list
    -- of captured variables by all the variables I capture
    for i=1,#Generator.parentfuncdef do
        local parent_idx = Generator.parentfuncdef[i]
        local parent_funcdef = Generator.funcdefs[parent_idx]
        for j=1,#capturelist do
            parent_funcdef[#parent_funcdef+1] = capturelist[j]
        end
        -- don't repeat values
        remove_duplicates(parent_funcdef)
    end

    -- add the new funcdef to funcdef list
    Generator.funcdefs[idx+1] = funcdef

    return idx+1
end

ancestorlist_push = function(idx)
    Generator.parentfuncdef[#Generator.parentfuncdef+1] = idx
end

ancestorlist_pop = function()
    Generator.parentfuncdef[#Generator.parentfuncdef] = nil
end

env_push = function(env,entry)
    if env == nil then
        return {val=entry,idx=0,next=nil}
    end
    return {val=entry,idx=env.idx+1,next=env}
end

env_getidx = function(env,entry)
    local head = env
    while head ~= nil do
        if head.val == entry then
            return head.idx
        end
        head = head.next
    end
    return nil
end

upval_getidx = function(entry)
    local head = Generator.upvals
    while head ~= nil do
        if head.val == entry then
            return head.idx
        end
        head = head.next
    end
    Generator.upvals = env_push(Generator.upvals,entry)
    return Generator.upvals.idx
end

consts_getidx = function(entry)
    for i=1,#Generator.consts do
        if Generator.consts[i] == entry then
            return i-1
        end
    end
end
env_size = function(env)
    if env == nil then return 0 end
    return env.idx + 1
end
consts_push = function(entry)
    local idx = consts_getidx(entry)
    if idx ~= nil then
        return idx
    end
    Generator.consts[#Generator.consts+1] = entry
    return #Generator.consts-1
end

Generator.fillbreaks = function(start)
    local current = #Generator.opcodes
    for i=start,current do
        if Generator.opcodes[i] == "TMP_BREAK" then
            Generator.opcodes[i] = "JMP "..(current+1 - i)
        end
    end
end

Generator.gen_expr = function(node,env)
    -- env : {val=...,next=...}  | nil
    -- val : string
    -- next : {val=...,next=...} | nil
    if node == nil then
        Generator.error("Found a nil AST node in an expression")
    end
    if node.tag == "NameExpr" then
        local idx = env_getidx(env,node.name)
        if idx ~= nil then
            Generator.new("GETLOCAL",idx)
            return
        end
        idx = env_getidx(Generator.upper_env,node.name)
        if idx ~= nil then
            idx = upval_getidx(node.name)
            Generator.new("GETUPVAL",idx)
            return
        end
        idx = consts_push(node.name)
        Generator.new("GETGLOBAL",idx)
    elseif node.tag == "NilExpr" then
        Generator.new("NIL")
    elseif node.tag == "TrueExpr" then
        Generator.new("TRUE")
    elseif node.tag == "FalseExpr" then
        Generator.new("FALSE")
    elseif node.tag == "NumberExpr" then
        if math.type(node.number) == "float" then
            Generator.new("FLOAT",node.number)
        elseif math.type(node.number) == "integer" then
            Generator.new("INT",node.number)
        else
            Generator.error("Couldn't Generate instruction for number "
            ..node.number.." of type "..math.type(node.number))
        end
    elseif node.tag == "StringExpr" then
        local idx = consts_push(node.str)
        Generator.new("STRING",idx)
    elseif node.tag == "TableConsExpr" then
        for i=1,#node.keyvalues do
            local key = node.keyvalues[i].key
            local val = node.keyvalues[i].val
            Generator.gen_expr(key,env)
            Generator.gen_expr(val,env)
        end
        Generator.new("NEWTABLE",#node.keyvalues)
    elseif node.tag == "TableIndexExpr" then
        Generator.gen_expr(node.table,env)
        Generator.gen_expr(node.index,env)
        Generator.new("GETTABLE")
    elseif node.tag == "BinExpr" then
        Generator.gen_expr(node.e1,env)
        if     node.op == "+" then
            Generator.gen_expr(node.e2,env)
            Generator.new("ADD")
        elseif node.op == "-" then
            Generator.gen_expr(node.e2,env)
            Generator.new("SUB")
        elseif node.op == "*" then
            Generator.gen_expr(node.e2,env)
            Generator.new("MUL")
        elseif node.op == "/" then
            Generator.gen_expr(node.e2,env)
            Generator.new("DIV")
        elseif node.op == "//" then
            Generator.gen_expr(node.e2,env)
            Generator.new("DIVINT")
        elseif node.op == "^" then
            Generator.gen_expr(node.e2,env)
            Generator.new("POW")
        elseif node.op == "%" then
            Generator.gen_expr(node.e2,env)
            Generator.new("MOD")
        elseif node.op == "&" then
            Generator.gen_expr(node.e2,env)
            Generator.new("BAND")
        elseif node.op == "~" then
            Generator.gen_expr(node.e2,env)
            Generator.new("XOR")
        elseif node.op == "|" then
            Generator.gen_expr(node.e2,env)
            Generator.new("BOR")
        elseif node.op == ">>" then
            Generator.gen_expr(node.e2,env)
            Generator.new("RSHIFT")
        elseif node.op == "<<" then
            Generator.gen_expr(node.e2,env)
            Generator.new("LSHIFT")
        elseif node.op == ".." then
            Generator.gen_expr(node.e2,env)
            Generator.new("CAT")
        elseif node.op == "<" then
            Generator.gen_expr(node.e2,env)
            Generator.new("LT")
        elseif node.op == "<=" then
            Generator.gen_expr(node.e2,env)
            Generator.new("LEQ")
        elseif node.op == ">" then
            Generator.gen_expr(node.e2,env)
            Generator.new("GT")
        elseif node.op == ">=" then
            Generator.gen_expr(node.e2,env)
            Generator.new("GEQ")
        elseif node.op == "==" then
            Generator.gen_expr(node.e2,env)
            Generator.new("EQ")
        elseif node.op == "~=" then
            Generator.gen_expr(node.e2,env)
            Generator.new("NEQ")
        elseif node.op == "and" then
            -- local res = (left and right)
            -- if left is true true res=right, otherwise res=left
            --             | case left=true  | case left=false
            -- gen(left)   | [left]          | [left]
            -- DUP         | [left,left]     | [left,left]
            -- JMPFALSE L0 | [left]          | [left]
            -- POP         | []              | ...
            -- gen(right)  | [right]         | ...
            -- L0:         | [right]         | [left]
            Generator.new("DUP")
            Generator.new("JMPFALSE") -- missing jump target
            local JMP_index  = #Generator.opcodes
            Generator.new("POP")
            Generator.gen_expr(node.e2,env)
            local JMP_target = #Generator.opcodes+1 - JMP_index
            Generator.opcodes[JMP_index] = "JMPFALSE "..JMP_target
        elseif node.op == "or" then
            -- local res = (left or right)
            -- if left is false then res=left , otherwise rest=left
            --             | case left=true  | case left=false
            -- gen(left)   | [left]          | [left]
            -- DUP         | [left,left]     | [left,left]
            -- JMPTRUE L0  | [left]          | [left]
            -- POP         | ...             | []
            -- gen(right)  | ...             | [right]
            -- L0:         | [right]         | [right]
            Generator.new("DUP")
            Generator.new("JMPTRUE") -- missing jump target
            local JMP_index  = #Generator.opcodes
            Generator.new("POP")
            Generator.gen_expr(node.e2,env)
            local JMP_target = #Generator.opcodes+1 - JMP_index
            Generator.opcodes[JMP_index] = "JMPTRUE "..JMP_target
        else
            Generator.error("Unkown binary operator "..(node.op or "nil"))
        end
    elseif node.tag == "UnaryExpr" then
        Generator.gen_expr(node.e,env)
        if     node.op == "~" then
            Generator.new("BNOT")
        elseif node.op == "#" then
            Generator.new("SIZE")
        elseif node.op == "not" then
            Generator.new("LNOT")
        elseif node.op == "-" then
            Generator.new("NEG")
        else
            Generator.error("Unkown unary operator "..(node.op or "nil"))
        end
    elseif node.tag == "LambdaExpr" then
        -- TODO

        local jmp_addr = #Generator.opcodes+2 -- skip NEWLMB and JMP
        Generator.new("NEWLMB") -- missing funcdef index
        local NEWLMB_index = #Generator.opcodes
        Generator.new("JMP") -- missing JMP index
        local JMP_index = #Generator.opcodes


        local old_upper_env = Generator.upper_env
        local head = env
        while head ~= nil do
            Generator.upper_env = env_push(Generator.upper_env,head.val)
            head = head.next
        end

        local func_env = nil
        for i=1,#node.params do
            func_env = env_push(func_env,node.params[i])
        end

        ancestorlist_push(funcdef_idx)
        Generator.gen_stmt(node.body,func_env)
        ancestorlist_pop()

        Generator.upper_env = old_upper_env

        local capturelist = {}
        head = Generator.upvals
        while head ~= nil do
            local idx = env_getidx(env,head.val)
            if idx == nil then
                -- Generator.error("Impossible")
                print("IMPOSSIBLE")
                -- TODO
            end
            capturelist[#capturelist+1] = idx
            head = head.next
        end

        Generator.upvals = nil

        local funcdef_idx = funcdefs_push(#node.params,jmp_addr,capturelist)
        Generator.opcodes[NEWLMB_index] = "NEWLMB "..funcdef_idx-1
        local JMP_target = #Generator.opcodes+1 - JMP_index
        Generator.opcodes[JMP_index] = "JMP "..JMP_target

    elseif node.tag == "FuncCallExpr" then
        for i=1,#node.args do
            Generator.gen_expr(node.args[i],env)
        end
        Generator.gen_expr(node.func,env)
        Generator.new("CALL",#node.args)
    else
        Generator.error("Unkown AST node in expression: "..node.tag)
    end
end


Generator.gen_stmt = function(node,env)
    if node == nil then
        Generator.error("Found a nil AST node in a statement")
    end

    if node.tag == "FuncCallStmt" then
        for i=1,#node.args do
            Generator.gen_expr(node.args[i],env)
        end
        Generator.gen_expr(node.func,env)
        Generator.new("CALL",#node.args)
        Generator.new("POP") -- descarto o valor de retorno
    elseif node.tag == "AttributionStmt" then
        Generator.gen_expr(node.value,env)
        if node.target.tag == "NameExpr" then
            local idx = env_getidx(env,node.target.name)
            if idx ~= nil then
                Generator.new("SETLOCAL",idx)
                return
            end
            idx = env_getidx(Generator.upper_env,node.target.name)
            if idx ~= nil then
                idx = upval_getidx(node.target.name)
                Generator.new("SETUPVAL",idx)
                return
            end
            idx = consts_push(node.target.name)
            Generator.new("SETGLOBAL",idx)
        elseif node.target.tag == "TableIndexExpr" then
            Generator.gen_expr(node.target.table,env)
            Generator.gen_expr(node.target.index,env)
            Generator.new("SETTABLE")
        end
    elseif node.tag == "BreakStmt" then
        local start = Generator.popstack[#Generator.popstack]
        for _=1,env_size(env) - start do
            Generator.new("POP")
        end
        Generator.new("TMP_BREAK")
    elseif node.tag == "WhileStmt" then
        -- while condition do
        --    [block]
        -- end

        -- JMP L1
        -- L0:
        -- gen_stmt(block)
        -- L1:
        -- gen_expr(condition)
        -- JMPTRUE L0

        Generator.new("JMP") -- missing target
        local JMP_index = #Generator.opcodes
        local loop_start = #Generator.opcodes+1

        -- I need this in order to pop local variables when a break occurs
        Generator.popstack[#Generator.popstack+1] = env_size(env)
        Generator.gen_stmt(node.block,env)
        Generator.popstack[#Generator.popstack] = nil

        local JMP_target = #Generator.opcodes+1 - JMP_index
        Generator.opcodes[JMP_index] = "JMP "..JMP_target
        Generator.gen_expr(node.condition,env)
        Generator.new("JMPTRUE",loop_start - (#Generator.opcodes+1))
        Generator.fillbreaks(loop_start)
    elseif node.tag == "IfStmt" then
        -- if cond then
        --    [then_block]
        -- else -- L0
        --    [else_block]
        -- end  -- L1
        -- gen_expr(cond)

        -- case else_block not empty  | case else_block is empty
        -- gen_expr(cond)             | gen_expr(cond)
        -- JMPFALSE L0                | JMPFALSE L0
        -- gen_stmt(then_block)       | gen_stmt(then_block)
        -- JMP L1                     | L0:
        -- L0:                        |
        -- gen_stmt(else_block)       |
        -- L1:                        |
        Generator.gen_expr(node.condition,env)
        Generator.new("JMPFALSE") -- missing jump target
        local JMP_index  = #Generator.opcodes
        Generator.gen_stmt(node.then_branch,env)
        if #node.else_branch > 0 then
            Generator.new("JMP") -- missing jump target
            local JMP2_index = #Generator.opcodes
            local JMP_target = #Generator.opcodes+1 - JMP_index
            Generator.opcodes[JMP_index] = "JMPFALSE "..JMP_target
            Generator.gen_stmt(node.else_branch,env)
            local JMP2_target = #Generator.opcodes+1 - JMP2_index
            Generator.opcodes[JMP2_index] = "JMP "..JMP2_target
        else
            local JMP_target = #Generator.opcodes+1 - JMP_index
            Generator.opcodes[JMP_index] = "JMPFALSE "..JMP_target
        end
    elseif node.tag == "LocalStmt" then
        Generator.n_local_vars = Generator.n_local_vars+1
        Generator.gen_expr(node.value,env)
        Generator.gen_stmt(node.remainder,env_push(env,node.name))
        Generator.n_local_vars = Generator.n_local_vars-1
        Generator.new("POP")
        -- local x = 10
        -- do
        --    local x = x + 10
        --    print(x)
        -- end
        -- print(x)
        -- What is the bytecode sequence
        -- generated here?

        -- INT 10
        -- GETLOCAL 1 -- outer x
        -- INT 10
        -- GETGLOBAL 1 -- print
        -- GETLOCAL 2  -- inner x
        -- CALL
        -- GETGLOBAL 1 -- print
        -- GETLOCAL 1 -- outer x
        -- CALL

    elseif node.tag == "ReturnStmt" then
        -- TODO
        -- Generator.new("INVALID","RETURNSTATEMENT")
        Generator.gen_expr(node.value,env)
        Generator.new("RET")
    elseif node.tag == "ForStmt" then
        -- for i=fst,lst,inc do
        --    [block]
        -- end

        -- gen_expr(fst)                    | [i]
            -- local var "i" added          |
            -- to env as an accessible name |
        -- gen_expr(lst)                    | [i , 0lst]
            -- local var "_lst" added to    |
            -- env but inaccessible and     |
            -- "_" is a number that changes |
            -- for the ammount of nested    |
            -- forloops                     |
        -- gen_expr(inc)                    | [i , 0lst , 0inc]
            -- local var "_inc" added to    |
            -- env but inaccessible and     |
            -- "_" is a number that changes |
            -- for the ammount of nested    |
            -- forloops                     |
        -- JMP L0                           |
        -- L1:                              |
        -- gen_stmt(block)                  | [i , 0lst , 0inc]
        -- GETLOCAL "i"                     | [i , 0lst , 0inc , i]
        -- GETLOCAL "0inc"                  | [i , 0lst , 0inc , i , 0inc]
        -- ADD                              | [i , 0lst , 0inc , i+inc]
        -- SETLOCAL "i"                     | [i , 0lst , 0inc] -- i is updated
        -- L0:                              |
        -- GETLOCAL "i"                     | [i , 0lst , 0inc , i]
        -- GETLOCAL "0lst"                  | [i , 0lst , 0inc , i , 0lst]
        -- LEQ                              | [i , 0lst , 0inc , i<=0lst ]
        -- JMPTRUE L1                       | [i , 0lst , 0inc]
        -- POP                              | [i , 0lst]
        -- POP                              | [i]
        -- POP                              | []

        -- OBS: this only works because variable names can't start with digits
        -- It's a bit of a hack, but ok. I need to push them to the stack btw,
        -- otherwise this would break local declarations inside the for loop


        local new_env
        Generator.gen_expr(node.fst,env)
        new_env = env_push(env,node.idx)
        local idx_idx = env_getidx(new_env,node.idx)

        Generator.gen_expr(node.lst,env)
        local lst_var_name = Generator.forloop_count .. "lst"
        new_env = env_push(new_env,lst_var_name)
        local lst_idx = env_getidx(new_env,lst_var_name)

        Generator.gen_expr(node.inc,env)
        local inc_var_name = Generator.forloop_count .. "inc"
        new_env = env_push(new_env,inc_var_name)
        local inc_idx = env_getidx(new_env,inc_var_name)

        Generator.new("JMP") -- missing jump target
        local JMP_index = #Generator.opcodes
        local loop_start = #Generator.opcodes+1

        Generator.forloop_count = Generator.forloop_count + 1
        -- I need this in order to pop local variables when a break occurs
        Generator.popstack[#Generator.popstack+1] = env_size(env)
        Generator.gen_stmt(node.block,new_env)
        Generator.popstack[#Generator.popstack] = nil
        Generator.forloop_count = Generator.forloop_count - 1

        Generator.new("GETLOCAL",idx_idx)
        Generator.new("GETLOCAL",inc_idx)
        Generator.new("ADD")
        Generator.new("SETLOCAL",idx_idx)

        local JMP_target = #Generator.opcodes+1 - JMP_index
        Generator.opcodes[JMP_index] = "JMP "..JMP_target


        if node.inc.tag == "NumberExpr" then
            -- generate faster code when you are certain the loop is upwards
            Generator.new("GETLOCAL",idx_idx)
            Generator.new("GETLOCAL",lst_idx)
            Generator.new("LEQ")
            Generator.new("JMPTRUE",loop_start - (#Generator.opcodes+1))
        else
            -- this handles for loops that go up and down...
            -- (lst - i) * inc >= 0
            Generator.new("GETLOCAL",lst_idx)
            Generator.new("GETLOCAL",idx_idx)
            Generator.new("SUB")
            Generator.new("GETLOCAL",inc_idx)
            Generator.new("MUL")
            Generator.new("INT",0)
            Generator.new("GEQ")
            Generator.new("JMPTRUE",loop_start - (#Generator.opcodes+1))
        end

        Generator.new("POP")
        Generator.new("POP")
        Generator.new("POP")
        Generator.fillbreaks(loop_start)

    elseif node.tag == "BlockStmt" or node.tag == "Chunk" then
        for i=1,#node do
            Generator.gen_stmt(node[i],env)
        end
    else
        Generator.error("Unknown AST node in statement: "..node.tag)
    end
end

Generator.print = function()

    print("Calisto Bytecode File\n")

    print("\n.Consts")
    for i=1,#Generator.consts do
        print(string.format("%08x",i-1)..":\t[["..
        escape_string(Generator.consts[i]).."]]")
    end

    print("\n.Funcdefs")
    for i=1,#Generator.funcdefs do
        local funcdef = Generator.funcdefs[i]
        local nparams = funcdef.nparams
        local jmp_addr = funcdef.addr
        io.write(string.format("%08x",i-1).."\t")
        io.write(nparams.." "..jmp_addr.." "..#funcdef)
        for j=#funcdef,1,-1 do
            io.write(" "..funcdef[j])
        end
        io.write("\n")
    end

    print("\n.Instructions")
    for i=1,#Generator.opcodes do
        io.write(string.format("%08x",i-1)..":\t"..Generator.opcodes[i].."\n")
    end
end

help_message = [[
Usage:
    lua compiler.lua [ file_name {flags} ]

Using no file_name implies the input is stdin

To use a flag, set it to true or false. e.g.:

    lua compiler.lua program.lua -le=true -ex=false

You can also just mention it, and it will set it to true. e.g.:

    lua compiler.lua program.lua -ex

The available flags are:

    -le or --lexer_error_msgs: default true

        Shows syntax errors

    -pe or --parser_error_msgs: default true

        Shows parse errors

    -lq or --lexer_quiet: default true

        Supresses Lexer output, i.e. the Token list

    -pq or --parser_quiet: default true

        Supresses Parser output, i.e. the regenerated lua file

    -ex or --eval_expression:default false

        Lexes, Parses and Evaluates a single expression.

    -gq or --generator_quiet: default true

        Supresses Generator output, i.e. the bytecode

]]
function handle_flags(start)
    local get_handler = {}
    -- this REQUIRES lambdas....
    local make_entry = function(field,value,flag_list)
        for i=1,#flag_list do
            local flag = flag_list[i]
            get_handler[flag] = function() compiler_config[field] = value end
        end
    end
    -- this also REQUIRES lambdas...
    local create_flag = function(flag_name,fn)
        make_entry(flag_name,true,
        {"-"..fn,"-"..fn.."=true","--"..flag_name,"--"..flag_name.."=true"})
        make_entry(flag_name,false,
        {"-"..fn.."=false","--"..flag_name.."=false"})
    end
    get_handler["-h"] = function() print(help_message) os.exit() end
    get_handler["--help"] = function() print(help_message) os.exit() end
    get_handler["-help"] = function() print(help_message) os.exit() end
    create_flag("lexer_error_msgs","le")
    create_flag("parser_error_msgs","pe")
    create_flag("lexer_quiet","lq")
    create_flag("parser_quiet","pq")
    create_flag("generator_quiet","gq")
    create_flag("eval_expression","ex")

    for i=start,#arg do
        local handle = get_handler[arg[i]]
        if handle then
            handle()
        else
            print("Unavailable flag: "..arg[i])
            print("Usage: lua compiler.lua [ file_name {flags} ]")
            print("Try using -h")
            os.exit()
        end
    end
end
function main()
    local file_name
    if     #arg == 0 then
        file_name = "stdin"
    elseif #arg >= 1 then
        if arg[1]:sub(1,1) == "-" then
            file_name = "stdin"
            handle_flags(1)
        else
            file_name = arg[1]
            handle_flags(2)
        end
    end
    local env = {
        ceil = math.ceil,
        floor = math.floor,
        sin = math.sin,
        cos = math.cos,
        tan = math.tan,
        pi = math.pi,
        deg = math.deg,
        rad = math.rad,
        exp = math.exp,
        log = math.log,
        abs = math.abs,
        sqrt = math.sqrt,
        huge = math.huge,
        maxinteger = math.maxinteger,
        mininteger = math.mininteger,
    }
    Lexer.init(file_name)
    if not compiler_config.lexer_quiet then
        -- If I Should Lexer output, lex everything
        -- once. Then reinitialize the lexer
        local tok
        print("\n--[==".."==[\n")
        while true do
            tok = Lexer.get_token()

            Lexer.print_token(tok)

            if tok and tok.tag == "EOF" then
                break
            end
        end
        print("\n--]==".."==]\n")
        Lexer.init(file_name)
    end
    Parser.init()

    local ast
    if compiler_config.eval_expression then
        ast = Parser.expr()
        if not Parser.match("EOF") then
            return
        end
        print(AST.evalexpr(ast,env))
    else
        ast = Parser.chunk()
    end

    if not compiler_config.parser_quiet then
        io.write("\n")
        AST.print(ast)
    end

    Generator.init()
    Generator.gen_stmt(ast)

    if not compiler_config.generator_quiet then
        io.write("\n--[==".."==[\n")
        Generator.print()
        io.write("\n--]==".."==]\n")
    end
end

main()
