#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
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

#define STACK_MAX 2048

#define INSTRUCTION_LIST(X) \
    X(INT) X(FLOAT) X(STRING) X(NIL) X(NEWTABLE) X(CMD_TRUE) X(CMD_FALSE) \
    X(ADD) X(SUB) X(MUL) X(DIV) X(DIVINT) X(POW) X(MOD) \
    X(BAND) X(XOR) X(BOR) X(RSHIFT) X(LSHIFT) X(CAT) X(LT) X(LEQ) \
    X(GT) X(GEQ) X(EQ) X(NEQ) \
    X(NEG) X(LNOT) X(SIZE) X(BNOT) \
    X(DUP) X(POP) X(JMP) X(JMPTRUE) X(JMPFALSE) X(GETLOCAL) X(SETLOCAL) \
    X(GETGLOBAL) X(SETGLOBAL) X(SETTABLE) X(GETTABLE) X(CALL) \
    X(RET) X(NEWLMB) X(SETUPVAL) X(GETUPVAL) \
    X(INVALID)
#define GENERATE_ENUM(OP) OP,

// foward delcaration of structs
typedef struct _instruction_t instruction_t;
typedef struct _instruction_list_t instruction_list_t;
typedef struct _const_table_t const_table_t;
typedef struct _vm_context_t vm_context_t;
typedef struct _hash_table_entry_t hash_table_entry_t;
typedef struct _lua_table_t lua_table_t;
typedef struct _lua_lambda_t lua_lambda_t;
typedef struct _lua_val_t lua_val_t;
typedef struct _stack_t stack_t;
typedef struct _heap_t heap_t;
typedef struct _func_decl_t func_decl_t;
typedef struct _upvalue_t upvalue_t;
typedef struct _closure_t closure_t;

// structs and enums

enum OPCODE{
     INSTRUCTION_LIST(GENERATE_ENUM)
};

struct _instruction_t{
    enum OPCODE op;
    int64_t arg;
};

struct _instruction_list_t{
    instruction_t *data;
    uint32_t size;
    uint32_t max;
};

struct _const_table_t{
    char* data;
    uint32_t* starts;
    uint32_t count;
    uint32_t max;
    uint32_t data_max;
};

struct _func_decl_t{
    uint32_t jmp_addr;
    struct{
        uint16_t start;
        uint16_t end;
    }upval;
    uint16_t nparams;
};

struct _vm_context_t{
    instruction_list_t * is;
    const_table_t *ct;
    struct{
        uint64_t *idxs;
        uint16_t count;
    } upval_arena;
    func_decl_t *func_decls;
    stack_t *stack;
    uint32_t ic;
    closure_t* current_closure;
    lua_table_t *_G;
};

#ifdef __GNUC__
enum __attribute__((packed)) LUA_TYPE{
#else
enum LUA_TYPE{
#endif
    LUA_BOOL,
    LUA_NIL,
    LUA_STRING,
    LUA_INT,
    LUA_FLOAT,
    LUA_TABLE,
    LUA_LAMBDA,
    LUA_USERDATA,
    LUA_USERDATA_FILE_PTR
};

struct _lua_lambda_t{
    lua_val_t (*builtin)(vm_context_t*,uint8_t);
    closure_t *closure;
    uint16_t decl_idx;
};


struct _lua_val_t{
    enum LUA_TYPE type;
    union{
        bool boolean;
        char* str;
        int64_t integer;
        double flt;
        lua_table_t* tab;
        lua_lambda_t* lmb;
        void* userdata;
    } as;
};


struct _upvalue_t{
    lua_val_t *location;
    lua_val_t closed;
    upvalue_t *next;
};

struct _closure_t{
    upvalue_t *upvals[255];
    uint8_t n_upvals;
};

struct _hash_table_entry_t{
    lua_val_t key;
    lua_val_t val;
    struct _hash_table_entry_t* next;
};

struct _lua_table_t{
    uint64_t arr_size;
    uint64_t size;
    hash_table_entry_t **ht;
    bool correct_arr_size;
};


struct _stack_t{
    lua_val_t data[STACK_MAX];
    uint64_t  base;
    upvalue_t *open_upvals;
};


// functions

int64_t double_to_bits(double f);
double  bits_to_double(int64_t b);
char* const_table_get(const_table_t *ct, uint32_t idx);
void init_globals(lua_table_t *_G);
lua_val_t vm_run(vm_context_t *ctx);
void lua_table_add(lua_table_t *tab, lua_val_t key,lua_val_t val);
void lua_table_init(lua_table_t *tab);
