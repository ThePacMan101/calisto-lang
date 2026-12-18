# Compiladores - Entrega 4

#### Lucas Pimentel Alves da Costa
#### 123168690

São 5 arquivos:
 * `calisto.lua`, é o gerador de bytecode
 * `vm.c` parseia o bytecode e chama a que roda a VM de fato
 * `core.h` tem todas as structs/enums usados no código, bem como os cabeçalhos
 das funções que precisam estar definidas tanto no `vm.c` quanto no `core.c`
 * `core.c` tem todo o resto do código da VM, bem como algumas funções builtin da
 biblioteca padrão.
* `calistoc` o bytecode do compilador. Você pode gerar um próprio e ver que bate.
Você pode, inclusive, gerar um próprio usando o bytecode e ver que os arquivos dão iguais.

Tente:
```sh
diff calistoc <(./vm calistoc < calisto.lua)
```
Caso ele não mostre nada, quer dizer que de fato a versão compilada é igual ao calistoc.

Também tem um shellscript `build` que você pode usar para compilar a VM.
```sh
./build
```

Para rodar o gerador de código apenas use:
```sh
$ lua calisto.lua
```
Ou
```
./vm calistoc
```

Ele lê da entrada padrão, e mostra o bytecode resultante na saída padrão.

Você pode compilar e rodar um programa qualquer da seguinte forma:
```sh
./vm calistoc < entrada.lua > saida.byte
./vm saida.byte
```
Nesse caso, ele vai avisá-lo de erros de compilação, mas se você quiser só rodar
rápido um programa que você já sabe que funciona, você pode fazer:
```sh
./vm calistoc < entrada.lua | ./vm
```

Eu fiz a VM em C. Ela tem todas as features que eram prerequisitos para a entrega, e mais algumas (closures, algumas funções da biblioteca padrão, etc).

O meu bytecode é ligeiramente diferente do pedido, e todas as especificações estão no final desse README.

A VM tem algumas limitações, por exemplo, ela ainda não aguenta ler strings literais que sejam grandes demais. Inclusive eu propositalmente não fiz o Garbage Collector na VM, mas ainda sim fui capaz de compilar o compilador na minha máquina (24 Gb RAM). Mas acredito que nenhuma dessas limitações deve afetar essa entrega, e provavelmente roda normalmente em computadores ligeiramente mais fracos para programas de até algumas milhares de linhas.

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
$ ./vm calistoc | ./vm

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
$ ./vm calistoc | ./vm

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

## Bytecode:
O meu bytecode tem três sessões. a sessão `.Consts`, a sessão `.Funcdefs` e a sessão `.Instructions`
Veja o exemplo abaixo:

O arquivo .lua contem:
```lua
function foo(x)
   print(x)
end
x = 1
foo(x)
foo(x)
do
    local y = x + 10
    foo(x)
    foo(y)
end
foo(x)
foo(y)
```
O bytecode gerado é:
```
--[====[
Calisto Bytecode File


.Consts
00000000:       [[print]]
00000001:       [[foo]]
00000002:       [[x]]
00000003:       [[y]]

.Funcdefs
00000000:       1 2 0

.Instructions
00000000:       NEWLMB 0
00000001:       JMP 7
00000002:       GETLOCAL 0
00000003:       GETGLOBAL 0
00000004:       CALL 1
00000005:       POP
00000006:       NIL
00000007:       RET
00000008:       SETGLOBAL 1
00000009:       INT 1
0000000a:       SETGLOBAL 2
0000000b:       GETGLOBAL 2
0000000c:       GETGLOBAL 1
0000000d:       CALL 1
0000000e:       POP
0000000f:       GETGLOBAL 2
00000010:       GETGLOBAL 1
00000011:       CALL 1
00000012:       POP
00000013:       GETGLOBAL 2
00000014:       INT 10
00000015:       ADD
00000016:       GETGLOBAL 2
00000017:       GETGLOBAL 1
00000018:       CALL 1
00000019:       POP
0000001a:       GETLOCAL 0
0000001b:       GETGLOBAL 1
0000001c:       CALL 1
0000001d:       POP
0000001e:       POP
0000001f:       GETGLOBAL 2
00000020:       GETGLOBAL 1
00000021:       CALL 1
00000022:       POP
00000023:       GETGLOBAL 3
00000024:       GETGLOBAL 1
00000025:       CALL 1
00000026:       POP

--]====]
```

