#include "core.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <stdbool.h>
#include <ctype.h>
#include <errno.h>

#define RUNTIME_ERROR(...)               \
do{                                      \
    fprintf(stderr,"[RUNTIME ERROR]: "); \
    fprintf(stderr,__VA_ARGS__);         \
    fprintf(stderr,"\n");                \
    exit(1);                             \
}while(false)


bool lua_val_eq(lua_val_t x,lua_val_t y);
void lua_table_init(lua_table_t *tab);
void lua_table_expand(lua_table_t *tab);
uint64_t hash(lua_val_t val);
void lua_table_add(lua_table_t *tab, lua_val_t key,lua_val_t val);
lua_val_t lua_table_get(lua_table_t *tab, lua_val_t key);
uint64_t lua_table_arr_size(lua_table_t *tab);
char* lua_type_as_string(enum LUA_TYPE type);
void lua_table_free(lua_table_t *tab);
bool lua_val_is_number(lua_val_t val);
lua_val_t lua_val_get_integer_representation(lua_val_t val);
bool lua_val_is_truthy(lua_val_t val);
int64_t lua_val_integral_to_int(lua_val_t x);
char* cat_operand(lua_val_t v, char buff[64]);
void stack_dup(stack_t *stack);
void stack_push(stack_t *stack, lua_val_t val);
lua_val_t stack_get_at(stack_t* stack,uint64_t idx);
void stack_set_at(stack_t* stack,uint64_t idx,lua_val_t val);
lua_val_t stack_pop(stack_t *stack);
lua_val_t number_to_string(lua_val_t num);
lua_val_t string_to_number(lua_val_t str);

lua_val_t number_to_string(lua_val_t num){
    switch(num.type){
        case LUA_STRING:{
            return num;
        }
        case LUA_INT:{
            char* buff = calloc(32,sizeof(char));
            snprintf(buff,32,"%ld",num.as.integer);
            return (lua_val_t){.type=LUA_STRING,.as.str=buff};
        }
        case LUA_FLOAT:{
            char* buff = calloc(32,sizeof(char));
            snprintf(buff,32,"%.17g",num.as.flt);
            return (lua_val_t){.type=LUA_STRING,.as.str=buff};
        }
        default:
            return (lua_val_t){.type=LUA_NIL};
    }
    return (lua_val_t){.type=LUA_NIL}; // unreachable
}
lua_val_t string_to_number(lua_val_t str){
    if(str.type == LUA_INT || str.type == LUA_FLOAT)
        return str;
    if(str.type!= LUA_STRING)
        return (lua_val_t){.type=LUA_NIL};

    char *endptr;
    errno = 0;
    double d = strtod(str.as.str,&endptr);
    if(errno) return(lua_val_t){.type=LUA_NIL};
    while(isspace(*endptr)) endptr++;
    if(*endptr != '\0') return (lua_val_t){.type=LUA_NIL};

    if(d == (int64_t) d)
        return (lua_val_t){.type=LUA_INT,.as.integer=d};
    else
        return (lua_val_t){.type=LUA_FLOAT,.as.flt=d};
}

lua_val_t lua_val_get_integer_representation(lua_val_t val){
    switch(val.type){
        case LUA_INT: return val;
        case LUA_FLOAT:
            if(val.as.flt == (int64_t) val.as.flt){
                return (lua_val_t){
                    .type=LUA_INT,
                    .as.integer= (int64_t) val.as.flt
                };
            }else RUNTIME_ERROR("number has no integer representation");
        default:
            RUNTIME_ERROR(
                "attempt to perform a bitwise operation on a %s value",
                lua_type_as_string(val.type)
            );
    }
    return (lua_val_t){0}; // unreachable
}

bool lua_val_is_truthy(lua_val_t val){
    switch(val.type){
        case LUA_BOOL:
            return val.as.boolean;
        case LUA_NIL:
            return false;
        default:
            return true;
    }
    return true; //unreachable
}

char* cat_operand(lua_val_t v, char buff[64]){
    switch(v.type){
        case LUA_STRING: return v.as.str;
        case LUA_INT:    snprintf(buff, 64, "%ld", v.as.integer); return buff;
        case LUA_FLOAT:  snprintf(buff, 64, "%.14g", v.as.flt);   return buff;
        default:
            RUNTIME_ERROR("attempt to concatenate a %s value", lua_type_as_string(v.type));
    }
    return NULL;
}

char* lua_type_as_string(enum LUA_TYPE type){
    switch(type){
        case LUA_BOOL: return "boolean";
        case LUA_NIL: return "nil";
        case LUA_STRING: return "string";
        case LUA_INT: return "integer";
        case LUA_FLOAT: return "float";
        case LUA_TABLE: return "table";
        case LUA_LAMBDA: return "function";
        case LUA_USERDATA: case LUA_USERDATA_FILE_PTR:
            return "userdata";
    }
    return "unknown type"; // unreachable
}

