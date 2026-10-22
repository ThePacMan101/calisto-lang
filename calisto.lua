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

       _                       
      | |    _____  _____ _ __ 
      | |   / _ \ \/ / _ \ '__|
      | |__|  __/>  <  __/ |   
      |_____\___/_/\_\___|_|   
                          

    Analise Lexica:
        - recebe uma string
        - produz uma sequencia de tokens
  
    palavras reservadas de Lua:
        and       break     do        else      elseif    end
        false     for       function  global    goto      if
        in        local     nil       not       or        repeat
        return    then      true      until     while
  
    simbolos em Lua:
        +     -     *     /     %     ^     #
        &     ~     |     <<    >>    //
        ==    ~=    <=    >=    <     >     =
        (     )     {     }     [     ]     ::
        ;     :     ,     .     ..    ...

    numeros:
        10     6e-2    4.    
        5.14    .3    0x12
  
    strings:
        a string inteira eh um token so, pois o parser nao 
        esta interessado no conteudo da string
  
    comentarios:
        -- comentario numero 1 [\n]
        --[[ comentario numero 2 ]]
    
    partes de um token:
        - categoria (nome,numero,+,-,else,[...])
            [importa para o parser]
        - valor semantico (valor do numero, conteudo da string)
            [nao importa para o parser]
        - numero da linha e coluna

    como lidar com tokens que comecam parecido?
    ex: . vs .. , < vs <= , [...]
    resposta: sempre escolher o mais comprido! O Lexer eh guloso!
    6..7 vira [6.0][0.7]












]================================================================================]

compiler_config = {
    lexer_error_msgs = true,
    parser_error_msgs = true,
    lexer_quiet  = true,
    parser_quiet  = true,
    eval_expression  = false
}
-- Lexer  = { 
--     initialized,
--     code_string,
--     pos,
--     line,
--     col,
--     start_pos,
--     start_line,
--     start_col
-- }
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
Lexer.synchronize = function(char_list)
    char_list = char_list or {"\n",nil}
    local should_stop = function(char)
        if char == nil then return true end
        for i=1,#char_list do
            if char == char_list[i] then
                return true
            end
        end
        return false
    end
    while not (should_stop(Lexer.peek())) do
        Lexer.next()       
    end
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

--[[

Analise Sintatica

    Recebe os tokens do lexer

    Se o programa estiver sintaticamente invalido: SYNTAX ERROR

    Se estiver sintaticamente valido, produz uma ARVORE SINTATICA
    
        Dois tipos de Arvore:
            ARVORE CONCRETA: Igual a gramatica
            ARVORE ABSTRATA: Faz algumas simplificacoes,
            traduz acucar sintatico, nao se preocupa com
            todas as virgulas, etc

    
    Como construir a Arvore dada uma sequencia de tokens?

        Algoritmo de Parser recursivo descendente

    Sintaxe Completa de Lua:
    
    chunk ::= block

	block ::= {stat} [retstat]

	stat ::=  `;` | 
		 varlist `=` explist | 
		 functioncall | 
		 label | 
		 break | 
		 goto Name | 
		 do block end | 
		 while exp do block end | 
		 repeat block until exp | 
		 if exp then block {elseif exp then block} [else block] end | 
		 for Name `=` exp `,` exp [`,` exp] do block end | 
		 for namelist in explist do block end | 
		 function funcname funcbody | 
		 local function Name funcbody | 
		 global function Name funcbody | 
		 local attnamelist [`=` explist] | 
		 global attnamelist [`=` explist] | 
		 global [attrib] `*` 

	attnamelist ::=  [attrib] Name [attrib] {`,` Name [attrib]}

	attrib ::= `<` Name `>`

	retstat ::= return [explist] [`;`]

	label ::= `::` Name `::`

	funcname ::= Name {`.` Name} [`:` Name]

	varlist ::= var {`,` var}

	var ::=  Name | prefixexp `[` exp `]` | prefixexp `.` Name 

	namelist ::= Name {`,` Name}

	explist ::= exp {`,` exp}

	exp ::=  nil | false | true | Numeral | LiteralString | `...` | functiondef | 
		 prefixexp | tableconstructor | exp binop exp | unop exp 

	prefixexp ::= var | functioncall | `(` exp `)`

	functioncall ::=  prefixexp args | prefixexp `:` Name args 

	args ::=  `(` [explist] `)` | tableconstructor | LiteralString 

	functiondef ::= function funcbody

	funcbody ::= `(` [parlist] `)` block end

	parlist ::= namelist [`,` varargparam] | varargparam

	varargparam ::= `...` [Name]

	tableconstructor ::= `{` [fieldlist] `}`

	fieldlist ::= field {fieldsep field} [fieldsep]

	field ::= `[` exp `]` `=` exp | Name `=` exp | exp

	fieldsep ::= `,` | `;`

	binop ::=  `+` | `-` | `*` | `/` | `//` | `^` | `%` | 
		 `&` | `~` | `|` | `>>` | `<<` | `..` | 
		 `<` | `<=` | `>` | `>=` | `==` | `~=` | 
		 and | or

	unop ::= `-` | not | `#` | `~`

]]

AST = {}

AST.Error = function()
    return {tag="Error"}
end
AST.TableConstructor = function(fieldlist)
    return {tag="TableConstructor",
    fieldlist=fieldlist}
end
AST.Name = function(identifier)
    return {tag="Name",
    identifier=identifier}
end
AST.TableIndex = function(identifier,index)
    return {tag="TableIndex",
    identifier=identifier,index=index}
end
AST.FunctionCall = function(identifier,args)
    return {tag="FunctionCall",
    identifier=identifier,args=args}
end
AST.Nil = function()
    return {tag="Nil"}
end
AST.True = function()
    return {tag="True"}
end
AST.False = function()
    return {tag="False"}
end
AST.Number = function(val)
    return {tag="Number",
    val=val}
end
AST.String = function(val)
    return {tag="String",
    val=val}
end
AST.Elipsis = function()
    return {tag="Elipsis"}
end
AST.FuncDef = function(parlist,body)
    return {tag="FuncDef",
    parlist=parlist,body=body}
end
AST.BinExpr = function(binop,e1,e2)
    return {tag="BinExpr",
    binop=binop,e1=e1,e2=e2}
end
AST.UnaryExpr = function(unop,e)
    return {tag="UnaryExpr",
    unop=unop,e=e}
end
AST.ExprList = function(head,tail)
    return {tag="ExprList",
    head=head,tail=tail}
end
AST.Empty = function()
    return {tag="Empty"}
end
AST.VarList = function(head,tail)
    return {tag="VarList",
    head=head,tail=tail}
end
AST.AttrbStmt = function(var_list,expr_list)
    return {tag="AttrbStmt",
    var_list=var_list,expr_list=expr_list}
end
AST.StmtList = function(head,tail)
    return {tag="StmtList",
    head=head,tail=tail}
end
AST.Block = function(stmt_list,retstmt)
    return {tag="Block",
    stmt_list=stmt_list,retstmt=retstmt}
end
AST.Chunk = function(block)
    return {tag="Chunk",
    block=block}
end
AST.Params = function(name_list,vararg)
    return {tag="Params",
    name_list=name_list,vararg=vararg}
end
AST.NameList = function(head,tail)
    return {tag="NameList",
    head=head,tail=tail}
end
AST.VarArgParam = function(name)
    return {tag="VarArgParam",
    name=name}
end
AST.Field = function(key,val)
    return {tag="Field",
    key=key,val=val}
end
AST.FieldList = function(head,tail)
    return {tag="FieldList",
    head=head,tail=tail}
end
AST.LabelStmt = function(label)
    return {tag="LabelStmt",
    label=label}
end
AST.BreakStmt = function()
    return {tag="Break"}
end
AST.GotoStmt = function(label)
    return {tag="GotoStmt",
    label=label}
