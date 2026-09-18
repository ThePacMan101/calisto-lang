dofile "calisto.lua"

config = {}

-- default config for automated testing suite
-- otherwise, default config has both flags turned off
config.supress_error_msgs = false
config.stop_at_error  = true
config.lexer_quiet  = true
config.parser_quiet  = false
config.should_typecheck  = false

default_tests = {
    "tests/lista1-1.txt",
    "tests/lista1-2.txt",
    "tests/longexpr.txt",
    "tests/exprs.txt",
    "tests/stmts.txt",
    "tests/empty.txt",
    "tests/wrongstmt.txt",
    "tests/unfinishedparen.txt",
    "tests/fieldlist.txt",
    "tests/goto.txt",
    "tests/loops.txt",
    "tests/prog.txt",
    "tests/semicolonstmt.txt",
    "tests/functions.txt",
    "tests/globalslocals.txt",
    "tests/ifs.txt"
}

help_msg = [[

Usage:
    - "lua test.lua <list of test files>" 
    - an empty list runs all tests in the test/ directory

Flags:
    -default: turns all flags off, use first to turn other flags on afterwards
    -lexer_quiet: supress lexer token output, use in combination with -default to print only lexing error messages
    -parser_quiet: supress parser AST output, use in combination with -default to print only parsing error messages
    -lexer_supress_error_msgs: supress error messages coming from the Lexer
    -lexer_stop_at_error: stop lexing upon finding an error
    -should_typecheck: Parser should run a typechecker to verify AST nodes are of the expected types
]]

j = 0
tests = {}
for i=1,#arg do
    if string.match(arg[i],"^%-") then 
        if arg[i] == "-help" then
            print(help_msg)
            return;
        elseif arg[i] == "-default" then
            config = {}
        elseif arg[i] == "-lexer_quiet" then
            config.lexer_quiet = true
        elseif arg[i] == "-parser_quiet" then
            config.parser_quiet = true
        elseif arg[i] == "-lexer_supress_error_msgs" then
            config.supress_error_msgs = true
        elseif arg[i] == "-lexer_stop_at_error" then
            config.stop_at_error = true
        elseif arg[i] == "-should_typecheck" then
            config.should_typecheck = true
        else
            print("Unknown flag: "..arg[i])
            return
        end

        j = j + 1
    else
        tests[i-j] = arg[i]
    end
end

if #tests == 0 then
    tests = default_tests
end


for _,test in pairs(tests) do
    print("============================================================")
    print("============================================================")
    print("Testing for \""..test.."\"\n")
    Parser.test(test,config)
    print("\n\n\n")
end