bool lua_val_is_number(lua_val_t val){
    return val.type == LUA_INT || val.type == LUA_FLOAT;
}
bool lua_val_eq(lua_val_t x,lua_val_t y){
    if(x.type != y.type){
        if(x.type==LUA_INT && y.type==LUA_FLOAT)
            return x.as.integer == y.as.flt;
        else if(y.type==LUA_INT && x.type==LUA_FLOAT)
            return y.as.integer == x.as.flt;
        else
            return false;
    }
    switch(x.type){
        case LUA_BOOL:
            return x.as.boolean == y.as.boolean;
        case LUA_NIL:
            return true; // nil == nil
        case LUA_INT:
            return x.as.integer == y.as.integer;
        case LUA_FLOAT:
            return x.as.flt == y.as.flt;
        case LUA_TABLE:
            return x.as.tab == y.as.tab;
        case LUA_LAMBDA:
            return x.as.lmb == y.as.lmb;
        case LUA_STRING:
            return !strcmp(x.as.str,y.as.str);
        case LUA_USERDATA: case LUA_USERDATA_FILE_PTR:
            return x.as.userdata == y.as.userdata;
    }
    return false;
}
bool lua_val_is_integral(lua_val_t x){
    if(x.type == LUA_INT) return true;
    switch(x.type){
        case LUA_INT: return true;
        case LUA_FLOAT:
            return x.as.flt == (int64_t)x.as.flt;
        default:
            return false;
    }
    return false; // unreachable
}
int64_t lua_val_integral_to_int(lua_val_t x){
    switch(x.type){
        case LUA_INT: return x.as.integer;
        case LUA_FLOAT:
            if(!lua_val_is_integral(x)){
                RUNTIME_ERROR("no integral representation for %lf",x.as.flt);
                return 0;
            }
            return (int64_t) x.as.flt;
        default:
            RUNTIME_ERROR("no integral representation for value of type %s",
            lua_type_as_string(x.type));
            return 0;
    }
}
void lua_table_init(lua_table_t *tab){
    tab->size = 8;
    tab->ht = calloc(tab->size,sizeof(hash_table_entry_t*));
    tab->correct_arr_size = true;
    tab->arr_size=0;
}
void lua_table_expand(lua_table_t *tab){
    uint64_t old_size = tab->size;
    hash_table_entry_t **old_ht = tab->ht;

    tab->size *=2;
    tab->ht = calloc(tab->size,sizeof(hash_table_entry_t*));

    for(uint64_t i = 0 ; i < old_size ; ++i){
        hash_table_entry_t *e = old_ht[i];
        while(e != NULL){
            hash_table_entry_t *next = e->next;
            uint64_t idx = hash(e->key) % tab->size;
            e->next = tab->ht[idx];
            tab->ht[idx] = e;
            e = next;
        }
    }
    free(old_ht);
}
uint64_t hash(lua_val_t val){
    uint64_t hashval = 5381;
    uint64_t x;
    switch(val.type){
        case LUA_BOOL:
            return (val.as.boolean)?1:0;
        case LUA_NIL:
            return 2;
        case LUA_STRING:
            char * str= val.as.str;
            while((x = *str++))
                hashval = ((hashval<<5) + hashval) + x;
            return hashval;
        case LUA_FLOAT:
            if(val.as.flt == (int64_t)val.as.flt){
                x = (int64_t)val.as.flt;
            }else{
                x = double_to_bits(val.as.flt);
            }
            x ^= x >> 30; x *= 0xbf58476d1ce4e5b1ULL;
            x ^= x >> 27; x *= 0x94d049bb133111ebULL;
            return x ^ (x >> 63);
        case LUA_TABLE: case LUA_INT: case LUA_USERDATA: case LUA_USERDATA_FILE_PTR:
            x  = val.as.integer; // I only care about the bits...
            x ^= x >> 30; x *= 0xbf58476d1ce4e5b1ULL;
            x ^= x >> 27; x *= 0x94d049bb133111ebULL;
            return x ^ (x >> 63);
        case LUA_LAMBDA:
            x = (uint64_t) val.as.lmb; // use the pointer
            x ^= x >> 30; x *= 0xbf58476d1ce4e5b1ULL;
            x ^= x >> 27; x *= 0x94d049bb133111ebULL;
            return x ^ (x >> 63);
    }
    return hashval; // unreachable
}
uint64_t lua_table_arr_size(lua_table_t *tab){
    if(tab->correct_arr_size) return tab->arr_size;

    uint64_t size = 0;
    lua_val_t e = lua_table_get(tab,(lua_val_t){.type=LUA_INT,.as.integer=1});
    while(e.type != LUA_NIL){
        size++;
        e = lua_table_get(tab,(lua_val_t){.type=LUA_INT,.as.integer=size+1});
    }
    tab->correct_arr_size = true;
    tab->arr_size = size;
    return size;
}
void lua_table_add(lua_table_t *tab, lua_val_t key,lua_val_t val){
    if(key.type == LUA_NIL)
        RUNTIME_ERROR("table index is nil");
    if(key.type == LUA_FLOAT && isnan(key.as.flt))
        RUNTIME_ERROR("table index is NaN");

    tab->correct_arr_size = false;
    // for now we always set this to false
    // TODO make a more performant version

    // if(tab->correct_arr_size){
    //     // if the there are no gaps and the new key does not introduce a gap
    //     // then just increment arr_size. If it introduces a gap, the arr_size
    //     // is no longer correct
    //     if(lua_val_is_integral(key)
    //     && lua_val_integral_to_int(key) == (int64_t)tab->arr_size+1){
    //         tab->arr_size++;
    //     }else if(lua_val_is_integral(key)
    //           && lua_val_integral_to_int(key) > (int64_t) tab->arr_size+1){
    //         tab->correct_arr_size = false;
    //     }
    //     // It is INTENDED behaviour that ovewritting a value
    //     // from within the array such that it introduces a gap
    //     // can make this contract invalid
    // }

    uint64_t idx = hash(key) % tab->size;
    if(tab->ht[idx] == NULL){
        tab->ht[idx] = malloc(sizeof(hash_table_entry_t));
        tab->ht[idx]->key = key;
        tab->ht[idx]->val = val;
        tab->ht[idx]->next = NULL;
    }else{
        uint8_t count = 0;
        hash_table_entry_t* head = tab->ht[idx];

        // find the correct place
        while(!lua_val_eq(head->key,key)
        &&    head->next != NULL){
            head = head->next;
            count++;
        }

        // If I found it, just update val
        if(lua_val_eq(head->key,key)){
            head->val = val;

        // If I didn't find it, create a new entry
        }else{
            head->next = malloc(sizeof(hash_table_entry_t));
            head->next->key = key;
            head->next->val = val;
            head->next->next = NULL;
        }

        // In any case, If I took too long to find it,
        // double the hashtable size and re-add everyone;
        if(count > 4) lua_table_expand(tab);
    }
}
lua_val_t lua_table_get(lua_table_t *tab,lua_val_t key){
    if(!tab){
        RUNTIME_ERROR("attempt to index a nil value");
        return (lua_val_t){0}; // unreachable
    }
    uint64_t idx = hash(key) % tab->size;
    hash_table_entry_t * e = tab->ht[idx];

    while(e){
        if(lua_val_eq(e->key,key))
            return e->val;
        e = e->next;
    }

    return (lua_val_t){.type=LUA_NIL};
}
void lua_table_free(lua_table_t *tab){
    for(uint64_t i = 0 ; i < tab->size ;++i){
        hash_table_entry_t *e = tab->ht[i];
        while(e){
            hash_table_entry_t *del = e;
            e = e->next;
            free(del);
        }
    }
    free(tab->ht);
}

void stack_push(stack_t *stack,lua_val_t val){
    if(stack->base == STACK_MAX)
        RUNTIME_ERROR("stack overflow");
    stack->data[stack->base++] = val;
}
lua_val_t stack_pop(stack_t *stack){
    if(stack->base == 0)
        RUNTIME_ERROR("attempt to access an out of bounds stack value");
    return stack->data[--stack->base];
}
void stack_dup(stack_t *stack){
    if(stack->base == 0)
        RUNTIME_ERROR("attempt to access an out of bounds stack value");
    stack_push(stack,stack->data[stack->base-1]);
}
lua_val_t stack_get_at(stack_t *stack, uint64_t idx){
    if(idx >= stack->base)
        RUNTIME_ERROR("attempt to access an out of bounds stack value");
    return stack->data[idx];
}
void stack_set_at(stack_t* stack,uint64_t idx,lua_val_t val){
    if(idx >= stack->base)
        RUNTIME_ERROR("attempt to access an out of bounds stack value");
    stack->data[idx] = val;
}

lua_val_t builtin_tonumber(vm_context_t *ctx,uint8_t num_args){
    if(num_args<1)
        RUNTIME_ERROR("bad argument #1 to 'tonumber' (value expected)");

    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i)
        args[i] = stack_pop(ctx->stack);

    lua_val_t num  = args[0];
    lua_val_t base = {.type=LUA_NIL};
    if(num_args >= 2){
        base = args[1];
        if(base.type != LUA_NIL && base.type != LUA_INT && base.type != LUA_FLOAT){
            RUNTIME_ERROR("bad argument #2 to 'tonumber' (expected number, got '%s')",
            lua_type_as_string(base.type));
        }
        if(!lua_val_is_integral(base)){
            RUNTIME_ERROR("bad argument #2 to 'tonumber' (number has no integer representation)");
        }
        base.as.integer = lua_val_integral_to_int(base);
    }

    if(base.type == LUA_NIL){
        return string_to_number(num);
    }else{
        RUNTIME_ERROR("'tonumber' with argument for base is not currently supported");
    }
}