end
AST.DoStmt = function(block)
    return {tag="DoStmt",
    block=block}
end
AST.WhileStmt = function(condition,body)
    return {tag="WhileStmt",
    condition=condition,body=body}
end
AST.RepeatStmt = function(body,condition)
    return {tag="RepeatStmt",
    body=body,condition=condition}
end
AST.IfStmt = function(condition,then_branch,else_branch)
    return {tag="IfStmt",
    condition=condition,then_branch=then_branch,else_branch=else_branch}
end
AST.GlobalDecl = function(var_list,first_attribute,attribute_list,expr_list)
    return {tag="GlobalDecl",
        var_list=var_list,
        first_attribute=first_attribute,
        attribute_list=attribute_list,
        expr_list=expr_list
    }
end
AST.GlobalStar = function(attribute)
    return{tag="GlobalStar",
    attribute=attribute}
end
AST.LocalDecl = function(var_list,first_attribute,attribute_list,expr_list)
    return {tag="LocalDecl",
        var_list=var_list,
        first_attribute=first_attribute,
        attribute_list=attribute_list,
        expr_list=expr_list
    }
end


AST.concat_lists = function(list1,list2)
    if list1.tag == "Empty" then
        return list2
    end
    return {
        tag=list1.tag,
        head=list1.head,
        tail= AST.concat_lists(list1.tail,list2)
    }
end

AST.typecheck = function(ast)
    local function check(parent_tag,field_str,allowed_list)
        local valid = false
        local msg = ""
        for i=1,#allowed_list do
            local v = allowed_list[i]
            if type(ast[field_str]) == "string" and ast[field_str] == v then
                valid = true
            elseif type(ast[field_str]) == "table" and ast[field_str].tag == v then
                valid = true
            end
            msg = msg..v..", "
        end 
        if not valid then
            print("[AST TYPECHECK ERROR] "..parent_tag.."."..field_str.." should be one of "..
            msg.."but is "..(ast[field_str].tag or ast[field_str]).." instead\n")
        end
    end
    
    local expr_tags = {"Name","TableConstructor","TableIndex",
        "FunctionCall","Nil","True","False",
        "Number","String","Elipsis","FuncDef","BinExpr","UnaryExpr"}
    local stmt_tags = {"FunctionCall","AttrbStmt","LabelStmt",
        "Break","GotoStmt","DoStmt","WhileStmt","RepeatStmt","IfStmt",
        "GlobalDecl","GlobalStar","LocalDecl"}
    local identifier_tags = {"Name","TableIndex",
        "FunctionCall"}

    errnodes_shouldnt_throw_errors = errnodes_shouldnt_throw_errors or true
  
    if ast.tag == "FuncDef" then
        check("FuncDef","parlist",{"Params"})
        check("FuncDef","body",{"Block"})
        AST.typecheck(ast.parlist)
        AST.typecheck(ast.body)
    elseif ast.tag == "TableConstructor" then
        check("TableConstructor","fieldlist",{"Empty","FieldList"})
        AST.typecheck(ast.fieldlist)
    elseif ast.tag == "BinExpr" then
        check("BinExpr","binop",{"+", "-", "*", "/", "/", "^", 
        "%", "&", "~", "|", ">", "<", "<", "=", ">", "==", 
        "=", "~=","<=",">=", "and", "or",".."})
        check("BinExpr","e1",expr_tags)
        check("BinExpr","e2",expr_tags)
        AST.typecheck(ast.e1)
        AST.typecheck(ast.e2)
    elseif ast.tag == "UnaryExpr" then
        check("UnaryExpr","unop",{"-","not","#","~"})
        check("UnaryExpr","e",expr_tags)
        AST.typecheck(ast.e)
    elseif ast.tag == "ExprList" then
        check("ExprList","head",expr_tags)
        check("ExprList","tail",{"ExprList","Empty"})
        AST.typecheck(ast.head)
        AST.typecheck(ast.tail)
    elseif ast.tag == "StmtList" then
        check("StmtList","head",stmt_tags)
        check("StmtList","tail",{"StmtList","Empty"})
        AST.typecheck(ast.head)
        AST.typecheck(ast.tail)
    elseif ast.tag == "Block" then
        check("Block","stmt_list",{"StmtList","Empty"})
        check("Block","retstmt",{"ExprList","Empty"})
        AST.typecheck(ast.stmt_list)
        AST.typecheck(ast.retstmt)
    elseif ast.tag == "Chunk" then
        check("Chunk","block",{"Block"})
        AST.typecheck(ast.block)
    elseif ast.tag == "Number" then
        assert(true)
    elseif ast.tag == "String" then
        assert(true)
    elseif ast.tag == "Name" then
        assert(true)
    elseif ast.tag == "Empty" then
        assert(true)
    elseif ast.tag == "Nil" then
        assert(true)
    elseif ast.tag == "TableIndex" then
        check("TableIndex","identifier",identifier_tags)
        check("TableIndex","index",expr_tags)
        AST.typecheck(ast.identifier)
        AST.typecheck(ast.index)
    elseif ast.tag == "FunctionCall" then
        check("FunctionCall","identifier",identifier_tags)
        check("FunctionCall","args",{"ExprList","Empty"})
        AST.typecheck(ast.identifier)
        AST.typecheck(ast.args)
    elseif ast.tag == "VarList" then
        check("VarList","head",identifier_tags)
        check("VarList","tail",{"VarList","Empty"})
        AST.typecheck(ast.head)
        AST.typecheck(ast.tail)
    elseif ast.tag == "AttrbStmt" then
        -- TODO Maybe I shouldn't wrap around a "VarList" node
        check("AttrbStmt","var_list",{"VarList"})
        check("AttrbStmt","expr_list",{"ExprList"})
        AST.typecheck(ast.var_list)
        AST.typecheck(ast.expr_list)
    elseif ast.tag == "Params" then
        check("Params","name_list",{"NameList","Empty"})
        check("Params","vararg",{"VarArgParam","Empty"})
        AST.typecheck(ast.name_list)
        AST.typecheck(ast.vararg)
    elseif ast.tag == "NameList" then
        -- check("NameList","head",{"Name"})
        -- TODO: for now I will allow empty heads... 
        -- I'm doing this because in a LocalDecl or GlobalDecl
        -- I have to have the whole list of attributes, and each attribute
        -- could be either a name or empty, maybe I should create a AttributeList Node
        check("NameList","head",{"Name","Empty"}) 
        check("NameList","tail",{"NameList","Empty"})
        AST.typecheck(ast.head)
        AST.typecheck(ast.tail)
    elseif ast.tag == "VarArgParam" then
        check("VarArgParam","name",{"Name","Empty"})
        AST.typecheck(ast.name)
    elseif ast.tag == "Error" then
        print("[Error] ast node with tag \"Error\"")
    elseif ast.tag == "Field" then
        check("Field","key",{"Name","TableConstructor","TableIndex",
        "FunctionCall","Nil","True","False",
        "Number","String","Elipsis","FuncDef","BinExpr","UnaryExpr",
        "Empty"})
        check("Field","val",expr_tags)
        AST.typecheck(ast.key)
        AST.typecheck(ast.val)
    elseif ast.tag == "FieldList" then
        check("FieldList","head",{"Field"})
        check("FieldList","tail",{"FieldList","Empty"})
        AST.typecheck(ast.head)
        AST.typecheck(ast.tail)
    elseif ast.tag == "LabelStmt" then
        check("LabelStmt","label",{"Name"})
        AST.typecheck(ast.label)
    elseif ast.tag == "BreakStmt" then
        assert(true)
    elseif ast.tag == "GotoStmt" then
        check("GotoStmt","label",{"Name"})
        AST.typecheck(ast.label)
    elseif ast.tag == "DoStmt" then
        check("DoStmt","block",{"Block"})
        AST.typecheck(ast.block)
    elseif ast.tag == "WhileStmt" then
        check("WhileStmt","condition",expr_tags)
        check("WhileStmt","body",{"Block"})
        AST.typecheck(ast.condition)
        AST.typecheck(ast.body)
    elseif ast.tag == "RepeatStmt" then
        check("RepeatStmt","condition",expr_tags)
        check("RepeatStmt","body",{"Block"})
        AST.typecheck(ast.condition)
        AST.typecheck(ast.body)
    elseif ast.tag == "IfStmt" then
        check("IfStmt","condition",expr_tags)
        check("IfStmt","then_branch",{"Block"}) 
        -- TODO Maybe I should try simplifying the else branch?
        check("IfStmt","else_branch",{"Block","Empty","IfStmt"})
        AST.typecheck(ast.condition)
        AST.typecheck(ast.then_branch)
        AST.typecheck(ast.else_branch)
    elseif ast.tag == "True" then
        assert(true)
    elseif ast.tag == "False" then
        assert(true)
    elseif ast.tag == "GlobalDecl" then
        check("GlobalDecl","var_list",{"VarList","Empty"})
        check("GlobalDecl","first_attribute",{"Name","Empty"})
        check("GlobalDecl","attribute_list",{"NameList"})
        check("GlobalDecl","expr_list",{"ExprList","Empty"})
        AST.typecheck(ast.var_list)
        AST.typecheck(ast.first_attribute)
        AST.typecheck(ast.attribute_list)
        AST.typecheck(ast.expr_list)
    elseif ast.tag == "GlobalStar" then
        check("GlobalStar","attribute",{"Name","Empty"})
        AST.typecheck(ast.attribute)
    elseif ast.tag == "LocalDecl" then
        check("LocalDecl","var_list",{"VarList","Empty"})
        check("LocalDecl","first_attribute",{"Name","Empty"})
        check("LocalDecl","attribute_list",{"NameList"})
        check("LocalDecl","expr_list",{"ExprList","Empty"})
        AST.typecheck(ast.var_list)
        AST.typecheck(ast.first_attribute)
        AST.typecheck(ast.attribute_list)
        AST.typecheck(ast.expr_list)
    end
