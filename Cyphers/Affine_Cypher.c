#include <stdio.h>

// KEYS
const int K1 = 7;
const int K2 = 10;

const char input_file[] = "../../../carga3.txt";
const char output_file[] = "resultado1.txt";


char affineCypher(int c) {
    // CODIFICACIÓN DEL CARÁCTER (sólo codificamos letras en inglés):
    if(c>=65 && c<=90) { // MAYUS
        c=c-65;
        c = ((K1*c+K2)%26)+65;
        
    } else if (c>=97 && c<=122){ // minus
        c=c-97;
        c = ((K1*c+K2)%26)+97;
    }
    
    return c;
}

void main() {
    FILE *f_in;
    f_in = fopen(input_file, "r");
    if (f_in == NULL) {
        perror("Error al abrir el archivo de entrada");
    }
    
    FILE *f_out;
    f_out = fopen(output_file, "w");
    if (f_out == NULL) {
        perror("Error al abrir el archivo de salida");
        fclose(f_in);
    }

    int c;
    while ((c = fgetc(f_in)) != EOF) {  // Leer carácter a carácter hasta EOF
        fputc(affineCypher(c), f_out);
    }

    fclose(f_in);
    fclose(f_out);
}