lua_val_t builtin_print(vm_context_t *ctx,uint8_t num_args){
    if(num_args == 0) {
        fprintf(stdout,"\n");
        return (lua_val_t){.type=LUA_NIL};
    }
    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i=num_args-1 ; i>=0 ; --i){
        args[i] = stack_pop(ctx->stack);
    }
    switch(args[0].type){
        case LUA_BOOL:
            fprintf(stdout,"%s",(args[0].as.boolean)?"true":"false");
            break;
        case LUA_NIL:
            fprintf(stdout,"nil");
            break;
        case LUA_STRING:
            fprintf(stdout,"%s",args[0].as.str);
            break;
        case LUA_INT:
            fprintf(stdout,"%ld",args[0].as.integer);
            break;
        case LUA_FLOAT:
            fprintf(stdout,"%.17g",args[0].as.flt);
            break;
        case LUA_TABLE:
            fprintf(stdout,"table: %p",&args[0]);
            break;
        case LUA_LAMBDA:
            fprintf(stdout,"function: %p",&args[0]);
            break;
        case LUA_USERDATA: case LUA_USERDATA_FILE_PTR:
            fprintf(stdout,"userdata: %p",&args[0]);
            break;
    }
    for(int i=1 ; i < num_args ; ++i){
        fprintf(stdout,"\t");
        switch(args[i].type){
            case LUA_BOOL:
                fprintf(stdout,"%s",(args[i].as.boolean)?"true":"false");
                break;
            case LUA_NIL:
                fprintf(stdout,"nil");
                break;
            case LUA_STRING:
                fprintf(stdout,"%s",args[i].as.str);
                break;
            case LUA_INT:
                fprintf(stdout,"%ld",args[i].as.integer);
                break;
            case LUA_FLOAT:
                fprintf(stdout,"%lf",args[i].as.flt);
                break;
            case LUA_TABLE:
                fprintf(stdout,"table: %p",&args[i]);
                break;
            case LUA_LAMBDA:
                fprintf(stdout,"function: %p",&args[i]);
                break;
            case LUA_USERDATA: case LUA_USERDATA_FILE_PTR:
                fprintf(stdout,"userdata: %p",&args[0]);
                break;
        }
    }
    fprintf(stdout,"\n");
    free(args);
    return (lua_val_t){.type=LUA_NIL};
}

lua_val_t builtin_type(vm_context_t *ctx,uint8_t num_args){
    if(num_args<1)
        RUNTIME_ERROR("bad argument #1 to 'type' (value expected)");

    for(int _=0;_<num_args-1;++_) (void)stack_pop(ctx->stack);

    lua_val_t val = stack_pop(ctx->stack);

    switch(val.type){
        case LUA_BOOL:
            return (lua_val_t){.type=LUA_STRING,.as.str="boolean"};
        case LUA_NIL:
            return (lua_val_t){.type=LUA_STRING,.as.str="nil"};
        case LUA_STRING:
            return (lua_val_t){.type=LUA_STRING,.as.str="string"};
        case LUA_INT: case LUA_FLOAT:
            return (lua_val_t){.type=LUA_STRING,.as.str="number"};
        case LUA_TABLE:
            return (lua_val_t){.type=LUA_STRING,.as.str="table"};
        case LUA_LAMBDA:
            return (lua_val_t){.type=LUA_STRING,.as.str="function"};
        case LUA_USERDATA: case LUA_USERDATA_FILE_PTR:
            return (lua_val_t){.type=LUA_STRING,.as.str="userdata"};
    }
    return (lua_val_t){.type=LUA_STRING,.as.str="unkown type"}; // unreachable
}


lua_val_t builtin_math_tointeger(vm_context_t *ctx,uint8_t num_args){
    if(num_args<1)
        RUNTIME_ERROR("bad argument #1 to 'tointeger' (value expected)");

    // pop unused args
    for(int _ = 0 ; _ < num_args-1 ; ++_) (void) stack_pop(ctx->stack);

    lua_val_t val = stack_pop(ctx->stack);
    if(lua_val_is_integral(val)){
        uint64_t x = lua_val_integral_to_int(val);
        return (lua_val_t){.type=LUA_INT,.as.integer=x};
    }else{
        return (lua_val_t){.type=LUA_NIL};
    }
}

lua_val_t builtin_math_type(vm_context_t *ctx,uint8_t num_args){
    if(num_args<1)
        RUNTIME_ERROR("bad argument #1 to 'type' (value expected)");

    for(int _=0;_<num_args-1;++_) (void)stack_pop(ctx->stack);

    lua_val_t val = stack_pop(ctx->stack);

    switch(val.type){
        case LUA_INT:
            return (lua_val_t){.type=LUA_STRING,.as.str="integer"};
        case LUA_FLOAT:
            return (lua_val_t){.type=LUA_STRING,.as.str="float"};
        default:
            return (lua_val_t){.type=LUA_NIL};
    }
    return (lua_val_t){.type=LUA_NIL}; // unreachable
}