end

AST.print = function(ast,identation)
    identation = identation or 0
    local ident = function()
        io.write(string.rep("\t",identation))
    end
    if ast == nil then io.write("ERROR") return end
    io.write(ast.tag.."(")
    if ast.tag == "FuncDef" then
        AST.print(ast.parlist,identation)
        io.write(", ")
        AST.print(ast.body,identation)
    elseif ast.tag == "TableConstructor" then
        AST.print(ast.fieldlist,identation)
    elseif ast.tag == "BinExpr" then
        io.write(ast.binop)
        io.write(", ")
        AST.print(ast.e1,identation)
        io.write(", ")
        AST.print(ast.e2,identation)
    elseif ast.tag == "UnaryExpr" then
        io.write(ast.unop)
        io.write(", ")
        AST.print(ast.e,identation)
    elseif ast.tag == "ExprList" then
        AST.print(ast.head,identation)
        io.write(", ")
        AST.print(ast.tail,identation)
    elseif ast.tag == "StmtList" then
        io.write("\n")
        ident()
        AST.print(ast.head,identation+1)
        io.write(", ")
        AST.print(ast.tail,identation)
    elseif ast.tag == "Block" then
        AST.print(ast.stmt_list,identation)
        io.write(", ")
        AST.print(ast.retstmt,identation)
    elseif ast.tag == "Chunk" then
        AST.print(ast.block,identation)
    elseif ast.tag == "Number" then
        io.write(ast.val)
    elseif ast.tag == "String" then
        io.write("\""..ast.val.."\"")
    elseif ast.tag == "Name" then
        io.write(ast.identifier)
    elseif ast.tag == "Empty" then
        io.write("")
    elseif ast.tag == "Nil" then
        io.write("")
    elseif ast.tag == "TableIndex" then
        AST.print(ast.identifier,identation)
        io.write(", ")
        AST.print(ast.index)
    elseif ast.tag == "FunctionCall" then
        AST.print(ast.identifier,identation)
        io.write(", ")
        AST.print(ast.args,identation)
    elseif ast.tag == "VarList" then
        AST.print(ast.head,identation)
        io.write(", ")
        AST.print(ast.tail,identation)
    elseif ast.tag == "Var" then
        AST.print(ast.identifier)
    elseif ast.tag == "AttrbStmt" then
        AST.print(ast.var_list,identation)
        io.write(", ")
        AST.print(ast.expr_list,identation)
    elseif ast.tag == "Params" then
        AST.print(ast.name_list,identation)
        io.write(", ")
        AST.print(ast.vararg,identation)
    elseif ast.tag == "NameList" then
        AST.print(ast.head,identation)
        io.write(", ")
        AST.print(ast.tail,identation)
    elseif ast.tag == "VarArgParam" then
        AST.print(ast.name,identation)
    elseif ast.tag == "Error" then
        io.write("")
    elseif ast.tag == "Field" then
        AST.print(ast.key,identation)
        io.write(", ")
        AST.print(ast.val,identation)
    elseif ast.tag == "FieldList" then
        AST.print(ast.head,identation)
        io.write(", ")
        AST.print(ast.tail,identation)
    elseif ast.tag == "LabelStmt" then
        AST.print(ast.label,identation)
    elseif ast.tag == "BreakStmt" then
        io.write("")
    elseif ast.tag == "GotoStmt" then
        AST.print(ast.label,identation)
    elseif ast.tag == "DoStmt" then
        AST.print(ast.block,identation)
    elseif ast.tag == "WhileStmt" then
        AST.print(ast.condition,identation)
        io.write(", ")
        AST.print(ast.body,identation)
    elseif ast.tag == "RepeatStmt" then
        AST.print(ast.body,identation)
        io.write(", ")
        AST.print(ast.condition,identation)
    elseif ast.tag == "IfStmt" then
        AST.print(ast.condition,identation)
        io.write(", then=")
        AST.print(ast.then_branch,identation)
        io.write(", else=")
        AST.print(ast.else_branch,identation)
    elseif ast.tag == "True" then
        io.write("")
    elseif ast.tag == "False" then
        io.write("")
    elseif ast.tag == "GlobalDecl" then
        AST.print(ast.var_list)
        io.write(", ")
        AST.print(ast.first_attribute)
        io.write(", ")
        AST.print(ast.attribute_list)
        io.write(", ")
        AST.print(ast.expr_list)
    elseif ast.tag == "GlobalStar" then
        AST.print(ast.attribute)
    elseif ast.tag == "LocalDecl" then
        AST.print(ast.var_list)
        io.write(", ")
        AST.print(ast.first_attribute)
        io.write(", ")
        AST.print(ast.attribute_list)
        io.write(", ")
        AST.print(ast.expr_list)
    else
        -- should be unreachable
        io.write("[UNHANDLED AST NODE \""..ast.tag.."\"]")
    end

    io.write(")")
end

-- Parser = {curr_tok,next_tok,line,col}
Parser = {}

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
Parser.synchronize = function()
    curr_line = Parser.line
    -- Skip until you find a stmt_list (i.e. a token that is 
    -- either at the start or at the end of a stmt_list)
    while not (
        Parser.peek(";")
    or  Parser.peek("local")
    or  Parser.peek("global")
    or  Parser.peek("function")
    or  Parser.peek("for")
    or  Parser.peek("if")
    or  Parser.peek("repeat")
    or  Parser.peek("while")
    or  Parser.peek("do")
    or  Parser.peek("goto")
    or  Parser.peek("break")
    or  Parser.peek("::")
    or  Parser.peek("NAME")
    or  Parser.peek("(")
    or  Parser.peek("else")
    or  Parser.peek("elseif")
    or  Parser.peek("end")
    or  Parser.peek("until")
    or  Parser.peek("return")
    or  Parser.peek("EOF")) do
        Parser.advance()
    end
    -- If I find something that comes after a stmt_list I also skip that
    if  Parser.peek("else")
    or  Parser.peek("elseif")
    or  Parser.peek("end")
    or  Parser.peek("until")
    or  Parser.peek("return")
    or  Parser.peek("EOF") then
        Parser.advance()
    end
