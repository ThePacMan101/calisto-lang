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

typedef struct _const_table_t{
    char* data;
    unsigned int* starts;
    unsigned int count;
    unsigned int max;
    unsigned int data_max;
}const_table_t;

void const_table_init(const_table_t *ct){
    ct->data_max  = 1024;
    ct->data = malloc(sizeof(char)*(ct->data_max));

    ct->count = 0;
    ct->max = 128;
    ct->starts = calloc(ct->max,sizeof(unsigned int));
}

void unescape_string(char* str){
    unsigned int dst_idx = 0;
    unsigned int src_idx = 0;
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

void const_table_add(const_table_t *ct, char* c, unsigned int size){
    unsigned int data_idx = ct->starts[ct->count];
    if(data_idx + size > ct->data_max){
        do{
            ct->data_max = ct->data_max*2;
        }while(data_idx + size > ct->data_max);
        ct->data = (char*) realloc(ct->data,ct->data_max);
        CHECK(ct->data,"Not enough memory for const table");
    }
    if(ct->count >= ct->max){
        ct->max = ct->max*2;
        ct->starts = (unsigned int*) realloc(ct->starts, ct->max * sizeof(unsigned int));
        CHECK(ct->starts,"Not enough memory for const table");
    }
    ct->starts[ct->count+1] = ct->starts[ct->count] + size;
    ct->count++;
    memcpy( ct->data + data_idx , c , sizeof(char) * size);
}

char* const_table_get(const_table_t *ct, unsigned int idx){
    CHECK(idx < ct->count, "Tried accessing out of bounds constant from const table");
    return &ct->data[ct->starts[idx]];
}

void const_table_show(const_table_t *ct){
    if(!ct) return;
    for(unsigned int i = 0 ; i < ct->count ; ++i){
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

    fprintf(stderr,"\t.Consts\n");
    const_table_show(&const_table);

    fscanf(fp,".Globals\n");
    const_table_t globals_table;
    const_table_init(&globals_table);

    while(true){
        fscanf(fp," ");
        int c = getc(fp);
        if(c == EOF || c == '.'){
            ungetc(c,fp);
            break;
        }
        fscanf(fp,"%*x:\t[[");
        fscanf(fp,"%[^\n]",buff);
        int string_size = strlen(buff);
        buff[string_size]='\0';
        const_table_add(&globals_table,buff,string_size+1);
    }

    fprintf(stderr,"\t.Globals\n");
    const_table_show(&globals_table);

    fclose(fp);
    exit(0);
}