#define builtin_from_math(func,cfunc) \
lua_val_t builtin_math_##func (vm_context_t *ctx, uint8_t num_args){ \
    if(num_args < 1) \
        RUNTIME_ERROR("bad argument #1 for '%s' (value expected)",#func); \
    for(int _=0;_<num_args-1;++_) (void)stack_pop(ctx->stack); \
    lua_val_t val = stack_pop(ctx->stack); \
    if(!lua_val_is_number(val)) \
        RUNTIME_ERROR("bad argument #1 for '%s' (number expected, got %s)",#func,lua_type_as_string(val.type)); \
    if(val.type == LUA_INT){ \
        val.as.flt = val.as.integer; \
        val.type=LUA_FLOAT; \
    } \
    return (lua_val_t){.type=LUA_FLOAT,.as.flt=cfunc(val.as.flt)}; \
}

builtin_from_math(ceil,ceil)
builtin_from_math(floor,floor)
builtin_from_math(sin,sin)
builtin_from_math(cos,cos)
builtin_from_math(tan,tan)
builtin_from_math(exp,exp)
builtin_from_math(log,log)
double _aux_deg(double in_rad){return in_rad*(180.0L/3.1415926535897931L);}
builtin_from_math(deg,_aux_deg)
double _aux_rad(double in_deg){return in_deg * 3.1415926535897931L / 180.0l;}
builtin_from_math(rad,_aux_rad)
builtin_from_math(abs,fabs)
builtin_from_math(sqrt,sqrt)

#undef builtin_from_math

static FILE* _input_handle = NULL;
static FILE* _output_handle = NULL;

static FILE* get_curr_input_handle(){
    if(_input_handle == NULL) _input_handle = stdin;
    return _input_handle;
}
static FILE* get_curr_output_handle(){
    if(_output_handle == NULL) _output_handle = stdout;
    return _output_handle;
}
static char* read_until(FILE*fp, int stop){
    size_t len = 0, cap = 64;
    char*buff = malloc(cap);
    int c;
    while((c = fgetc(fp)) != EOF && c != stop){
        if(len + 1 >= cap) buff = realloc(buff,cap *=2);
        buff[len++] = (char) c;
    }
    if(c == EOF && len == 0 && stop != EOF){
        free(buff);
        return NULL;
    }
    buff[len] = '\0';
    return buff;
}
lua_val_t builtin_io_write(vm_context_t *ctx,uint8_t num_args){
    FILE* fp = get_curr_output_handle();
    lua_val_t* args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i){
        args[i] = stack_pop(ctx->stack);
    }
    for(int i = 0 ; i < num_args ; ++i){
        switch(args[i].type){
            case LUA_INT:
                fprintf(fp,"%ld",args[i].as.integer);
                break;
            case LUA_FLOAT:
                fprintf(fp,"%.17g",args[i].as.flt);
                break;
            case LUA_STRING:
                fprintf(fp,"%s",args[i].as.str);
                break;
            default:
                RUNTIME_ERROR("bad argument #%d to 'write' (string expected, got %s)",
                i+1,lua_type_as_string(args[i].type));
        }
    }
    free(args);
    return (lua_val_t){.type=LUA_NIL};
}
lua_val_t builtin_io_read(vm_context_t *ctx,uint8_t num_args){
    FILE* fp = get_curr_input_handle();
    lua_val_t* args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i){
        args[i] = stack_pop(ctx->stack);
    }

    int stop = '\n';
    if(num_args == 1){
        lua_val_t fmt = args[0];
        if(fmt.type != LUA_STRING
        || (strcmp(fmt.as.str,"a") && strcmp(fmt.as.str,"*a") && strcmp(fmt.as.str,"*all")))
            RUNTIME_ERROR("io.read with arguments different from 'a' are not supported");
        stop = EOF;
    }
    free(args);
    char* str = read_until(fp,stop);
    if(str == NULL) return (lua_val_t){.type=LUA_NIL};
    return (lua_val_t){.type=LUA_STRING,.as.str=str};
}
lua_val_t builtin_io_open(vm_context_t *ctx,uint8_t num_args){
    lua_val_t mode = (lua_val_t){.type=LUA_STRING,.as.str="r"};
    lua_val_t filename;

    for(int i = num_args-1 ; i >= 2 ; ++i){
        (void) stack_pop(ctx->stack); // pop extra args
    }

    if(num_args == 1){
        filename = stack_pop(ctx->stack);
    }else if(num_args == 2){
        mode = stack_pop(ctx->stack);
        if(mode.type!=LUA_STRING
        ||(strcmp(mode.as.str,"r") && strcmp(mode.as.str,"rb")
        && strcmp(mode.as.str,"w") && strcmp(mode.as.str,"wb")
        && strcmp(mode.as.str,"a") && strcmp(mode.as.str,"ab")
        && strcmp(mode.as.str,"r+") && strcmp(mode.as.str,"r+b")
        && strcmp(mode.as.str,"w+") && strcmp(mode.as.str,"w+b")
        && strcmp(mode.as.str,"w+") && strcmp(mode.as.str,"w+b")
        && strcmp(mode.as.str,"a+") && strcmp(mode.as.str,"a+b")))
            RUNTIME_ERROR("bad argument #2 to 'open' (invalid mode)");

        filename = stack_pop(ctx->stack);
        if(filename.type!=LUA_STRING)
            RUNTIME_ERROR("bad argument #1 to 'open' (string expected, got string)");

    }else{
        RUNTIME_ERROR("bad argument #1 to 'open' (string expected, got no value)");
    }
    FILE* handle = fopen(filename.as.str,mode.as.str);
    if(handle == NULL){
        RUNTIME_ERROR("%s: No such file or directory",filename.as.str);
    }
    return (lua_val_t){.type=LUA_USERDATA_FILE_PTR,.as.userdata=handle};
}
lua_val_t builtin_io_input(vm_context_t *ctx,uint8_t num_args){
    FILE* new_input = stdin;
    for(int i = num_args-1 ; i >= 1 ; ++i){
        (void)stack_pop(ctx->stack);
    }
    if(num_args>0){
        lua_val_t file = stack_pop(ctx->stack);
        if(file.type != LUA_USERDATA_FILE_PTR)
            RUNTIME_ERROR("bad argument #1 to 'input' (FILE* expected, got %s)",
            lua_type_as_string(file.type));

         new_input = file.as.userdata;
    }

    _input_handle = new_input;

    return (lua_val_t){.type=LUA_USERDATA_FILE_PTR,.as.userdata=new_input};
}
lua_val_t builtin_io_output(vm_context_t *ctx,uint8_t num_args){
    FILE* new_output = stdout;
    for(int i = num_args-1 ; i >= 1 ; ++i){
        (void)stack_pop(ctx->stack);
    }
    if(num_args>0){
        lua_val_t file = stack_pop(ctx->stack);
        if(file.type != LUA_USERDATA_FILE_PTR)
            RUNTIME_ERROR("bad argument #1 to 'output' (FILE* expected, got %s)",
            lua_type_as_string(file.type));

         new_output = file.as.userdata;
    }

    _output_handle = new_output;

    return (lua_val_t){.type=LUA_USERDATA_FILE_PTR,.as.userdata=new_output};
}
lua_val_t builtin_io_close(vm_context_t *ctx,uint8_t num_args){
    FILE* fp = stdout;
    for(int i = num_args-1 ; i >= 1 ; ++i){
        (void)stack_pop(ctx->stack);
    }
    if(num_args>0){
        lua_val_t file = stack_pop(ctx->stack);
        if(file.type != LUA_USERDATA_FILE_PTR)
            RUNTIME_ERROR("bad argument #1 to 'close' (FILE* expected, got %s)",
            lua_type_as_string(file.type));
         fp = file.as.userdata;
         if(fp == stdin || fp == stdout || fp == stderr)
            RUNTIME_ERROR("cannot close standard file");
    }
    fclose(fp);
    return (lua_val_t){.type=LUA_NIL};
}

lua_table_t* get_lib_io(){
    lua_table_t* lib_io = malloc(sizeof(lua_table_t));

    lua_table_init(lib_io);


    lua_lambda_t * aux = calloc(7,sizeof(lua_lambda_t));
    aux[0].builtin = builtin_io_write;
    aux[1].builtin = builtin_io_read;
    aux[2].builtin = builtin_io_open;
    aux[3].builtin = builtin_io_input;
    aux[4].builtin = builtin_io_output;
    aux[5].builtin = builtin_io_open;
    aux[6].builtin = builtin_io_close;

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="stdin"},
    (lua_val_t){.type=LUA_USERDATA,.as.userdata=(void*)stdin});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="stdout"},
    (lua_val_t){.type=LUA_USERDATA,.as.userdata=(void*)stdout});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="stderr"},
    (lua_val_t){.type=LUA_USERDATA,.as.userdata=(void*)stderr});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="write"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[0]});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="read"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[1]});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="open"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[2]});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="input"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[3]});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="output"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[4]});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="open"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[5]});

    lua_table_add(lib_io,(lua_val_t){.type=LUA_STRING,.as.str="close"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[6]});

    return lib_io;
}

lua_table_t* get_lib_math(){
    lua_table_t* lib_math = malloc(sizeof(lua_table_t));
    lua_table_init(lib_math);

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="pi"},
    (lua_val_t){.type=LUA_FLOAT,.as.flt=3.1415926535897931L});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="huge"},
    (lua_val_t){.type=LUA_FLOAT,.as.flt=(1.0L/0.0L)});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="maxinteger"},
    (lua_val_t){.type=LUA_INT,.as.integer=INT64_MAX});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="mininteger"},
    (lua_val_t){.type=LUA_INT,.as.integer=INT64_MIN});


    lua_lambda_t* aux = calloc(13,sizeof(lua_lambda_t));
    aux[0].builtin  = builtin_math_ceil;
    aux[1].builtin  = builtin_math_floor;
    aux[2].builtin  = builtin_math_sin;
    aux[3].builtin  = builtin_math_cos;
    aux[4].builtin  = builtin_math_tan;
    aux[5].builtin  = builtin_math_exp;
    aux[6].builtin  = builtin_math_log;
    aux[7].builtin  = builtin_math_deg;
    aux[8].builtin  = builtin_math_rad;
    aux[9].builtin  = builtin_math_abs;
    aux[10].builtin = builtin_math_sqrt;
    aux[11].builtin = builtin_math_tointeger;
    aux[12].builtin = builtin_math_type;

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="ceil"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[0]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="floor"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[1]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="sin"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[2]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="cos"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[3]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="tan"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[4]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="exp"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[5]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="log"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[6]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="deg"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[7]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="rad"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[8]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="abs"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[9]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="sqrt"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[10]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="tointeger"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[11]});

    lua_table_add(lib_math,(lua_val_t){.type=LUA_STRING,.as.str="type"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[12]});

    return lib_math;
}

