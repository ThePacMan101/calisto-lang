# Compiladores - Entrega 4

#### Lucas Pimentel Alves da Costa
#### 123168690

São 4 arquivos:
 * `calisto.lua`, é o gerador de bytecode
 * `vm.c` parseia o bytecode e chama a que roda a VM de fato
 * `core.h` tem todas as structs/enums usados no código, bem como os cabeçalhos
 das funções que precisam estar definidas tanto no `vm.c` quanto no `core.c`
 * `core.c` tem todo o resto do código da VM, bem como algumas funções builtin da
 biblioteca padrão (inclusive funções de tabelas como `io`, `string` e `math`)

Também tem um shellscript `build` que você pode usar para compilar a VM.
```sh
./build
```

Dessa vez eu estou mandando também os casos de teste que eu usei. A maioria foi
gerado com auxilio de LLMs, mas **eu suponho que isso não seja um problema, porque
o código da VM e do gerador de bytecode são de minha completa autoria**. Você pode
rodar a test suite fazendo:
```sh
lua tests/run_suite.lua
```

Para rodar o gerador de código apenas use:
```sh
$ lua calisto.lua
```
Ele lê da entrada padrão, e mostra o bytecode resultante na saída padrão.

Você também pode passar o nome do arquivo de entrada como parâmetro:

```sh
$ lua calisto.lua teste.lua
```

Existem algumas flags e um `--help`, porém nenhuma delas é relevante para essa entrega.

Eu fiz a VM em C. Ela tem todas as features que eram prerequisitos para a entrega, e mais algumas (como loops, if-else, algumas funções da biblioteca padrão, etc)

O meu bytecode é ligeiramente diferente do pedido, e todas as especificações estão no final desse README.

A VM tem algumas limitações, por exemplo, ela ainda não aguenta ler strings literais que sejam grandes demais. Mas acredito que nenhuma dessas limitações deve afetar essa entrega.

A funcionalidade mais importante que eu ainda não implementei é a de closures. Sendo assim,
não podemos escrever programas cujas funções capturem variáveis.

Para rodar a vm, você pode simplismente dar pipe no output do gerador de código:
```sh
$ lua calisto.lua | ./vm
```
Isso equivale a fazer:
```sh
$ cat | lua
```
Dessa forma, você pode digitar o seu programa na entrada padrão e depois digitar EOF (ctrl+D). E ele vai executar o programa.
Exemplo1:
```sh
$ lua calisto.lua | ./vm

y = 100
local x = 10
print("\n\n"..x,y)
do
  local x = x + 20
  print(x,y)
end
print(x,y)

$

10    100
30    100
10    100
```
Exemplo2:
```sh
$ lua calisto.lua | ./vm

function fact(n)
  if n <= 1 then
    return 1
  end
  return n * fact(n-1)
end

print("\n\n")

for x=1,10 do
  print("fact("..x..") = " .. fact(x))
end

$

fact(1) = 1
fact(2) = 2
fact(3) = 6
fact(4) = 24
fact(5) = 120
fact(6) = 720
fact(7) = 5040
fact(8) = 40320
fact(9) = 362880
fact(10) = 3628800
```
*Uma observação importante*, se você usar o pipe desse jeito, erros durante a geração de código
não vão para a saída padrão, para ver se um programa gera um erro de sintaxe você deve apenas
usar o gerador de código (podendo ler de um arquivo ou da entrada padrão, sua escolha).
```sh
$ lua calisto.lua
```
Se você já tiver um arquivo pronto, você também pode fazer:
Exemplo:
```sh
$ lua calisto.lua < input-file | ./vm

$

10    100
30    100
10    100
```

Se você *quiser muito* testar tudo de uma vez, checando se ocorre algum erro, coloque o programa
lua de entrada em algum arquivo, ex: `programa.lua`, e faça:
```sh
$ lua calisto.lua -gq=true < programa.lua && lua calisto.lua < programa.lua | ./vm
```
A flag `-gq=false` faz a primeira chamada do gerador de código não gerar o código, somente checar por erros de sintaxe.

Considere o seguinte exemplo:
```lua
-- programa.lua
local x = 10

for i=1,5 do
    local x = x + i
    print("i,x: ",i,x)
    y = math.cos(x)
    print("y: ",y)
end
print("x: "..x)
```
```sh
$ lua calisto.lua -gq=true < programa.lua && lua calisto.lua < programa.lua | ./vm

$ i,x:    1       11
  y:      0.004426
  i,x:    2       12
  y:      0.843854
  i,x:    3       13
  y:      0.907447
  i,x:    4       14
  y:      0.136737
  i,x:    5       15
  y:      -0.759688
  x: 10

```
E caso `programa.lua` tenha algum erro de sintaxe:
```lua
-- programa.lua
local x = 10

for i=1,5 do
    local x = x + i
    print("i,x: ",i,x)
    y = math.cos(x)
    print("y: ",y)
end
function -- erro de sintaxe aqui
print("x: "..x)
```
```sh
$ lua calisto.lua -gq=true < programa.lua && lua calisto.lua < programa.lua | ./vm

$ [PARSER ERROR] Expected a identifier, but got the string "x: " instead at line 10 position 6
near print("x: "..x)
          ^
  [ERROR]: Found an invalid OPCODE in bytecode:

```