end
Parser.error = function(err_msg,pos)
    if not compiler_config.parser_error_msgs then
        return
    end
    local line = Parser.line
    local col = Parser.col
    if pos == 1 then
        line = Parser.next_line
        col = Parser.next_col
    -- elseif pos == 2 then
    --     local line = Parser.next_next_line
    --     local col = Parser.next_next_col
    end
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
        nice_tag = Parser.nicefy_expected(tag)
        nice_err = Parser.nicefy_received(Parser.curr_tok)
        Parser.error("Expected "..nice_tag..", but "..nice_err.." instead",1)
        return false
    end
end
--[[
    fieldlist ::= field {fieldsep field} [fieldsep]
    field ::= `[` exp `]` `=` exp | Name `=` exp | exp
    fieldsep ::= `,` | `;`
]]
Parser.field = function()
    -- Name `=` exp
    local key,val
    if Parser.peek("NAME") and Parser.peek_next("=") then
        key = AST.String(Parser.curr_tok.val)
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
        key = AST.Empty()
        val = Parser.expr()
    else
        Parser.error("Invalid table field inside constructor")
        return AST.Error()
    end
    return AST.Field(key,val)
end
Parser.fieldlist = function()
    if Parser.peek("}") then
        return AST.Empty()
    elseif 
    -- Name `=` exp
    Parser.peek("NAME") and Parser.peek_next("=") 
    -- `[` exp `]` `=` exp
    or     Parser.peek("[")
    -- expr
    or     Parser.peek("nil") or Parser.peek("false") 
    or     Parser.peek("true") or Parser.peek("NUMBER") 
    or     Parser.peek("not") or Parser.peek("-") 
    or     Parser.peek("#") or Parser.peek("~") 
    or     Parser.peek("STRING") or Parser.peek("...") 
    or     Parser.peek("function") or Parser.peek("NAME") 
    or     Parser.peek("(") or Parser.peek("{") then

        local head = Parser.field()
        local tail = AST.Empty()
        if Parser.peek(",") or Parser.peek(";") then
            Parser.advance() -- Skip "," or ";"
            tail = Parser.fieldlist()
        end
        return AST.FieldList(head,tail)
    end

    Parser.error("Invalid table constructor")
    return AST.Error()
end
--[[
    functiondef ::= function funcbody
    funcbody ::= `(` [parlist] `)` block end
    parlist ::= namelist [`,` varargparam] | varargparam
    varargparam ::= `...` [Name]
    namelist ::= Name {`,` Name}
]]
Parser.varargparam = function()
    Parser.match("...")
    if Parser.peek("NAME") then
        local param_name = Parser.curr_tok.val
        Parser.advance() -- Skip "NAME"
        return AST.VarArgParam(AST.Name(param_name))
    else
        return AST.VarArgParam(AST.Empty())
    end
end
Parser.name_list = function()
    local head = AST.Error()
    local tail = AST.Empty()
    if Parser.peek("NAME") then
        head = AST.Name(Parser.curr_tok.val)
    end
    Parser.match("NAME")
    -- I need to check the next one because it could be a "..."
    if Parser.peek(",") and Parser.peek_next("NAME") then
        Parser.advance() -- Skip ","
        tail = Parser.name_list()
    end
    return AST.NameList(head,tail)
end
Parser.parlist = function()
    -- TODO
    local name_list = AST.Empty()
    local varargparam = AST.Empty()
    if Parser.peek("NAME") then
        name_list = Parser.name_list()
        if Parser.peek(",") then
            Parser.advance() -- Skip ","
            if Parser.peek("...") then 
                varargparam = Parser.varargparam()
            else
                Parser.error("Invalid Function Parameter")
            end
        end
    elseif Parser.peek("...") then
        varargparam = Parser.varargparam()       
    end
    return AST.Params(name_list,varargparam)
end
--[[
    prefixexp ::= Name | 
                  prefixexp `[` exp `]` | 
                  prefixexp `.` Name | 
                  prefixexp args | 
                  prefixexp `:` Name args

    args ::=  `(` [explist] `)` | tableconstructor | LiteralString
]]
Parser.args = function()
    if Parser.peek("(") then
        Parser.advance() -- skip "("
        if Parser.peek(")") then
            Parser.advance()
            return AST.Empty()
        end
        local args = Parser.expr_list()
        Parser.match(")")
        return args
    elseif Parser.peek("{") then
        Parser.advance() -- skip "{"
        local fieldlist = Parser.fieldlist()
        if not Parser.match("}") then
            Parser.error("Unterminated table constructor")
            return AST.Error()
        end
        return AST.ExprList(
            AST.TableConstructor(fieldlist),
            AST.Empty()
        )
    elseif Parser.peek("STRING") then
        local val = Parser.curr_tok.val
        Parser.advance()
        return AST.ExprList(
            AST.String(val),
            AST.Empty()
        )
    else
        Parser.error(
        "Expected arguments for a function or method, "..
        "but "..Parser.nicefy_received(Parser.curr_tok).." instead",1)
        return AST.Error()
    end
end
Parser.funcbody = function()
    Parser.match("(")
    local parlist = Parser.parlist()
    Parser.match(")")
    local body = Parser.block()
    Parser.match("end")
    return AST.FuncDef(parlist,body)
end
Parser.prefixexpr = function()
    local identifier = AST.Error()
    if Parser.peek("(") then
        Parser.advance() -- Skip "("
        identifier = Parser.expr()
        Parser.match(")")
    elseif Parser.peek("NAME") then
        identifier = AST.Name(Parser.curr_tok.val)
        Parser.advance() -- Skip "NAME"
    else
        Parser.error("Expected a prefixed expression, but"
        ..Parser.nicefy_received(Parser.curr_tok).." instead")
    end
    while Parser.peek("[")
    or    Parser.peek(".")
    or    Parser.peek(":")
    or    Parser.peek("(")
    or    Parser.peek("{")
    or    Parser.peek("STRING") do
        local tok = Parser.curr_tok
        if tok.tag == "[" then
            Parser.advance()
            local index = Parser.expr()
            identifier = AST.TableIndex(identifier,index)
            Parser.match("]")
        elseif tok.tag == "." then
            Parser.advance()
            local field=AST.Error()
            if Parser.peek("NAME") then
                field = Parser.curr_tok.val
            end
            Parser.match("NAME")
            identifier = AST.TableIndex(identifier,AST.String(field))
        elseif tok.tag == ":" then
            Parser.advance()
            local method_name=AST.Error()
            if Parser.peek("NAME") then
                method_name = Parser.curr_tok.val
            end
            Parser.match("NAME")
            -- obj:m(a,b,c,...)
            -- is equivalent to
            -- obj.m(obj,a,b,c,...)
            -- which is equivalent to
            -- obj["m"](obj,a,b,c,...)

            local caller = AST.TableIndex(identifier,AST.String(method_name))
            -- identifier is obj
            -- caller is obj["m"]
            local args = Parser.args()
            -- args is (a,b,c,...), we have to append obj to the start
            args = AST.ExprList(identifier,args)
            -- args is now (obj,a,b,c,...)
            identifier = AST.FunctionCall(caller,args)
        elseif tok.tag == "("
        or     tok.tag == "{" 
        or     tok.tag == "STRING" then
            identifier = AST.FunctionCall(identifier,Parser.args())
        end
    end
    return identifier
end

