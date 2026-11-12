#include <stdio.h>
#include <stdlib.h>
#include <lua.h>
#include <string.h>
#include <stdbool.h>

#define CHECK(x , ...)           \
do{                              \
if(!(x)){                        \
    fprintf(stderr,"[ERROR]: "); \
    fprintf(stderr,__VA_ARGS__); \
    fprintf(stderr,"\n");        \
    exit(1);                     \
}                                \
}while(false);

static int64_t double_to_bits(double f){ int64_t b; memcpy(&b, &f, sizeof b); return b; }
static double  bits_to_double(int64_t b){ double f; memcpy(&f, &b, sizeof f); return f; }

#define INSTRUCTION_LIST(X) \
    X(INT) X(FLOAT) X(STRING) X(NIL) X(NEWTABLE) X(CMD_TRUE) X(CMD_FALSE) \
    X(ADD) X(SUB) X(MUL) X(DIV) X(DIVINT) X(POW) X(MOD) \
    X(BAND) X(XOR) X(BOR) X(RSHIFT) X(LSHIFT) X(CAT) X(LT) X(LEQ) \
    X(GT) X(GEQ) X(EQ) X(NEQ) \
    X(NEG) X(LNOT) X(SIZE) X(BNOT) \
    X(DUP) X(POP) X(JMP) X(JMPTRUE) X(JMPFALSE) X(GETLOCAL) X(SETLOCAL) \
    X(GETGLOBAL) X(SETGLOBAL) X(SETTABLE) X(GETTABLE) X(CALL) \
    X(INVALID)

#define GENERATE_ENUM(OP) OP,
enum OPCODE{
     INSTRUCTION_LIST(GENERATE_ENUM)
};
typedef struct _instruction_t{
    enum OPCODE op;
    int64_t arg;
}instruction_t;

typedef struct _instruction_list_t{
    instruction_t *data;
    uint32_t size;
    uint32_t max;
} instruction_list_t;

void instruction_list_init(instruction_list_t * is){
    CHECK(is->data == NULL,"Tried reallocating an instruction list");
    is->max  = 128;
    is->size = 0;
    is->data = malloc(sizeof(instruction_t) * is->max);
}

void instruction_list_add(instruction_list_t *is, instruction_t i){
    if(is->size == is->max){
        is->max *= 2;
        is->data = realloc(is->data,sizeof(instruction_t) * is->max);
    }
    is->data[is->size] = i;
    is->size++;
}

bool opcode_has_arg(enum OPCODE op){
    switch(op){
        case NEWTABLE: case STRING: case JMP: case JMPTRUE:
        case JMPFALSE: case GETLOCAL: case SETLOCAL:
        case GETGLOBAL: case SETGLOBAL: case CALL:
        case INT: case FLOAT:
            return true;
        default:
            return false;
    }
}
enum OPCODE get_opcode_from_str(char* str){
    switch(str[0]){
        case 'A': return ADD;
        case 'B': switch(str[1]){
            case 'A': return BAND;
            case 'N': return BNOT;
            case 'O': return BOR;
        }
        case 'C': switch(str[2]){
            case 'L': return CALL;
            case 'T': return CAT;
        }
        case 'D': switch(str[1]){
            case 'U': return DUP;
            case 'I': switch(str[3]){
                case '\0': return DIV;
                case 'I' : return DIVINT;
            }
        }
        case 'E': return EQ;
        case 'F': switch(str[1]){
            case 'A': return CMD_FALSE;
            case 'L': return FLOAT;
        }
        case 'G': switch(str[1]){
            case 'T': return GT;
            case 'E': switch(str[2]){
                case 'Q': return GEQ;
                case 'T': switch(str[3]){
                    case 'G': return GETGLOBAL;
                    case 'L': return GETLOCAL;
                    case 'T': return GETTABLE;
                }
            }
        }
        case 'I': switch(str[2]){
            case 'T': return INT;
            case 'V': return INVALID;
        }
        case 'J': switch(str[3]){
            case '\0': return JMP;
            case 'F': return JMPFALSE;
            case 'T': return JMPTRUE;
        }
        case 'L': switch(str[1]){
            case 'E': return LEQ;
            case 'N': return LNOT;
            case 'S': return LSHIFT;
            case 'T': return LT;
        }
        case 'M': switch(str[1]){
            case 'O': return MOD;
            case 'U': return MUL;
        }
        case 'N': switch(str[2]){
            case 'Q': return NEQ;
            case 'I': return NIL;
            case 'W': return NEWTABLE;
        }
        case 'P': switch(str[2]){
            case 'P': return POP;
            case 'W': return POW;
        }
        case 'R': return RSHIFT;
        case 'S': switch(str[1]){
            case 'I': return SIZE;
            case 'T': return STRING;
            case 'U': return SUB;
            case 'E': switch(str[3]){
                case 'G': return SETGLOBAL;
                case 'L': return SETLOCAL;
                case 'T': return SETTABLE;
            }
        }
        case 'T': return CMD_TRUE;
        case 'X': return XOR;
    }
    CHECK(false,"Found an invalid OPCODE in bytecode: %s",str);
}