lua_val_t builtin_string_len(vm_context_t*ctx,uint8_t num_args){
    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i)
        args[i] = stack_pop(ctx->stack);
    if(num_args == 0)
        RUNTIME_ERROR("bad argument #1 to 'len' (string expected, got no value)");
    lua_val_t val = args[0];
    free(args);
    switch(val.type){
        case LUA_STRING:
            return (lua_val_t){.type=LUA_INT,.as.integer=strlen(val.as.str)};
        case LUA_FLOAT:{
            char *buff = calloc(32,sizeof(char));
            snprintf(buff,32,"%.17g",val.as.flt);
            return (lua_val_t){.type=LUA_INT,.as.integer=strlen(buff)};
        }
        case LUA_INT:{
            char *buff = calloc(32,sizeof(char));
            snprintf(buff,32,"%ld",val.as.integer);
            return (lua_val_t){.type=LUA_INT,.as.integer=strlen(buff)};
        }
        default:
            RUNTIME_ERROR("bad argument #1 to 'len' (string expected, got %s)",
            lua_type_as_string(val.type));
    }
}

lua_val_t builtin_string_sub(vm_context_t *ctx,uint8_t num_args){
    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i)
        args[i] = stack_pop(ctx->stack);
    if(num_args < 1){
        RUNTIME_ERROR("bad argument #1 to 'sub' (string expected, got no value)");
    }else if(num_args < 2){
        RUNTIME_ERROR("bad argument #1 to 'sub' (string expected, got %s)",
        lua_type_as_string(args[0].type));
    }
    lua_val_t s = args[0];
    if(lua_val_is_number(s)) s = number_to_string(s);
    int len = strlen(s.as.str);
    lua_val_t i = args[1];
    i = string_to_number(i);
    if(i.type!= LUA_INT)
        RUNTIME_ERROR("bad argument #2 to 'sub' (integer expected, got %s)",
        lua_type_as_string(i.type));
    lua_val_t j = (num_args>=3)? string_to_number(args[2])
                               : (lua_val_t){.type=LUA_INT,.as.integer=len};

    free(args);

    if(i.type!= LUA_INT)
        RUNTIME_ERROR("bad argument #3 to 'sub' (integer expected, got %s)",
        lua_type_as_string(j.type));

    if(i.as.integer < 1 ) i.as.integer = 1;
    if(j.as.integer > len) j.as.integer = len;

    if(i.as.integer > j.as.integer) return (lua_val_t){.type=LUA_STRING,.as.str=""};

    size_t n = j.as.integer-i.as.integer+1;
    char* buff  = malloc(n+1);

    memcpy(buff,s.as.str+(i.as.integer-1),n);
    buff[j.as.integer - i.as.integer + 1] = '\0';

    return (lua_val_t){.type=LUA_STRING,.as.str=buff};
}



lua_val_t builtin_string_format(vm_context_t *ctx,uint8_t num_args){
    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i)
        args[i] = stack_pop(ctx->stack);
    if(num_args<1)
        RUNTIME_ERROR("bad argument #1 to 'format' (string expected, got no value)");
    if(args[0].type != LUA_STRING)
        RUNTIME_ERROR("bad argument #1 to 'format' (string expected, got %s)",
        lua_type_as_string(args[0].type));

    if(num_args > 2)
        RUNTIME_ERROR("string.format currently only supports a single format item");

    // heuristcally allocate the size plus 64 bytes
    // I know this can break, it just has to be simple
    size_t n = strlen(args[0].as.str)+64;
    char* buff = calloc(n,sizeof(char));

    snprintf(buff,n,args[0].as.str,args[1].as.str);
    free(args);

    return (lua_val_t){.type=LUA_STRING,.as.str=buff};
}

lua_table_t* get_lib_string(){
    lua_table_t *lib_string = malloc(sizeof(lua_table_t));
    lua_table_init(lib_string);

    lua_lambda_t* aux = calloc(4,sizeof(lua_lambda_t));
    aux[0].builtin = builtin_string_len;
    aux[1].builtin = builtin_string_sub;
    aux[2].builtin = builtin_string_format;

    lua_table_add(lib_string,(lua_val_t){.type=LUA_STRING,.as.str="len"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[0]});

    lua_table_add(lib_string,(lua_val_t){.type=LUA_STRING,.as.str="sub"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[1]});

    lua_table_add(lib_string,(lua_val_t){.type=LUA_STRING,.as.str="format"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[2]});


    return lib_string;
}

lua_val_t builtin_os_exit(vm_context_t *ctx,uint8_t num_args){
    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i)
        args[i] = stack_pop(ctx->stack);

    int exit_code;

    if(num_args < 1) exit_code = 0;
    else exit_code = lua_val_integral_to_int(args[0]);

    free(args);
    exit(exit_code);
}

lua_table_t *get_lib_os(){
    lua_table_t *lib_os = malloc(sizeof(lua_table_t));
    lua_table_init(lib_os);

    lua_lambda_t* aux = calloc(1,sizeof(lua_lambda_t));
    aux[0].builtin = builtin_os_exit;

    lua_table_add(lib_os,(lua_val_t){.type=LUA_STRING,.as.str="exit"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[0]});

    return lib_os;
}

lua_val_t builtin_table_unpack(vm_context_t *ctx,uint8_t num_args){
    // We will use a non orthodox method to implement this
    // We will directly push to the stack some of the values
    // and return the last value
    // this is an emulation of a function with multiple return values

    lua_val_t *args = calloc(num_args,sizeof(lua_val_t));
    for(int i = num_args-1 ; i >= 0 ; --i)
        args[i] = stack_pop(ctx->stack);

    lua_val_t tab = args[0];
    free(args);

    if(tab.type != LUA_TABLE){
        RUNTIME_ERROR("bad argument #1 to 'unpack' (table expected, got %s)",
        lua_type_as_string(tab.type));
    }
    uint64_t tab_sz = lua_table_arr_size(tab.as.tab);

    // push eveyyone but the last element
    for(uint64_t i = 1 ; i <= tab_sz-1 ; ++i){
        lua_val_t idx = (lua_val_t){.type=LUA_INT,.as.integer=i};
        stack_push(ctx->stack,lua_table_get(tab.as.tab,idx));
    }

    // return the last element
    return lua_table_get(tab.as.tab,(lua_val_t){.type=LUA_INT,.as.integer=tab_sz});
}

lua_table_t *get_lib_table(){
    lua_table_t *lib_table = malloc(sizeof(lua_table_t));
    lua_table_init(lib_table);

    lua_lambda_t* aux = calloc(1,sizeof(lua_lambda_t));
    aux[0].builtin = builtin_table_unpack;

    lua_table_add(lib_table,(lua_val_t){.type=LUA_STRING,.as.str="unpack"},
    (lua_val_t){.type=LUA_LAMBDA,.as.lmb=&aux[0]});

    return lib_table;
}

void init_globals(lua_table_t *_G){
    lua_table_init(_G);
    lua_lambda_t *aux = calloc(3,sizeof(lua_lambda_t));
    aux[0].builtin = builtin_print;
    aux[1].builtin = builtin_type;
    aux[2].builtin = builtin_tonumber;

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="print"},
        (lua_val_t){
            .type=LUA_LAMBDA,
            .as.lmb=&aux[0]
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="type"},
        (lua_val_t){
            .type=LUA_LAMBDA,
            .as.lmb=&aux[1]
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="tonumber"},
        (lua_val_t){
            .type=LUA_LAMBDA,
            .as.lmb=&aux[2]
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="math"},
        (lua_val_t){
            .type=LUA_TABLE,
            .as.tab=get_lib_math()
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="io"},
        (lua_val_t){
            .type=LUA_TABLE,
            .as.tab=get_lib_io()
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="string"},
        (lua_val_t){
            .type=LUA_TABLE,
            .as.tab=get_lib_string()
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="os"},
        (lua_val_t){
            .type=LUA_TABLE,
            .as.tab=get_lib_os()
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="table"},
        (lua_val_t){
            .type=LUA_TABLE,
            .as.tab=get_lib_table()
        }
    );

    lua_table_add(
        _G,
        (lua_val_t){.type=LUA_STRING,.as.str="_G"},
        (lua_val_t){
            .type=LUA_TABLE,
            .as.tab=_G
        }
    );
}