Parser.expr_element = function()
    if Parser.peek("nil") then
        Parser.advance()
        return AST.Nil()
    elseif Parser.peek("false") then
        Parser.advance()
        return AST.False()
    elseif Parser.peek("true") then
        Parser.advance()
        return AST.True()
    elseif Parser.peek("NUMBER") then
        local val = Parser.curr_tok.val
        Parser.advance()
        return AST.Number(val)
    elseif Parser.peek("STRING") then
        local val = Parser.curr_tok.val
        Parser.advance()
        return AST.String(val)
    elseif Parser.peek("...") then
        Parser.advance()
        return AST.Elipsis()
    elseif Parser.peek("function") then
        Parser.advance() -- Skip "function"
        return Parser.funcbody()
    elseif Parser.peek("NAME") or Parser.peek("(") then
        return Parser.prefixexpr()
    elseif Parser.peek("{") then
        Parser.advance() -- skip "{"
        local fieldlist = Parser.fieldlist()
        if not Parser.match("}") then
            Parser.error("Unterminated table constructor")
            return AST.Error()
        end
        return AST.TableConstructor(fieldlist)
    else
        Parser.error(
            "Expected an expression, but "
            ..Parser.nicefy_received(Parser.curr_tok).." instead",1)        
        return AST.Error()
    end
end
--[[
.. and ^ are right associative, the rest is left associative
    expr1 ::= expr2 "or" expr1 | expr2
    expr2 ::= expr3 "and" expr2 | expr3
    expr3 ::= expr4 "<"  expr3 | 
              expr4 "<=" expr3 | 
              expr4 ">"  expr3 | 
              expr4 ">=" expr3 | 
              expr4 "==" expr3 | 
              expr4 "~=" expr3 | expr4
    expr4 ::= expr5 "|" expr4 | expr5
    expr5 ::= expr6 "~" expr5 | expr6
    expr6 ::= expr7 "&" expr6 | expr7
    expr7 ::= expr8 "<<" expr7 | expr8 ">>" expr7 | expr8
    expr8 ::= expr9 ".." expr8 | expr9
    expr9 ::= expr10 "-" expr9 | expr10 "+" expr9 | expr10
    expr10 ::= expr11 "*" expr10 | expr11 "/" expr10 | 
               expr11 "//" expr10 | expr11 "%" expr10 | expr11
    expr11 ::= "-" expr11 | "not" expr11 | 
               "#" expr11 | "~" expr11   | expr12 
    expr12 ::= expr_element "^" expr12 | expr_element
    expr_element ::= nil | false | true | 
               Numeral | LiteralString | "..."
               functiondef | tableconstructor

]]
Parser.expr12 = function()
    local e1 = Parser.expr_element()
    if Parser.peek("^") then
        Parser.advance() -- skip "..""
        e2 = Parser.expr11()
        e1 = AST.BinExpr("^",e1,e2)
    end
    
    return e1
end
Parser.expr11 = function()
    if Parser.peek("-")
    or Parser.peek("not")
    or Parser.peek("#")
    or Parser.peek("~") then
        local unop = Parser.curr_tok.tag
        Parser.advance()
        local e = Parser.expr11()
        return AST.UnaryExpr(unop,e)
    end
    
    return Parser.expr12()
end
Parser.expr10 = function()
    local e1 = Parser.expr11()
    while Parser.peek("*")
    or    Parser.peek("/") 
    or    Parser.peek("//") 
    or    Parser.peek("%") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr11()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr9 = function()
    local e1 = Parser.expr10()
    while Parser.peek("+")
    or    Parser.peek("-") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr10()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr8 = function()
    local e1 = Parser.expr9()
    if Parser.peek("..") then
        Parser.advance() -- skip "..""
        e2 = Parser.expr8()
        e1 = AST.BinExpr("..",e1,e2)
    end
    
    return e1
end
Parser.expr7 = function()
    local e1 = Parser.expr8()
    while Parser.peek("<<") 
    or    Parser.peek(">>") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr8()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr6 = function()
    local e1 = Parser.expr7()
    while Parser.peek("&") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr7()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr5 = function()
    local e1 = Parser.expr6()
    while Parser.peek("~") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr6()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr4 = function()
    local e1 = Parser.expr5()
    while Parser.peek("|") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr5()
        e1 = AST.BinExpr(binop,e1,e2)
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
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr4()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr2 = function()
    local e1 = Parser.expr3()
    while Parser.peek("and") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr3()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end
Parser.expr = function()
    local e1 = Parser.expr2()
    while Parser.peek("or") do
        local binop = Parser.curr_tok.tag
        Parser.advance() -- skip binop
        local e2 = Parser.expr2()
        e1 = AST.BinExpr(binop,e1,e2)
    end
    
    return e1
end

Parser.expr_list = function()
    local head = Parser.expr()
    local tail = AST.Empty()
    if Parser.peek(",") then
        Parser.advance() -- skip ","
        -- Im using recursion here... but maybe I should use a loop
        -- depends if I want to nestle on the left or on the right
        -- TODO: think harder about this
        tail = Parser.expr_list()
    end
    return AST.ExprList(head,tail)
end

--[[
chunk ::= block

block ::= stmts [retstat] | [retstat] 

stmts ::= "Empty" | stmt stmts

stmt ::=  `;` | 
        varlist `=` explist | 
        functioncall | 
        label | 
        break | 
        goto Name | 
        do block end | 
        while exp do block end | 
        repeat block until exp | 
        if exp then block {elseif exp then block} [else block] end | 
        for Name `=` exp `,` exp [`,` exp] do block end | 
        for namelist in explist do block end | 
        function funcname funcbody | 
        local function Name funcbody | 
        global function Name funcbody | 
        local attnamelist [`=` explist] | 
        global attnamelist [`=` explist] | 
        global [attrib] `*`

retstat ::= return [explist] [`;`]

varlist ::= var {`,` var}

var ::=  Name | prefixexp `[` exp `]` | prefixexp `.` Name 

prefixexp ::= var | functioncall | `(` exp `)`

attnamelist ::=  [attrib] Name [attrib] {`,` Name [attrib]}

attrib ::= `<` Name `>`
]]
Parser.var = function()
    if not Parser.peek("NAME") then
        Parser.error(
            "Expected a variable name, but "
            ..Parser.nicefy_received(Parser.curr_tok).." instead")
        return AST.Error()
    end
    local identifier = Parser.prefixexpr()
    if Parser.peek("[") then
        Parser.advance()
        local index = Parser.expr()
        identifier = AST.TableIndex(identifier,index)
        Parser.match("]")
    elseif Parser.peek(".") then
        Parser.advance()
        local field=AST.Error()
        if Parser.peek("NAME") then
            field = Parser.curr_tok.vak
        end
        Parser.match("NAME")
        identifier = AST.TableIndex(identifier,AST.String(field))
    end
    return identifier
end
Parser.var_list = function()
    local head = Parser.var()
    local tail = {tag="Empty"}
    if Parser.peek(",") then
        Parser.advance() -- skip ","
        tail = Parser.var_list()
    end
    return AST.VarList(head,tail)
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
    local else_branch = AST.Empty()
    if Parser.peek("elseif") then
        else_branch = Parser.elseifstmt()
    elseif Parser.peek("else") then
        else_branch = Parser.elsestmt()
    end
    return AST.IfStmt(
        condition,
        then_branch,
        else_branch
    ) 
end
Parser.ifstmt = function()
    Parser.match("if")
    local condition = Parser.expr()
    Parser.match("then")
    local then_branch = Parser.block()
    local else_branch = AST.Empty()
    if Parser.peek("elseif") or Parser.peek("else") then
        else_branch = Parser.elseifstmt()
    end
    Parser.match("end")
    return AST.IfStmt(condition,then_branch,else_branch)