## Bytecode:
O meu bytecode tem duas sessões. a sessão `.Consts` e a sessão `.Instructions`.
Veja o exemplo abaixo:

O arquivo globals.lua contem:
```lua
x = 1
print(x)
_G.x = 2
print(x)
do
    local y = x + 10
    print(x,y)
end
print(x,y)
```
O bytecode gerado é:
```
--[====[
Calisto Bytecode File


.Consts
00000000:       [[x]]
00000001:       [[print]]
00000002:       [[_G]]
00000003:       [[y]]

.Instructions
00000000:       INT 1
00000001:       SETGLOBAL 0
00000002:       GETGLOBAL 0
00000003:       GETGLOBAL 1
00000004:       CALL 1
00000005:       POP
00000006:       INT 2
00000007:       GETGLOBAL 2
00000008:       STRING 0
00000009:       SETTABLE
0000000a:       GETGLOBAL 0
0000000b:       GETGLOBAL 1
0000000c:       CALL 1
0000000d:       POP
0000000e:       GETGLOBAL 0
0000000f:       INT 10
00000010:       ADD
00000011:       GETGLOBAL 0
00000012:       GETLOCAL 0
00000013:       GETGLOBAL 1
00000014:       CALL 2
00000015:       POP
00000016:       POP
00000017:       GETGLOBAL 0
00000018:       GETGLOBAL 3
00000019:       GETGLOBAL 1
0000001a:       CALL 2
0000001b:       POP

--]====]
```

Por enquanto `.Consts` guarda apenas as strings literais que aparecem no codigo original. Mas futuramente devo usar essa tabela para guardar closures também. As strings sempre ficam escapadas no bytecode, e a VM tira o escape na etapa de parsing.

A sessão `.Instructions` tem as instruções geradas.

As linhas 1933 até 2160 do `calisto.lua` tem uma explicação bem completa do que cada instrução faz com exemplos. Mas eu vou repetir tudo aqui:

### Instruções:

As instruções que mudaram da definição do hugo são:
* INVALID: Não existia antes. Leia sua descrição
* GETTABLE: Só mudou o nome de GET_TABLE pra GETTABLE
* SETTABLE: Mudou o nome de SET_TABLE par SETTABLE e mudou a
ordem os parâmetros que ele desempilha da pilha
* NUMBER: virou duas instruções INT e FLOAT
* CAT: Só mudou o nome de CONCAT para CAT
* SIZE: Só mudou o nome de LEN para SIZE
* LNOT: Só mudou o nome de NOT para LNOT
* POP: Não da POP em n elementos, mas só em 1.
* JMPTRUE: Só mudou o nome de JMP_TRUE para JMPTRUE
* JMPFALSE: Só mudou o nome de JMP_FALSE para JMPFALSE
* GETLOCAL: Só mudou o nome de GET_LOCAL GETLOCAL
* SETLOCAL: Só mudou o nome de SET_LOCAL SETLOCAL
* GETGLOBAL: Mudou o nome de GET_GLOBAL GETGLOBAL. Além disso, ao
invés ter a string com o nome da variável global como parâmetro, usa
o índice da tabela de constantes referente à string.
* SETGLOBAL: Mudou o nome de SET_GLOBAL SETGLOBAL. Além disso, ao
invés ter a string com o nome da variável global como parâmetro, usa
o índice da tabela de constantes referente à string.
* EXIT: Não fiz uma instrução de EXIT.
* CALL: Ao inves de desempilhar a função e depois os argumentos, desempilha
os argumentos e depois a função. Eu fiz isso porque originalmente eu suportava
apenas funções builtin, e nesse caso é mais conveniente que o valor no topo
da pilha quando a instrução CALL é encontrada seja logo a função. Dessa forma
a própria função fica com o trabalho de desempilhar os argumentos e empilhar o
valor de retorno. No caso das funções definidas pelo usuário, o CALL da um jump
para a primeira instrução da lista de opcodes da função. Ele também se encarrega
de transferir os argumentos da pilha original para a nova pilha que será usada
dentro da função (e, claro, recupera a pilha original ao final).
* RET: Só mudou o nome de RETURN para RET.
* FUNCDEF: Diferente do que o professor sugeriu, eu não defini minhas funções
em partes separadas do programa, elas são listas de instruções que ficam no
meio do meu código, e o call para funções definidas pelo usuário apenas da um
jump absoluto para a primeira instrução da função, alocando uma nova pilha
temporária com os argumentos da chamada já inseridos. FUNCDEF tem um argumento
de quantos parâmetros a função possui. Eu uso esse argumento para concertar
chamadas com argumentos a mais ou a menos do que o esperado.
* NEWLMB: Empilha uma nova função, ou seja, um valor lua de lambda. No caso
das funções definidas pelo usuário a minha struct de lambda guarda o número
da instrução para a qual um call para aquela função tenha que dar jump. Sendo
assim, NEWLMB recebe um inteiro como argumento, esse inteiro é o número
da instrução que representa o valor daquela função.