Atualmente `.Consts` guarda apenas as strings literais que aparecem no codigo original.
`.Funcdefs` guarda as informações relevantes referentes às funções definidas pelo usuário.
São três números seguidos de pares caracter + número. O primeiro número é o número de número
de parâmetros que a função recebe. Isso é usado para corrigir o tamanho da stack quando ocorre
uma chamada com argumentos a mais ou a menos. O segundo número é o endereço de jump onde está
a código da função. O terceiro número é a quantidade de variáveis capturadas pela função (eu fiz closures). Os n pares seguintes são compostos de um caractere que informa se a variável
capturada está na stack do pai ou é um upvalue mais de cima (S no caso de stack, U caso upvalue). E o número é referente ao número do upvalue (caso U) ou posição na stack do pai (caso S).
A sessão `.Instructions` tem as instruções geradas.

Exemplo com Closures:
```lua
local x = 10
local function foo(y)
    local function bar(z)
        local function baz(w)
            return w+y+x+z
        end
        return baz
    end
    return bar
end

print(foo(11)(12)(13))
```
Bytecode gerado:
```
--[====[
Calisto Bytecode File


.Consts
00000000:       [[print]]

.Funcdefs
00000000:       1 10 3 U 0 U 1 S 0
00000001:       1 7 2 S 0 U 0
00000002:       1 4 1 S 0

.Instructions
00000000:       INT 10
00000001:       NIL
00000002:       NEWLMB 2
00000003:       JMP 29
00000004:       NIL
00000005:       NEWLMB 1
00000006:       JMP 20
00000007:       NIL
00000008:       NEWLMB 0
00000009:       JMP 11
0000000a:       GETLOCAL 0
0000000b:       GETUPVAL 0
0000000c:       ADD
0000000d:       GETUPVAL 1
0000000e:       ADD
0000000f:       GETUPVAL 2
00000010:       ADD
00000011:       RET
00000012:       NIL
00000013:       RET
00000014:       SETLOCAL 1
00000015:       GETLOCAL 1
00000016:       RET
00000017:       POP
00000018:       NIL
00000019:       RET
0000001a:       SETLOCAL 1
0000001b:       GETLOCAL 1
0000001c:       RET
0000001d:       POP
0000001e:       NIL
0000001f:       RET
00000020:       SETLOCAL 1
00000021:       INT 13
00000022:       INT 12
00000023:       INT 11
00000024:       GETLOCAL 1
00000025:       CALL 1
00000026:       CALL 1
00000027:       CALL 1
00000028:       GETGLOBAL 0
00000029:       CALL 1
0000002a:       POP
0000002b:       POP
0000002c:       POP

--]====]
```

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
* NEWLMB: Empilha uma nova função, ou seja, um valor lua de lambda. NEWLMB recebe
um inteiro $num como argumento. E procura a assinatura da função na tabela
de assinaturas no índice $num.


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

#### Upvalues:

GETUPVAL $num   ( -- v), empilha o $num-ésimo upvalue
SETUPVAL $num   (v -- ), executa uma atribuição no $num-ésima upvalue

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
NEWLMB $num     ( -- f)
                Empilha uma função cuja definição está no indice
                $num da lista de definições de funções (0-indexed).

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

Obs2: Caso ainda haja alguma confusão, recomendo que cheque o `calisto.lua`,
por volta da linha 1946. Lá eu explico em mais detalhes como cada instrução
funciona e dou alguns exemplos de códigos, seus respectivos bytecodes e fluxos
de execução (estado da pilha).