end
Parser.attribute = function()
    Parser.match("<")
    local attribute = AST.Error()
    if Parser.peek("NAME") then
        attribute = AST.Name(Parser.curr_tok.val)
    end
    Parser.match("NAME")
    Parser.match(">")
    return attribute
end
Parser.stmt = function()
    if Parser.peek("::") then
        Parser.match("::")
        local label = AST.Error()
        if Parser.peek("NAME") then
            label = AST.LabelStmt(AST.Name(Parser.curr_tok.val))
        end
        Parser.match("NAME") -- Skip "NAME"
        Parser.match("::")
        return label
    elseif Parser.peek("break") then
        Parser.advance()
        return AST.BreakStmt()
    elseif Parser.peek("goto") then
        Parser.advance() -- Skip "goto"
        local goto_stmt
        if Parser.peek("NAME") then
            goto_stmt = AST.GotoStmt(AST.Name(Parser.curr_tok.val))
        end
        Parser.match("NAME")
        return goto_stmt
    elseif Parser.peek("do") then
        Parser.advance() -- Skip "do"
        local block = Parser.block()
        Parser.match("end")
        return AST.DoStmt(block)
    elseif Parser.peek("while") then
        Parser.advance() -- Skip "while"
        local condition = Parser.expr()
        Parser.match("do")
        local body = Parser.block()
        Parser.match("end")
        return AST.WhileStmt(condition,body)
    elseif Parser.peek("repeat") then
        Parser.advance() -- Skip "repeat"
        local body = Parser.block()
        Parser.match("until")
        local condition = Parser.expr()
        return AST.RepeatStmt(body,condition)
    elseif Parser.peek("if") then
        return Parser.ifstmt()
    elseif Parser.peek("for") then
        -- TODO implement for loops. Tip: use while!
        -- for i=fst,lst,inc do body end
        -- is converted to
        -- do local i=fst while i<=lst do body;i = i + inc end end
        Parser.advance() -- Skip "for"
        if Parser.peek("NAME") and Parser.peek_next("=") then
            local idx = AST.Name(Parser.curr_tok.val)
            Parser.advance() -- Skip "NAME"
            Parser.advance() -- Skip "="
            local fst = Parser.expr()
            Parser.match(",")
            local lst = Parser.expr()
            local inc = AST.Number(1)
            if Parser.peek(",") then
                Parser.advance() -- Skip ","
                inc = Parser.expr()
            end
            if not Parser.match("do") then
                Parser.error("Expected \"do\" after for loop header, but "
                ..Parser.nicefy_received(Parser.curr_tok))
            end
            local body = Parser.block()
            if not Parser.match("end") then
                Parser.error("Unclosed for loop")
            end
            -- (inc > 0 and idx <= lst) or (inc <=0 and idx >= fst)
            local condition = AST.BinExpr(
                "or",
                AST.BinExpr(
                    "and",
                    AST.BinExpr(">",inc,AST.Number(0)),
                    AST.BinExpr("<=",idx,lst)
                ),
                AST.BinExpr(
                    "and",
                    AST.BinExpr("<=",inc,AST.Number(0)),
                    AST.BinExpr(">=",idx,lst)
                )
            )
            inc = AST.ExprList(AST.BinExpr("+",idx,inc),AST.Empty())
            idx = AST.VarList(idx,AST.Empty())
            fst = AST.ExprList(fst,AST.Empty())

            local new_body = AST.Block(
                AST.concat_lists(body.stmt_list,AST.StmtList(AST.AttrbStmt(idx,inc),AST.Empty())),
                body.retstmt
            )
            
            return AST.DoStmt(AST.Block(
            AST.StmtList(AST.LocalDecl(idx,AST.Empty(),AST.NameList(AST.Empty(),AST.Empty()),fst),
            AST.StmtList(AST.WhileStmt(condition,new_body),
            AST.Empty()
            ))    
            ,AST.Empty()))            
        elseif Parser.peek("NAME") then
            Parser.error("For Loops not yet implemented")
            Parser.advance()
        else
            Parser.error("Invalid for loop iterator")
            return AST.Error()
        end
        return AST.Error()
    elseif Parser.peek("function") then
        Parser.advance() -- Skip "function"
        local identifier = AST.Error()
        if Parser.peek("NAME") then
            identifier = AST.Name(Parser.curr_tok.val)
        end
        Parser.match("NAME")
        local funcdef = Parser.funcbody()
        -- tranlates: 
        -- function foo() body end
        -- to:
        -- foo = function() body end
        return AST.AttrbStmt(
            AST.VarList(identifier,AST.Empty()), --LHS
            AST.ExprList(funcdef,AST.Empty()) --RHS
        )
    elseif Parser.peek("local") then
        Parser.advance() -- Skip "local"
        if Parser.peek("function") then
            Parser.advance() -- Skip "function"
            local identifier = AST.Error()
            if Parser.peek("NAME") then
                identifier = AST.Name(Parser.curr_tok.val)
            end
            Parser.match("NAME")
            local funcdef = Parser.funcbody()
            -- translates: 
            -- local function foo() body end
            -- to:
            -- local foo; foo = function() body end
            local var_list = AST.VarList(identifier,AST.Empty())
            local attrb_stmt = AST.AttrbStmt(
                var_list, --LHS
                AST.ExprList(funcdef,AST.Empty()) --RHS
            )
            return AST.StmtList(
                --          variables          attributes                               initial values
                AST.LocalDecl(var_list,AST.Empty(),AST.NameList(AST.Empty(),AST.Empty()),AST.Empty()),
                AST.StmtList(attrb_stmt,AST.Empty())
            )
        elseif Parser.peek("<") or Parser.peek("NAME") then
            local var_list = AST.Empty()
            local first_attribute = AST.Empty()
            local attribute_list = AST.Empty()
            if Parser.peek("<") then
                first_attribute = Parser.attribute()
            end
            repeat
                if Parser.peek(",") then Parser.advance() end
                local identifier = AST.VarList(AST.Error(),AST.Empty())
                if Parser.peek("NAME") then
                    identifier = AST.VarList(AST.Name(Parser.curr_tok.val),AST.Empty())
                end
                Parser.match("NAME")
                local attribute = AST.NameList(AST.Empty(),AST.Empty())
                if Parser.peek("<") then
                    attribute = AST.NameList(Parser.attribute(),AST.Empty())
                end
                var_list = AST.concat_lists(var_list,identifier)
                attribute_list = AST.concat_lists(attribute_list,attribute)
            until not Parser.peek(",")

            if not Parser.peek("=") then
                return AST.LocalDecl(
                    var_list,first_attribute,attribute_list,AST.Empty()
                )
            end

            Parser.match("=")

            return AST.LocalDecl(
                var_list,first_attribute,attribute_list,Parser.expr_list()
            )
        else
            Parser.error(
                "Expected a variable or a function declaration"..
                " after \"local\", but "
                ..nicefy_received(Parser.curr_tok).." instead")
        end

        return AST.Error()
    elseif Parser.peek("global") then
        Parser.advance() -- Skip "global"
        if Parser.peek("function") then
            Parser.advance() -- Skip "function"
            local identifier = AST.Error()
            if Parser.peek("NAME") then
                identifier = AST.Name(Parser.curr_tok.val)
            end
            Parser.match("NAME")
            local funcdef = Parser.funcbody()
            -- translates: 
            -- global function foo() body end
            -- to:
            -- global foo; foo = function() body end
            local var_list = AST.VarList(identifier,AST.Empty())
            local attrb_stmt = AST.AttrbStmt(
                var_list, --LHS
                AST.ExprList(funcdef,AST.Empty()) --RHS
            )
            return AST.StmtList(
                --          variables          attributes                               initial values
                AST.GlobalDecl(var_list,AST.Empty(),AST.NameList(AST.Empty(),AST.Empty()),AST.Empty()),
                AST.StmtList(attrb_stmt,AST.Empty())
            )
        elseif Parser.peek("*") then
            return AST.GlobalStar(AST.Empty())
        elseif Parser.peek("<") or Parser.peek("NAME") then
            local var_list = AST.Empty()
            local first_attribute = AST.Empty()
            local attribute_list = AST.Empty()
            if Parser.peek("<") then
                first_attribute = Parser.attribute()
                if Parser.peek("*") then
                    Parser.advance()
                    return AST.GlobalStar(first_attribute)
                end
            end
            repeat
                if Parser.peek(",") then Parser.advance() end
                local identifier = AST.VarList(AST.Error(),AST.Empty())
                if Parser.peek("NAME") then
                    identifier = AST.VarList(AST.Name(Parser.curr_tok.val),AST.Empty())
                end
                Parser.match("NAME")
                local attribute = AST.NameList(AST.Empty(),AST.Empty())
                if Parser.peek("<") then
                    attribute = AST.NameList(AST.attribute(),AST.Empty())
                end
                var_list = AST.concat_lists(var_list,identifier)
                attribute_list = AST.concat_lists(attribute_list,attribute)
            until not Parser.peek(",")

            if not Parser.peek("=") then
                return AST.GlobalDecl(
                    var_list,first_attribute,attribute_list,AST.Empty()
                )
            end

            Parser.match("=")

            return AST.GlobalDecl(
                var_list,first_attribute,attribute_list,Parser.expr_list()
            )
        else
            Parser.error(
                "Expected a variable or a function declaration"..
                " after \"local\", but "
                ..nicefy_received(Parser.curr_tok).." instead")
        end
        return AST.Error()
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
        local identifier = Parser.prefixexpr()
        local var_list = AST.VarList(identifier,AST.Empty())
        if Parser.peek(",") then
            Parser.advance() -- Skip ","
            var_list = AST.VarList(identifier,Parser.var_list())
        end
        if Parser.peek("=") then
            Parser.advance() -- Skip "="
            local expr_list = Parser.expr_list()
            return AST.AttrbStmt(var_list,expr_list)
        end
        return identifier
    else
        Parser.error("Invalid Statement")
        return AST.Error()
    end