upvalue_t *get_upval(vm_context_t *ctx,func_decl_t decl, uint16_t idx){
    bool in_parent_stack = ctx->upval_arena.idxs[decl.upval.start+2*idx];
    int64_t upval_idx = ctx->upval_arena.idxs[decl.upval.start+2*idx+1];
    if(in_parent_stack){
        // first look for an already existing reference...
        upvalue_t **prev = &ctx->stack->open_upvals;
        upvalue_t *head = ctx->stack->open_upvals;
        while(head != NULL){
            if(head->location == &ctx->stack->data[upval_idx])
                return head;
            prev = &head->next;
            head = head->next;
        }
        // if you never find it, create a new one
        upvalue_t *up = malloc(sizeof(upvalue_t));
        up->next = NULL;
        *prev = up; // add to list of open_upvals
        up->location = &ctx->stack->data[upval_idx];
        return up;
    }else{
        if(ctx->current_closure == NULL){
            RUNTIME_ERROR(
            "bad binary format "
              "(either corrupted chunk or non-implemented feature)\n"
              "non implemented features are:\n"
              "\t* multiple return values\n"
              "\t* most stdlib functions\n");
        }
        // current_closure is never NULL here,
        // unless the bytecode is corrupted
        return ctx->current_closure->upvals[upval_idx];
    }
}