void instruction_list_show(instruction_list_t *is){
    if(!is) return;

    // macro magic so I don't type that much...
    #define GENERATE_STRING(OP) #OP,
    const char *opcode_names[] ={
        INSTRUCTION_LIST(GENERATE_STRING)
    };

    for(uint32_t i = 0 ; i < is->size ; ++i){
        printf("%s",opcode_names[is->data[i].op]);
        if(is->data[i].op == FLOAT){
            printf(" %.17g",bits_to_double(is->data[i].arg));
        }else if(opcode_has_arg(is->data[i].op)){
            printf(" %lld",(long long)is->data[i].arg);
        }
        printf("\n");
    }
}
typedef struct _const_table_t{
    char* data;
    uint32_t* starts;
    uint32_t count;
    uint32_t max;
    uint32_t data_max;
}const_table_t;

void const_table_init(const_table_t *ct){
    ct->data_max  = 1024;
    ct->data = malloc(sizeof(char)*(ct->data_max));

    ct->count = 0;
    ct->max = 128;
    ct->starts = calloc(ct->max,sizeof(uint32_t));
}

void const_table_free(const_table_t *ct){
    free(ct->data);
    free(ct->starts);
    ct->count=0;
    ct->max=0;
    ct->data_max=0;
}

void unescape_string(char* str){
    uint32_t dst_idx = 0;
    uint32_t src_idx = 0;
    while(str[src_idx] != '\0'){
        if(str[src_idx] == '\\'){
            src_idx++;
            switch (str[src_idx]){
                case '\\': str[dst_idx] = '\\';break;
                case '\'': str[dst_idx] = '\'';break;
                case '\"': str[dst_idx] = '\"';break;
                case 'f' : str[dst_idx] = '\f';break;
                case 'a' : str[dst_idx] = '\a';break;
                case 'b' : str[dst_idx] = '\b';break;
                case 'v' : str[dst_idx] = '\v';break;
                case 't' : str[dst_idx] = '\t';break;
                case 'r' : str[dst_idx] = '\r';break;
                case 'n' : str[dst_idx] = '\n';break;
            }

        }else{
            str[dst_idx] = str[src_idx];
        }
        dst_idx++;
        src_idx++;
    }
    str[dst_idx] = '\0';
}

void const_table_add(const_table_t *ct, char* c, uint32_t size){
    uint32_t data_idx = ct->starts[ct->count];
    if(data_idx + size > ct->data_max){
        do{
            ct->data_max = ct->data_max*2;
        }while(data_idx + size > ct->data_max);
        ct->data = (char*) realloc(ct->data,ct->data_max);
        CHECK(ct->data,"Not enough memory for const table");
    }
    if(ct->count >= ct->max){
        ct->max = ct->max*2;
        ct->starts = (uint32_t*) realloc(ct->starts, ct->max * sizeof(uint32_t));
        CHECK(ct->starts,"Not enough memory for const table");
    }
    ct->starts[ct->count+1] = ct->starts[ct->count] + size;
    ct->count++;
    memcpy( ct->data + data_idx , c , sizeof(char) * size);
}

char* const_table_get(const_table_t *ct, uint32_t idx){
    CHECK(idx < ct->count, "Tried accessing out of bounds constant from const table");
    return &ct->data[ct->starts[idx]];
}

void const_table_show(const_table_t *ct){
    if(!ct) return;
    for(uint32_t i = 0 ; i < ct->count ; ++i){
        char* entry = const_table_get(ct,i);
        fprintf(stderr,"%08x:\t%s\n",ct->starts[i],entry);
    }
}

int main(int argc,char* argv[]){
    if(argc > 2){
        fprintf(stderr,"Usage: %s   <calisto_bytecode>\n\t\tor\n",argv[0]);
        fprintf(stderr,"       %s < <calisto_bytecode>\n",argv[0]);
        exit(1);
    }
    FILE* fp;
    if (argc == 1){
        fp = stdin;
    }else{
        fp = fopen(argv[1],"r");
        CHECK(fp,"Couldn't open input file: %s",argv[1]);
    }


    fscanf(fp,"%*[^.]"); // Skip header


    fscanf(fp,".Consts\n");
    const_table_t const_table;
    const_table_init(&const_table);

    char buff[2048];
    while(true){
        fscanf(fp," ");
        int c = getc(fp);
        if(c == EOF || c == '.'){
            ungetc(c,fp);
            break;
        }
        fscanf(fp,"%*x:\t[[");
        fscanf(fp,"%[^\n]",buff);
        int string_size = strlen(buff)-2;
        buff[string_size]='\0';
        unescape_string(buff);
        const_table_add(&const_table,buff,strlen(buff)+1);
    }

    fscanf(fp,".Instructions\n");
    instruction_list_t instruction_list = {0};
    instruction_list_init(&instruction_list);

    while(true){
        fscanf(fp," ");
        int c = getc(fp);
        if(c == EOF || c == '-'){
            ungetc(c,fp);
            break;
        }
        char buff[32];
        fscanf(fp,"%*x:\t%31s",buff);
        instruction_t instruction;
        instruction.op = get_opcode_from_str(buff);
        if(instruction.op == INVALID){
            fscanf(fp,"%*[^\n]\n");
            continue;
        }else if(instruction.op == FLOAT){
            double f;
            fscanf(fp,"%lf\n",&f);
            instruction.arg = double_to_bits(f);
        }else if(opcode_has_arg(instruction.op)){
            long long int v;
            fscanf(fp,"%lld\n",&v);
            instruction.arg = v;
        }
        instruction_list_add(&instruction_list , instruction);
    }
    fclose(fp);

    const_table_show(&const_table);
    instruction_list_show(&instruction_list);

    const_table_free(&const_table);
    exit(0);
}