end
Parser.stmt_list = function()
    local stmts
    if Parser.peek(";") then
        -- ; is a special case, when I see it, just skip it
        Parser.advance()
        return Parser.stmt_list()
    elseif Parser.peek("local")
    or     Parser.peek("global")
    or     Parser.peek("function")
    or     Parser.peek("for")
    or     Parser.peek("if")
    or     Parser.peek("repeat")
    or     Parser.peek("while")
    or     Parser.peek("do")
    or     Parser.peek("goto")
    or     Parser.peek("break")
    or     Parser.peek("::")
    or     Parser.peek("NAME")
    or     Parser.peek("(")
    then
        local stmt = Parser.stmt()
        -- for syntatic sugaring reasons, Parser.stmt() 
        -- could return a StmtList
        -- so we concatenate instead in that case
        -- assuring that every head is a single stmt
        if stmt.tag == "StmtList" then
            stmts = AST.concat_lists(stmt,Parser.stmt_list())
        else
            stmts = AST.StmtList(stmt,Parser.stmt_list())
        end
    
    -- Here I need to check wether the following token is a follow(stmt)
    -- i.e. If the following token is a token that can legally come after
    -- a stmt. We do it so we can catch errors like stmts starting with
    -- illegal tokens, like 1() or "some_string"[idx] = 1

    -- Obs: in lua if the illegal stuff is surrounded by parenthesis it's
    -- not a parser error, but a runtime one (whenever that code is reached).
    -- so (1+1)("func_arg") is a totally legal functioncall stmt from the 
    -- parser's perspective
    elseif 
       Parser.peek("else")
    or Parser.peek("elseif")
    or Parser.peek("end")
    or Parser.peek("until")
    or Parser.peek("return")
    or Parser.peek("EOF")  then
        stmts = AST.Empty()
    else
        Parser.error("Expected a statement, but "..
        Parser.nicefy_received(Parser.curr_tok).." instead",1)
        -- io.write("[DEBUG]: ")
        -- AST.print(stmts)
        -- print(", "..Parser.curr_tok.tag)
        -- keep on parsing the list
        Parser.advance()
        stmts = AST.StmtList(AST.Error(),Parser.stmt_list())
        -- io.write("[DEBUG]: stmts now: ")
        -- AST.print(stmts)
    end
    
    return stmts
end
Parser.block = function()
    local stmt_list = Parser.stmt_list() 
    
    local retstmt = AST.Empty()
    if Parser.peek("return") then
        Parser.advance() -- Skip "return"
        -- if there is an expression, that is the return value
        -- otherwise, just return nothing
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
        or Parser.peek("...") 
        or Parser.peek("function") 
        or Parser.peek("NAME")
        or Parser.peek("{") then
            retstmt = Parser.expr_list()
        else
            retstmt = AST.Empty()
        end
    end
    if Parser.peek(";") then
        Parser.advance() -- Skip ";"
    end
    return AST.Block(stmt_list,retstmt)
end

Parser.chunk = function()
    chunk = AST.Chunk(Parser.block())
    Parser.match("EOF")
    return chunk 

end

Parser.init = function()
    Parser.line = Lexer.start_line
    Parser.col = Lexer.start_col
    Parser.curr_tok = Lexer.get_token() or Lexer.Token("Error")
    Parser.next_line = Lexer.start_line
    Parser.next_col = Lexer.start_col
    Parser.next_tok = Lexer.get_token() or Lexer.Token("Error")
end


runtime_error = function(err_msg)
    print("[RUNTIME ERROR]: "..err_msg)
    os.exit(0)