lua_val_t vm_run(vm_context_t *ctx){
    while(ctx->ic < ctx->is->size){
        instruction_t inst = ctx->is->data[ctx->ic];
        switch(inst.op){
            case INT:{
                lua_val_t val = {.type=LUA_INT};
                val.as.integer = inst.arg;
                stack_push(ctx->stack,val);
                break;
            }
            break;
            case FLOAT:{
                lua_val_t val = {.type=LUA_FLOAT};
                val.as.flt = bits_to_double(inst.arg);
                stack_push(ctx->stack,val);
                break;
            }
            break;
            case STRING:{
                lua_val_t val = {.type=LUA_STRING};
                val.as.str = const_table_get(ctx->ct,inst.arg);
                stack_push(ctx->stack,val);
            }
            break;
            case NIL:{
                lua_val_t val = {.type=LUA_NIL};
                stack_push(ctx->stack,val);
            }
            break;
            case NEWTABLE:{
            /*
                INT 1          | [1] base: 1
                STRING "one"   | [1,"one"] base: 2
                INT 2          | [1,"one",2] base: 3
                STRING "two"   | [1,"one",2,"two"] base: 4
                INT 3          | [1,"one",2,"two",3] base: 5
                STRING "three" | [1,"one",2,"two",3,"three"] base: 6
                NEWTABLE 3     | [tab{1:"one",2:"two",3:"three"}] base: 1
            */
                lua_val_t val = {.type=LUA_TABLE};
                val.as.tab = malloc(sizeof(lua_table_t));
                lua_table_init(val.as.tab);
                // TODO deallocate this later in the GC
                for(int _ = 0 ; _ < inst.arg ; ++_){
                    lua_val_t v = stack_pop(ctx->stack);
                    lua_val_t k = stack_pop(ctx->stack);
                    lua_table_add(val.as.tab,k,v);
                }
                stack_push(ctx->stack,val);
            }
            break;
            case CMD_TRUE:{
                lua_val_t val = {.type=LUA_BOOL};
                val.as.boolean = true;
                stack_push(ctx->stack,val);
            }
            break;
            case CMD_FALSE:{
                lua_val_t val = {.type=LUA_BOOL};
                val.as.boolean = false;
                stack_push(ctx->stack,val);
            }
            break;
            case ADD:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = val1.as.integer + val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer + val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt + val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt + val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else{
                    char* wrong_type;
                    if(val1.type == LUA_INT || val1.type == LUA_FLOAT){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
            }
            break;
            case SUB:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = val1.as.integer - val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer - val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt - val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt - val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else{
                    char* wrong_type;
                    if(val1.type == LUA_INT || val1.type == LUA_FLOAT){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
            }
            break;
            case MUL:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = val1.as.integer * val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer * val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt * val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt * val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else{
                    char* wrong_type;
                    if(val1.type == LUA_INT || val1.type == LUA_FLOAT){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
            }
            break;
            case DIV:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer / (double) val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer / val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt / val2.as.integer;
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt / val2.as.flt;
                    stack_push(ctx->stack,val3);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
            }
            break;
            case DIVINT:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);

                if(val2.type == LUA_INT && val2.as.integer == 0)
                    RUNTIME_ERROR("attempt to divide by zero");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = floor(val1.as.integer / (double) val2.as.integer);
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = floor(val1.as.integer / val2.as.flt);
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = floor(val1.as.flt / val2.as.integer);
                    stack_push(ctx->stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = floor(val1.as.flt / val2.as.flt);
                    stack_push(ctx->stack,val3);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
            }
            break;
            case POW:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                double aux;
                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = pow(val1.as.integer,val2.as.integer);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = pow(val1.as.integer,val2.as.flt);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = pow(val1.as.flt,val2.as.integer);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = pow(val1.as.flt,val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
                lua_val_t val3 = {.type=LUA_FLOAT};
                val3.as.flt = aux;
                stack_push(ctx->stack,val3);
            }
            break;
            case MOD:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);

                if(val1.type == LUA_INT
                && (    (val2.type == LUA_INT && val2.as.integer == 0)
                     || (val2.type == LUA_FLOAT && val2.as.flt == 0.0)))
                    RUNTIME_ERROR("attempt to perform 'n%%0'");

                double aux;
                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = fmod(val1.as.integer,val2.as.integer);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = fmod(val1.as.integer,val2.as.flt);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = fmod(val1.as.flt,val2.as.integer);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = fmod(val1.as.flt,val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }

                if(val2.type == LUA_FLOAT && (aux != 0 && (aux < 0) != (val2.as.flt < 0)))
                    aux += val2.as.flt;
                else if(val2.type == LUA_INT && (aux != 0 && (aux < 0) != (val2.as.integer < 0)))
                    aux += val2.as.integer;


                if(aux == (int64_t) aux){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = aux;
                    stack_push(ctx->stack,val3);
                }else{
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = aux;
                    stack_push(ctx->stack,val3);
                }
            }
            break;
            case BAND:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                int64_t aux;
                if(!(lua_val_is_integral(val1) && lua_val_is_integral(val2)))
                    RUNTIME_ERROR("number has no integer representation");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = val1.as.integer & val2.as.integer;
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = val1.as.integer & (int64_t)val2.as.flt;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = ((int64_t)val1.as.flt) & val2.as.integer;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = ((int64_t)val1.as.flt) & ((int64_t)val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
                lua_val_t val3 = {.type=LUA_INT};
                val3.as.integer = aux;
                stack_push(ctx->stack,val3);
            }
            break;
            case XOR:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                int64_t aux;
                if(!(lua_val_is_integral(val1) && lua_val_is_integral(val2)))
                    RUNTIME_ERROR("number has no integer representation");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = val1.as.integer ^ val2.as.integer;
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = val1.as.integer ^ (int64_t)val2.as.flt;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = ((int64_t)val1.as.flt) ^ val2.as.integer;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = ((int64_t)val1.as.flt) ^ ((int64_t)val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
                lua_val_t val3 = {.type=LUA_INT};
                val3.as.integer = aux;
                stack_push(ctx->stack,val3);
            }
            break;
            case BOR:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                int64_t aux;
                if(!(lua_val_is_integral(val1) && lua_val_is_integral(val2)))
                    RUNTIME_ERROR("number has no integer representation");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = val1.as.integer | val2.as.integer;
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = val1.as.integer | (int64_t)val2.as.flt;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = ((int64_t)val1.as.flt) | val2.as.integer;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = ((int64_t)val1.as.flt) | ((int64_t)val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
                lua_val_t val3 = {.type=LUA_INT};
                val3.as.integer = aux;
                stack_push(ctx->stack,val3);
            }
            break;
            case RSHIFT:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                int64_t aux;
                if(!(lua_val_is_integral(val1) && lua_val_is_integral(val2)))
                    RUNTIME_ERROR("number has no integer representation");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = val1.as.integer >> val2.as.integer;
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = val1.as.integer >> (int64_t)val2.as.flt;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = ((int64_t)val1.as.flt) >> val2.as.integer;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = ((int64_t)val1.as.flt) >> ((int64_t)val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
                lua_val_t val3 = {.type=LUA_INT};
                val3.as.integer = aux;
                stack_push(ctx->stack,val3);
            }
            break;
            case LSHIFT:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                int64_t aux;
                if(!(lua_val_is_integral(val1) && lua_val_is_integral(val2)))
                    RUNTIME_ERROR("number has no integer representation");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    aux = val1.as.integer << val2.as.integer;
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    aux = val1.as.integer << (int64_t)val2.as.flt;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    aux = ((int64_t)val1.as.flt) << val2.as.integer;
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    aux = ((int64_t)val1.as.flt) << ((int64_t)val2.as.flt);
                }else{
                    char* wrong_type;
                    if(lua_val_is_number(val1)){
                        wrong_type = lua_type_as_string(val2.type);
                    }else{
                        wrong_type = lua_type_as_string(val1.type);
                    }
                    RUNTIME_ERROR("attempt to perform arithmetic on a %s value",wrong_type);
                }
                lua_val_t val3 = {.type=LUA_INT};
                val3.as.integer = aux;
                stack_push(ctx->stack,val3);
            }
            break;
            case CAT:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                char b1[64], b2[64];
                char* s1 = cat_operand(val1, b1);
                char* s2 = cat_operand(val2, b2);

                size_t n1 = strlen(s1), n2 = strlen(s2);
                char* out = malloc(n1 + n2 + 1);
                memcpy(out, s1, n1);
                memcpy(out + n1, s2, n2 + 1);

                lua_val_t val3 = {.type = LUA_STRING};
                val3.as.str = out;
                stack_push(ctx->stack, val3);
            }
            break;
            case LT:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp < 0);
                    stack_push(ctx->stack,val3);
                    break;
                }

                lua_val_t val3 = {.type=LUA_BOOL};
                if(val1.type == LUA_INT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.integer < val2.as.integer;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.flt < val2.as.integer;
                else if(val1.type == LUA_INT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.integer < val2.as.flt;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.flt < val2.as.flt;
                else{
                    RUNTIME_ERROR("attempt to compare %s with %s",
                        lua_type_as_string(val1.type),
                        lua_type_as_string(val2.type)
                    );
                }
                stack_push(ctx->stack,val3);
            }
            break;
            case LEQ:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp <= 0);
                    stack_push(ctx->stack,val3);
                    break;
                }

                lua_val_t val3 = {.type=LUA_BOOL};
                if(val1.type == LUA_INT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.integer <= val2.as.integer;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.flt <= val2.as.integer;
                else if(val1.type == LUA_INT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.integer <= val2.as.flt;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.flt <= val2.as.flt;
                else{
                    RUNTIME_ERROR("attempt to compare %s with %s",
                        lua_type_as_string(val1.type),
                        lua_type_as_string(val2.type)
                    );
                }
                stack_push(ctx->stack,val3);
            }
            break;
            case GT:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp > 0);
                    stack_push(ctx->stack,val3);
                    break;
                }

                lua_val_t val3 = {.type=LUA_BOOL};
                if(val1.type == LUA_INT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.integer > val2.as.integer;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.flt > val2.as.integer;
                else if(val1.type == LUA_INT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.integer > val2.as.flt;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.flt > val2.as.flt;
                else{
                    RUNTIME_ERROR("attempt to compare %s with %s",
                        lua_type_as_string(val1.type),
                        lua_type_as_string(val2.type)
                    );
                }
                stack_push(ctx->stack,val3);
            }
            break;
            case GEQ:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp >= 0);
                    stack_push(ctx->stack,val3);
                    break;
                }

                lua_val_t val3 = {.type=LUA_BOOL};
                if(val1.type == LUA_INT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.integer >= val2.as.integer;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_INT)
                    val3.as.boolean = val1.as.flt >= val2.as.integer;
                else if(val1.type == LUA_INT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.integer >= val2.as.flt;
                else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT)
                    val3.as.boolean = val1.as.flt >= val2.as.flt;
                else{
                    RUNTIME_ERROR("attempt to compare %s with %s",
                        lua_type_as_string(val1.type),
                        lua_type_as_string(val2.type)
                    );
                }
                stack_push(ctx->stack,val3);
            }
            break;
            case EQ:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                lua_val_t val3 = {.type=LUA_BOOL};
                val3.as.boolean = lua_val_eq(val1,val2);
                stack_push(ctx->stack,val3);
            }
            break;
            case NEQ:{
                lua_val_t val2 = stack_pop(ctx->stack);
                lua_val_t val1 = stack_pop(ctx->stack);
                lua_val_t val3 = {.type=LUA_BOOL};
                val3.as.boolean = !lua_val_eq(val1,val2);
                stack_push(ctx->stack,val3);
            }
            break;
            case NEG:{
                lua_val_t val1 = stack_pop(ctx->stack);
                lua_val_t val2 = {.type=val1.type};
                switch(val1.type){
                    case LUA_INT:
                        val2.as.integer = -val1.as.integer;
                        break;
                    case LUA_FLOAT:
                        val2.as.flt = -val1.as.flt;
                        break;
                    default:
                        RUNTIME_ERROR("attempt to perform arithmetic on a %s value",
                            lua_type_as_string(val1.type)
                        );
                }
                stack_push(ctx->stack,val2);
            }
            break;
            case LNOT:{
                lua_val_t val1 = stack_pop(ctx->stack);
                lua_val_t val2 = {.type=LUA_BOOL};
                val2.as.boolean = !lua_val_is_truthy(val1);
                stack_push(ctx->stack,val2);
            }
            break;
            case SIZE:{
                lua_val_t val1 = stack_pop(ctx->stack);
                lua_val_t val2 = {.type=LUA_INT};
                switch(val1.type){
                    case LUA_STRING:
                        val2.as.integer = strlen(val1.as.str);
                        break;
                    case LUA_TABLE:
                        val2.as.integer = lua_table_arr_size(val1.as.tab);
                        break;
                    default:
                        RUNTIME_ERROR(
                            "attempt to get length of a %s value",
                            lua_type_as_string(val1.type)
                        );
                }
                stack_push(ctx->stack,val2);
            }
            break;
            case BNOT:{
                lua_val_t val1 = stack_pop(ctx->stack);
                lua_val_t val2 = lua_val_get_integer_representation(val1);
                val2.as.integer = ~val2.as.integer;
                stack_push(ctx->stack,val2);
            }
            break;
            case DUP:
                stack_dup(ctx->stack);
            break;
            case POP:
                (void) stack_pop(ctx->stack);
            break;
            case JMP:
                ctx->ic = ctx->ic + inst.arg - 1;
            break;
            case JMPTRUE:{
                lua_val_t val = stack_pop(ctx->stack);
                if(lua_val_is_truthy(val)){
                    ctx->ic = ctx->ic + inst.arg - 1;
                }
            }
            break;
            case JMPFALSE:{
                lua_val_t val = stack_pop(ctx->stack);
                if(!lua_val_is_truthy(val)){
                    ctx->ic = ctx->ic + inst.arg - 1;
                }
            }
            break;
            case GETLOCAL:{
                lua_val_t val = stack_get_at(ctx->stack,inst.arg);
                stack_push(ctx->stack,val);
            }
            break;
            case SETLOCAL:{
                lua_val_t val = stack_pop(ctx->stack);
                stack_set_at(ctx->stack,inst.arg,val);
            }
            break;
            case GETGLOBAL:{
                char* name = const_table_get(ctx->ct,inst.arg);
                lua_val_t val = lua_table_get(ctx->_G,(lua_val_t){.type=LUA_STRING,.as.str=name});
                stack_push(ctx->stack,val);
            }
            break;
            case SETGLOBAL:{
                char* name = const_table_get(ctx->ct,inst.arg);
                lua_val_t val = stack_pop(ctx->stack);
                lua_table_add(ctx->_G,(lua_val_t){.type=LUA_STRING,.as.str=name},val);
            }
            break;
            case SETTABLE:{
                lua_val_t idx = stack_pop(ctx->stack);
                lua_val_t tab = stack_pop(ctx->stack);
                lua_val_t val = stack_pop(ctx->stack);
                if(tab.type != LUA_TABLE)
                    RUNTIME_ERROR("attempt to index a %s value",
                    lua_type_as_string(tab.type));
                lua_table_add(tab.as.tab,idx,val);
            }
            break;
            case GETTABLE:{
                lua_val_t idx = stack_pop(ctx->stack);
                lua_val_t tab = stack_pop(ctx->stack);
                if(tab.type != LUA_TABLE)
                    RUNTIME_ERROR("attempt to index a %s value",
                    lua_type_as_string(tab.type));
                lua_val_t val = lua_table_get(tab.as.tab,idx);
                stack_push(ctx->stack,val);
            }
            break;
            case CALL:{
                lua_val_t func = stack_pop(ctx->stack);
                if(func.type != LUA_LAMBDA)
                    RUNTIME_ERROR("attempt to call a %s value",
                    lua_type_as_string(func.type));

                if(func.as.lmb->builtin != NULL){
                    lua_val_t retval = func.as.lmb->builtin(ctx,inst.arg);
                    stack_push(ctx->stack,retval);
                }else{
                    // TODO closures
                    stack_t *new_stack = malloc(sizeof(stack_t));
                    new_stack->base = 0;
                    new_stack->open_upvals = NULL;
                    stack_t *old_stack = ctx->stack;
                    uint64_t old_ic    = ctx->ic;
                    closure_t *old_closure = ctx->current_closure;
                    ctx->current_closure = func.as.lmb->closure;
                    ctx->stack = new_stack;
                    func_decl_t decl = ctx->func_decls[func.as.lmb->decl_idx];
                    ctx->ic = decl.jmp_addr;

                    // moves args to the new stack
                    for(int i = 0 ; i < inst.arg ; ++i){
                        lua_val_t arg = old_stack->data[old_stack->base - inst.arg + i];
                        stack_push(new_stack,arg);
                    }
                    for(int i = 0 ; i < inst.arg ; ++i){
                        stack_pop(old_stack);
                    }

                    // fix stack with the correct number of function arguments
                    if((uint64_t)decl.nparams > ctx->stack->base){
                        uint64_t n_of_missing_args = decl.nparams - ctx->stack->base;
                        for(uint64_t i = 0 ; i < n_of_missing_args ; ++i)
                            stack_push(ctx->stack,(lua_val_t){.type=LUA_NIL});
                    }else if((uint64_t)decl.nparams < ctx->stack->base){
                        uint64_t n_of_extra_args = ctx->stack->base - decl.nparams;
                        for(uint64_t i = 0 ; i < n_of_extra_args ; ++i)
                            stack_pop(ctx->stack);
                    }

                    // TODO capture upvals etc...

                    lua_val_t retval = vm_run(ctx);
                    // Here we need to get every upvalue that points into
                    // the function's stack, and close that.
                    upvalue_t *head = ctx->stack->open_upvals;
                    while(head != NULL){
                        head->closed = *head->location;
                        head->location = &head->closed;
                        head = head->next;
                    }
                    free(new_stack);
                    ctx->ic = old_ic;
                    ctx->stack = old_stack;
                    ctx->current_closure = old_closure;
                    stack_push(ctx->stack,retval);
                }

            }
            break;
            case RET:{
                if(ctx->stack->base < 1)
                    // this should never happen!
                    RUNTIME_ERROR("bad binary format "
                    "(either corrupted chunk or non-implemented feature)\n"
                    "non implemented features are:\n"
                    // "\t* function definitions\n"
                    // "\t* return statements\n"
                    "\t* multiple return values\n"
                    "\t* most stdlib functions\n");

                return ctx->stack->data[ctx->stack->base-1];
            }
            break;
            // TODO move this to the new place
            // case FUNCDEF:{
            //     if((uint64_t)inst.arg > ctx->stack->base){
            //         uint64_t n_of_missing_args = inst.arg - ctx->stack->base;
            //         for(uint64_t i = 0 ; i < n_of_missing_args ; ++i)
            //             stack_push(ctx->stack,(lua_val_t){.type=LUA_NIL});
            //     }else if((uint64_t)inst.arg < ctx->stack->base){
            //         uint64_t n_of_extra_args = ctx->stack->base - inst.arg;
            //         for(uint64_t i = 0 ; i < n_of_extra_args ; ++i)
            //             stack_pop(ctx->stack);
            //     }
            // }
            // break;
            case NEWLMB:{
                lua_lambda_t *lmb = malloc(sizeof(lua_lambda_t));
                lmb->builtin = NULL;
                lmb->decl_idx = inst.arg;
                lmb->closure = malloc(sizeof(closure_t));
                func_decl_t decl = ctx->func_decls[lmb->decl_idx];
                lmb->closure->n_upvals = (decl.upval.start <= decl.upval.end) ?
                    (decl.upval.end - decl.upval.start + 1)/2 : 0 ;

                for(int i = 0 ; i < lmb->closure->n_upvals ; ++i){
                    lmb->closure->upvals[i] = get_upval(ctx,decl,i);
                }

                lua_val_t val = {
                    .type=LUA_LAMBDA,
                    .as.lmb=lmb
                };
                stack_push(ctx->stack,val);
            }
            break;
            case GETUPVAL:{
                lua_val_t *val = ctx->current_closure->upvals[inst.arg]->location;
                stack_push(ctx->stack,*val);
            }
            break;
            case SETUPVAL:{
                lua_val_t val = stack_pop(ctx->stack);
                *ctx->current_closure->upvals[inst.arg]->location = val;
            }
            break;
            case INVALID: default:
                RUNTIME_ERROR("bad binary format "
                "(either corrupted chunk or non-implemented feature)\n"
                "non implemented features are:\n"
                // "\t* function definitions\n"
                // "\t* return statements\n"
                "\t* multiple return values\n"
                "\t* most stdlib functions\n");
        }
        ctx->ic++;
    }
    return (lua_val_t){.type=LUA_NIL};
}