#### Instruções especiais:

INVALID         ( -- )
                Essa instrução existe temporariamente.
                É um resquício de código deprecado que
                eu ainda não limpei. Ela ainda pode ser
                gerada caso aconteça alguma falha muito
                inesperada. Para os casos de teste dessa
                entrega, nenhum bytecode deve gerar isso.

#### Literais simples:

INT $num        ( -- $num )
FLOAT $num      ( -- $num )
STRING $num     ( -- $str )
                O número é o índice da string na tabela
                de strings na sessão `.Consts`. 0-indexado.
TRUE            ( -- true)
FALSE           ( -- false)

#### Operações com tabela:

NEWTABLE $num   ( (k1 v1) .. (kn vn) -- {} )
                desempilha $num pares chave/valor, empilha
                uma tabela com estes campos.
GETTABLE        (t k -- v) , empilha t[k]
SETTABLE        (v t k -- ) , executa t[k] = v

#### Variáveis globais

GETGLOBAL $num  ( -- v), empilha o $num-ésimo global
SETGLOBAL $num  (v -- ), executa uma atribuição na $num-ésima variável global

#### Variáveis locais:

GETLOCAL $num   ( -- v), empilha o $num-ésimo local
SETLOCAL $num   (v -- ), executa uma atribuição na $num-ésima variável local

#### Operações unárias

NEG             (a -- v) , v = - a
LNOT            (a -- v) , v = not a
SIZE            (a -- v) , v = # a
BNOT            (a -- v) , v = ~ a

#### Operações binárias:

ADD             (a b -- v) , v = a + b
SUB             (a b -- v) , v = a - b
MUL             (a b -- v) , v = a * b
DIV             (a b -- v) , v = a / b
DIVINT          (a b -- v) , v = a // b
POW             (a b -- v) , v = a ^ b
MOD             (a b -- v) , v = a % b
BAND            (a b -- v) , v = a & b
XOR             (a b -- v) , v = a ~ b
BOR             (a b -- v) , v = a | b
RSHIFT          (a b -- v) , v = a >> b
LSHIFT          (a b -- v) , v = a << b
CAT             (a b -- v) , v = a .. b
LT              (a b -- v) , v = a < b
LEQ             (a b -- v) , v = a <= b
GT              (a b -- v) , v = a > b
GEQ             (a b -- v) , v = a >= b
EQ              (a b -- v) , v = a == b
NEQ             (a b -- v) , v = a ~= b

#### Operações de controle de fluxo:

JMP $num        ( -- )
                Move o ponteiro de instrução $num instruções
                para frente ou para trás. JMP 0 é um loop
                infinito. JMP -1 move para a instrução anterior
                e JMP 1 é o mesmo que não fazer nada. O mesmo
                vale para JMPTRUE e JMPFALSE.
JMPTRUE $num    (v -- )
                Desempilha um valor, se for verdadeirico da
                JMP $num, do contrario, segue normalmente
JMPFALSE $num   (v -- )
                Desempilha um valor, se for falsico da JMP $num,
                do contrario, segue normalmente

#### Chamadas de função:

CALL $nargs     (x1..xn f -- r)
                Desempilha os $nargs argumentos e uma função e
                empilha o valor de retorno.
RET             (v -- )
                Retorna o valor no topo da pilha
FUNCDEF $npar   ( x1..xn -- y1..yn )
                Desempilha valores ou empilha nils, de forma
                a assegurar que a pilha tem exatamente $npar
                valores
NEWLMB $addr    ( -- f)
                Empilha uma função cuja instrução inicial está
                no endereço $addr da lista de opcodes (0-indexed).
#### Outros
DUP             ( -- x), duplica o topo da pilha
POP             (x -- ), desempilha o topo da pilha


Obs1: repare que na notação que usamos (x1 x2 x3 ... -- y1 y2 y3 ...)
significa que desempilha os xs e empilha os ys, porém como na pilha você
sempre desempilha o mais do topo, na prática, a função de desempilhar começa
pelo x3 e o último a ser desempilhado é x1, por isso a minha intrução CALL
deixa a função por último (leia a explicação no início dessa seção.).

Dessa forma o trecho de código:
```lua
local x = foo(1,2,3)
```
Gera o seguinte bytecode:
```
INT 1
INT 2
INT 3
GETGLOBAL 0 -- empilha a função foo
CALL 3
```
E a execução da pilha fica:
```
INT 1        | [1]<topo         -- empilha 1
INT 2        | [1,2]<topo       -- empilha 2
INT 3        | [1,2,3]<topo     -- empilha 3
GETGLOBAL 0  | [1,2,3,foo]<topo -- empilha foo
CALL 30      | [retval]<topo    -- empilha o retorno de foo(1,2,3)
```

Obs2: principalmente para as instruções FUNCDEF e NEWLMB, caso ainda haja
alguma confusão, recomendo que cheque o `calisto.lua`, por volta da linha
2072. Lá eu explico em mais detalhes como cada instrução funciona e dou
alguns exemplos de códigos, seus respectivos bytecodes e fluxos de execução
(estado da pilha).