end
check_number = function(val)
    val_as_number = tonumber(val)
    if val == nil then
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
AST.eval = function(node,env)
    env = env or {}
    if     node.tag == "TableConstructor" then
        local tab = {}
        local field_list = node.fieldlist
        local array_len = 0 
        while field_list.tag ~= "Empty" do
            local head = field_list.head
            if head.key.tag == "Empty" then
                tab[array_len+1] = AST.eval(head.val,env)
                array_len = array_len+1
            else
                local key = AST.eval(head.key,env)
                local val = AST.eval(head.val,env)
                tab[key] = val
            end
            field_list = field_list.tail
        end
        return tab
    elseif node.tag == "Name" then
        return env[node.identifier]
    elseif node.tag == "TableIndex" then
        local tab = AST.eval(node.identifier,env)
        if tab == nil then
            runtime_error("Attempted to index a nil value")
        end
        local index = AST.eval(node.index,env) 
        return tab[index]        
    elseif node.tag == "FunctionCall" then
        local func = AST.eval(node.identifier,env)
        if func == nil then
            runtime_error("Attempted to call a nil value")
        end
        -- I have to rasterize the list to a default
        -- Lua list and use the unpack method in order
        -- to call a function with a varying number of 
        -- arguments
        local args = {}
        local arg_list = node.args
        while arg_list.tag ~= "Empty" do
            local head = arg_list.head
            args[#args+1] = AST.eval(head,env)
            arg_list = arg_list.tail
        end
        return func(table.unpack(args))
    elseif node.tag == "Nil" then
        return nil
    elseif node.tag == "True" then
        return true
    elseif node.tag == "False" then
        return false
    elseif node.tag == "Number" then
        return node.val
    elseif node.tag == "String" then
        return node.val
 -- elseif node.tag == "FuncDef" then
 --     Lambda are not supported in 
 --     the eval function, because it would
 --     require evaluation of the whole language
 --     in order to build the function body
    elseif node.tag == "BinExpr" then
        local binop = node.binop
        if     binop == "+" then
            return check_number(AST.eval(node.e1,env))+check_number(AST.eval(node.e2,env)) 
        elseif binop == "-" then
            return check_number(AST.eval(node.e1,env))-check_number(AST.eval(node.e2,env)) 
        elseif binop == "*" then
            return check_number(AST.eval(node.e1,env))*check_number(AST.eval(node.e2,env))             
        elseif binop == "/" then
            local e1 = check_number(AST.eval(node.e1,env))
            local e2 = check_number(AST.eval(node.e2,env))  
            if e2 == 0 then
                runtime_error("Attempted to perform "..e1..binop..e2)
            end
            return e1/e2
        elseif binop == "//" then
            local e1 = check_number(AST.eval(node.e1,env))
            local e2 = check_number(AST.eval(node.e2,env))  
            if e2 == 0 then
                runtime_error("Attempted to perform "..e1..binop..e2)
            end
            return e1//e2
        elseif binop == "^" then
            return check_number(AST.eval(node.e1,env))^check_number(AST.eval(node.e2,env))             
        elseif binop == "%" then
            local e1 = check_number(AST.eval(node.e1,env))
            local e2 = check_number(AST.eval(node.e2,env))  
            if e2 == 0 then
                runtime_error("Attempted to perform "..e1..binop..e2)
            end
            return e1%e2
        elseif binop == "&" then
            return check_integral(AST.eval(node.e1,env))&check_integral(AST.eval(node.e2,env))
        elseif binop == "~" then
            return check_integral(AST.eval(node.e1,env))~check_integral(AST.eval(node.e2,env))
        elseif binop == "|" then
            return check_integral(AST.eval(node.e1,env))|check_integral(AST.eval(node.e2,env))
        elseif binop == ">>" then
            return check_integral(AST.eval(node.e1,env))>>check_integral(AST.eval(node.e2,env))
        elseif binop == "<<" then
            return check_integral(AST.eval(node.e1,env))<<check_integral(AST.eval(node.e2,env))
        elseif binop == ".." then
            local e1 = AST.eval(node.e1,env) 
            local e2 = AST.eval(node.e2,env) 
            if (type(e1) ~= "number" and type(e1) ~= "string")
            or (type(e2) ~= "number" and type(e2) ~= "string") then
                local wrong_type
                if type(e1) == "string" then
                    wrong_type = type(e2)
                else
                    wrong_type = type(e1)
                end
                runtime_error("Attempted to concatenate a "..wrong_type.." value")
            end
            return e1..e2
        elseif binop == "<" then
            return check_number(AST.eval(node.e1,env))<check_number(AST.eval(node.e2,env))
        elseif binop == "<=" then
            return check_number(AST.eval(node.e1,env))<=check_number(AST.eval(node.e2,env))
        elseif binop == ">" then
            return check_number(AST.eval(node.e1,env))>check_number(AST.eval(node.e2,env))
        elseif binop == ">=" then
            return check_number(AST.eval(node.e1,env))>=check_number(AST.eval(node.e2,env))
        elseif binop == "==" then
            return AST.eval(node.e1,env)==AST.eval(node.e2,env)
        elseif binop == "~=" then
            return AST.eval(node.e1,env)~=AST.eval(node.e2,env)
        elseif binop == "and" then
            return AST.eval(node.e1,env) and AST.eval(node.e2,env)
        elseif binop == "or" then
            return AST.eval(node.e1,env) or AST.eval(node.e2,env)
        end
    elseif node.tag == "UnaryExpr" then
        local unop = node.unop
        if     unop == "-" then
            return -check_number(AST.eval(node.e,env))
        elseif unop == "not" then
            kkk = 1
            return not AST.eval(node.e,env)
        elseif unop == "#" then
            local val = AST.eval(node.e,env)
            if type(val) ~= "table" then
                runtime_error("Attempted to get length of "..type(val).." value")
            end
            return # val
        elseif unop == "~" then
            return ~ check_integral(AST.eval(node.e,env))
        end
    else
        print("Couldn't parse a expression")
    end
end

Generator = {}

--[[
All IR instructions:
    
    ADD ; SUB ; MUL ; MOD ; SIZ ; NOT ; AND ; OR ;
    BNEG ; BXOR ; BAND ; BOR ; CAT ; POW ;

    GETLOCAL n ; SETLOCAL n ; GETGLOBAL n; SETGLOBAL n; 

    NUMBER n; SETCONST k; GETCONST n ; 
]]

Generator.init = function()
    Generator.env = {}
    Generator.consts = {}
    Generator.cmds = {}
end

Generator.new = function(cmd_name,arg1,arg2,arg3)
    local instruction = cmd_name
    if arg1 ~= nil then
        instruction = instruction.." "..arg1
    end
    if arg2 ~= nil then
        instruction = instruction.." "..arg2
    end
    if arg3 ~= nil then
        instruction = instruction.." "..arg3
    end
    Generator.cmds[#Generator.cmds+1] = instruction

end
Generator.error = function(err_msg)
    print("[CODEGEN ERROR] "..err_msg)
    Generator.new("INVALID")
end
Generator.LocalDecl = function(node)
    if node.var_list.tail.tag ~= "Empty" then
        Generator.error("Multiple attribution is not yet implemented")
    end
    -- TODO: for now I'm ignoring attribute list, maybe implement this later
    if node.expr_list == "Empty" then
        Generator.new("NULL")
    else
        Generator.gen(node.expr_list)
    end
    Generator.gen(node.var_list.head)

end
--[[

TODO: what to do here?
local x = 10+5
local y = x + 1
number 10
number 5
add
getlocal 1 ???


]]

Generator.gen = function(node)
    if     node.tag == "Error" then
        Generator.error("Tried Generating code "..
        "after a Parse or Syntax Error has ocurred")
    elseif node.tag == "TableConstructor" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Name" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "TableIndex" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "FunctionCall" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Nil" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "True" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "False" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Number" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "String" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Elipsis" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "FuncDef" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "BinExpr" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "UnaryExpr" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "ExprList" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Empty" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "VarList" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "AttrbStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "StmtList" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Block" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Chunk" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Params" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "NameList" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "VarArgParam" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Field" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "FieldList" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "LabelStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "Break" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "GotoStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "DoStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "WhileStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "RepeatStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "IfStmt" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "GlobalDecl" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "GlobalDecl" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "GlobalStar" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
    elseif node.tag == "LocalDecl" then
        Generator.error("Code Generation for "..
        "AST Nodes with tag "..node.tag..
        "are not yet implemented")
        Generator.LocalDecl(node)
    else
        Generator.error("Invalid Instruction Found"..
        "near an AST Node with tag "..node.tag)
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
        
        Supresses Parser output, i.e. the AST

    -ex or --eval_expression:default false
        Lexes, Parses and Evaluates a single expression.

]]
function handle_flags(start)
    local get_handler = {}
    local make_entry = function(field,value,flag_list)
        for i=1,#flag_list do
            local flag = flag_list[i]
            get_handler[flag] = function() compiler_config[field] = value end
        end
    end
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
    create_flag("eval_expression","ex")

    for i=start,#arg do
        local handle = get_handler[arg[i]]
        if handle then
            handle()
        else
            print("Unavailable flag: "..arg[i])
            print("Try using -h")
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
        print("\n\n=============================\n\n")
        while true do
            tok = Lexer.get_token()
            
            Lexer.print_token(tok)

            if tok and tok.tag == "EOF" then
                break
            end

        end
        print("\n=============================\n")
        Lexer.init(file_name)
    end
    Parser.init()

    local ast
    if compiler_config.eval_expression then
        ast = Parser.expr()
        if not Parser.match("EOF") then
            return
        end
        print(AST.eval(ast,env))
    else
        ast = Parser.chunk() 
    end

    if not compiler_config.parser_quiet then
        print("\n\n=============================\n\n")
        AST.print(ast)
        print("\n\n=============================\n\n")
    end
end

main()