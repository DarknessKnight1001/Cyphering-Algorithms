#include <stdio.h>
#include <stdlib.h>
#include <time.h>

const long ESPACIO_TOTAL = 1; // num GB que generar
const long TOTAL_CARACTERES = ESPACIO_TOTAL*1024*1024*1024;

int probLetra = 50; // % de que sea una letra
int probNum = 40; // % de que sea un número

char generarCaracter() {
    int min = 1, max = 100;
    
    int rand_num = min + rand() % (max - min + 1);
    
    // Generar caracteres de distinto tipo de forma pseudoaleatoria
    if(rand_num < probLetra){                       // 50%
        return 'a' + (rand() % 26);
    } else if (rand_num < (probLetra+probNum)) {    // 40%
        return '0' + (rand() % 10);
    } else {                                        // 10% 
        return ' ' + (rand() % 15);
    }
}

int main() {
    FILE* fichero;
    fichero = fopen("carga0.txt", "wt");
    for (long i=0; i<TOTAL_CARACTERES; i++){
        fputc(generarCaracter(), fichero);
    }
    printf("Voy a crear un fichero de texto aleatorio de %i GB \n", ESPACIO_TOTAL);
    srand(time(NULL));
    printf("%c \n", generarCaracter());
    return 0;
}
