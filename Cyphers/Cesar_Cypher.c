#include <stdio.h>
#include <time.h>

// KEYS
int CESAR_ADD = 1;

const char input_file[] = "../../../carga3.txt";
const char output_file[] = "resultado0.txt";

char cesarCypher(int c) {
    // CODIFICACIÓN DEL CARÁCTER
    if (CESAR_ADD != 0) {
        if (c == 90) {
          c = 64+CESAR_ADD;
        } else if (c == 122) {
          c = 96+CESAR_ADD;
        } else if((c>=65 && c<90) || (c>=97 && c<122)) { // Sólo codificamos letras en inglés
            c = c + CESAR_ADD;
        }
    }
    return c;
}

int main() {
    FILE *f_in;
    f_in = fopen(input_file, "r");
    if (f_in == NULL) {
        perror("Error al abrir el archivo de entrada\n");
        return 1;
    }

    FILE *f_out;
    f_out = fopen(output_file, "w");
    if (f_out == NULL) {
        perror("Error al abrir el archivo de salida\n");
        fclose(f_in);
        return 1;
    }
    int c;
    CESAR_ADD = CESAR_ADD % 26; // Cualquier número CESAR_ADD mayor que el tamaño del alfabeto no es más que empezar de nuevo la rueda
    while ((c = fgetc(f_in)) != EOF) {  // Leer carácter a carácter hasta EOF
        fputc(cesarCypher(c), f_out);
    }

    fclose(f_in);
    fclose(f_out);
    return 0;
}
