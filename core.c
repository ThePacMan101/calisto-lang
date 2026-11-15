#include "core.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>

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
        case LUA_TABLE: case LUA_LAMBDA: case LUA_INT:
            x  = val.as.integer; // I only care about the bits...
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

void vm_run(vm_context_t *ctx){
    stack_t stack = {.base=0};
    heap_t heap;
    ctx->stack = &stack;
    ctx->heap  = &heap;
    uint64_t ic = 0;
    while(ic < ctx->is->size){
        instruction_t inst = ctx->is->data[ic];
        switch(inst.op){
            case INT:{
                lua_val_t val = {.type=LUA_INT};
                val.as.integer = inst.arg;
                stack_push(&stack,val);
                break;
            }
            break;
            case FLOAT:{
                lua_val_t val = {.type=LUA_FLOAT};
                val.as.flt = bits_to_double(inst.arg);
                stack_push(&stack,val);
                break;
            }
            break;
            case STRING:{
                lua_val_t val = {.type=LUA_STRING};
                val.as.str = const_table_get(ctx->ct,inst.arg);
                stack_push(&stack,val);
            }
            break;
            case NIL:{
                lua_val_t val = {.type=LUA_NIL};
                stack_push(&stack,val);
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
                    lua_val_t v = stack_pop(&stack);
                    lua_val_t k = stack_pop(&stack);
                    lua_table_add(val.as.tab,k,v);
                }
                stack_push(&stack,val);
            }
            break;
            case CMD_TRUE:{
                lua_val_t val = {.type=LUA_BOOL};
                val.as.boolean = true;
                stack_push(&stack,val);
            }
            break;
            case CMD_FALSE:{
                lua_val_t val = {.type=LUA_BOOL};
                val.as.boolean = false;
                stack_push(&stack,val);
            }
            break;
            case ADD:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = val1.as.integer + val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer + val2.as.flt;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt + val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt + val2.as.flt;
                    stack_push(&stack,val3);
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
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = val1.as.integer - val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer - val2.as.flt;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt - val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt - val2.as.flt;
                    stack_push(&stack,val3);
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
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = val1.as.integer * val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer * val2.as.flt;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt * val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt * val2.as.flt;
                    stack_push(&stack,val3);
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
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer / (double) val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.integer / val2.as.flt;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt / val2.as.integer;
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = val1.as.flt / val2.as.flt;
                    stack_push(&stack,val3);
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
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);

                if(val2.type == LUA_INT && val2.as.integer == 0)
                    RUNTIME_ERROR("attempt to divide by zero");

                if(val1.type == LUA_INT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_INT};
                    val3.as.integer = floor(val1.as.integer / (double) val2.as.integer);
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_INT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = floor(val1.as.integer / val2.as.flt);
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_INT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = floor(val1.as.flt / val2.as.integer);
                    stack_push(&stack,val3);
                }else if(val1.type == LUA_FLOAT && val2.type == LUA_FLOAT){
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = floor(val1.as.flt / val2.as.flt);
                    stack_push(&stack,val3);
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
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val3);
            }
            break;
            case MOD:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);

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
                    stack_push(&stack,val3);
                }else{
                    lua_val_t val3 = {.type=LUA_FLOAT};
                    val3.as.flt = aux;
                    stack_push(&stack,val3);
                }
            }
            break;
            case BAND:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val3);
            }
            break;
            case XOR:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val3);
            }
            break;
            case BOR:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val3);
            }
            break;
            case RSHIFT:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val3);
            }
            break;
            case LSHIFT:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val3);
            }
            break;
            case CAT:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                char b1[64], b2[64];
                char* s1 = cat_operand(val1, b1);
                char* s2 = cat_operand(val2, b2);

                size_t n1 = strlen(s1), n2 = strlen(s2);
                char* out = malloc(n1 + n2 + 1);
                memcpy(out, s1, n1);
                memcpy(out + n1, s2, n2 + 1);

                lua_val_t val3 = {.type = LUA_STRING};
                val3.as.str = out;
                stack_push(&stack, val3);
            }
            break;
            case LT:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp < 0);
                    stack_push(&stack,val3);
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
                stack_push(&stack,val3);
            }
            break;
            case LEQ:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp <= 0);
                    stack_push(&stack,val3);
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
                stack_push(&stack,val3);
            }
            break;
            case GT:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp > 0);
                    stack_push(&stack,val3);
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
                stack_push(&stack,val3);
            }
            break;
            case GEQ:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                if(val1.type == val2.type && val1.type == LUA_STRING){
                    int cmp = strcmp(val1.as.str,val2.as.str);
                    lua_val_t val3 = {.type=LUA_BOOL};
                    val3.as.boolean = (cmp >= 0);
                    stack_push(&stack,val3);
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
                stack_push(&stack,val3);
            }
            break;
            case EQ:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                lua_val_t val3 = {.type=LUA_BOOL};
                val3.as.boolean = lua_val_eq(val1,val2);
                stack_push(&stack,val3);
            }
            break;
            case NEQ:{
                lua_val_t val2 = stack_pop(&stack);
                lua_val_t val1 = stack_pop(&stack);
                lua_val_t val3 = {.type=LUA_BOOL};
                val3.as.boolean = !lua_val_eq(val1,val2);
                stack_push(&stack,val3);
            }
            break;
            case NEG:{
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val2);
            }
            break;
            case LNOT:{
                lua_val_t val1 = stack_pop(&stack);
                lua_val_t val2 = {.type=LUA_BOOL};
                val2.as.boolean = !lua_val_is_truthy(val1);
                stack_push(&stack,val2);
            }
            break;
            case SIZE:{
                lua_val_t val1 = stack_pop(&stack);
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
                stack_push(&stack,val2);
            }
            break;
            case BNOT:{
                lua_val_t val1 = stack_pop(&stack);
                lua_val_t val2 = lua_val_get_integer_representation(val1);
                val2.as.integer = ~val2.as.integer;
                stack_push(&stack,val2);
            }
            break;
            case DUP:
                stack_dup(&stack);
            break;
            case POP:
                (void) stack_pop(&stack);
            break;
            case JMP:
                ic = ic + inst.arg - 1;
            break;
            case JMPTRUE:{
                lua_val_t val = stack_pop(&stack);
                if(lua_val_is_truthy(val)){
                    ic = ic + inst.arg - 1;
                }
            }
            break;
            case JMPFALSE:{
                lua_val_t val = stack_pop(&stack);
                if(!lua_val_is_truthy(val)){
                    ic = ic + inst.arg - 1;
                }
            }
            break;
            case GETLOCAL:{
                lua_val_t val = stack_get_at(&stack,inst.arg);
                stack_push(&stack,val);
            }
            break;
            case SETLOCAL:{
                lua_val_t val = stack_pop(&stack);
                stack_set_at(&stack,inst.arg,val);
            }
            break;
            case GETGLOBAL:{
                // TODO
            }
            break;
            case SETGLOBAL:{
                // TODO
            }
            break;
            case SETTABLE:{
                // TODO
            }
            break;
            case GETTABLE:{
                // TODO
            }
            break;
            case CALL:{
                // TODO
            }
            break;

            case INVALID: default:
                RUNTIME_ERROR("bad binary format (corrupted chunk)");
        }
        ic++;
    }
    return;
}
