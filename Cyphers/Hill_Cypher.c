#include <stdio.h>
#include <string.h>

#define N 3 // Tamaño del lado de la matriz

// KEYS:
const int K1[N][N] = {  // Matriz clave INVERTIBLE 3x3 con valores iniciales
        {11, 0, 3},
        {9, 22, 0},
        {6, 6, 11}
    };

int trozoAEncriptar[N];
char trozoEncriptado[N];
int typeMarker[N];

const char input_file[] = "../../../carga3.txt";
const char output_file[] = "resultadoHC.txt";
int type_marker;


void multiplicar_matrices() {
    // Donde trozoAEncriptar es una matriz de N filas y 1 columna
    int suma;
    for (int i=0; i<N; i++) { // Se itera a través de cada fila de K1
        suma = 0; // Es donde se almacenará el valor final 
        for (int j=0; j<N; j++) {
            suma += K1[i][j] * trozoAEncriptar[j]; // Se acumula en suma
        }
        trozoEncriptado[i] = suma%26;
    }
}

void hillCypher(FILE *f_out) {
    multiplicar_matrices();
    for (int i=0; i<N; i++) {
        if (typeMarker[i] == 0) { // MAYUS
            fputc(trozoEncriptado[i]+65, f_out);
        } else if (typeMarker[i] == 1) { // minus
            fputc(trozoEncriptado[i]+97, f_out);
        } else if (typeMarker[i] == 2) { // EOF (not in the original message)
            // printf("EOF detectado\n");
        } else { // Invalid character (nothing to write on the result file)
            // Se supone que el fichero de entrada no va a contener carácteres que no sean letras. De encontrarlos, se ignoran.
        }
    }
}

int configureTypeMarker(int c, int i) {
    if(c>=65 && c<=90) { // MAYUS
        typeMarker[i] = 0;
        return c-65;
    } else if (c>=97 && c<=122) { // minus
        typeMarker[i] = 1;
        return c-97;
    } else if (c == -1) { // EOF
        typeMarker[i] = 2;
        return 0;
    } else { // other
        typeMarker[i] = 3;
        return -1;
    }
}

int main() {
    FILE *f_in;
    f_in = fopen(input_file, "r");
    if (f_in == NULL) {
        perror("Error al abrir el archivo de entrada");
        return 1;
    }
    
    FILE *f_out;
    f_out = fopen(output_file, "w");
    if (f_out == NULL) {
        perror("Error al abrir el archivo de salida");
        fclose(f_in);
        return 1;
    }
    
    int i = 0;
    int c;
    while ((c = fgetc(f_in)) != EOF) {  // Leer carácter a carácter hasta EOF
        // printf("c_leido: %i\n", c);
    
        // 1. Guardar en trozoAEncriptar hasta llenarlo (al final, rellenamos con 0).
        // 2. Usar multiplicar_matrices().
        // 3. Guardar resultado de multiplicar_matrices() en fichero.
        
        c = configureTypeMarker(c, i);
    
        if (typeMarker[i] != 2 && typeMarker[i] != 3) {
            trozoAEncriptar[i] = c;
            i++;
            if (i == N) { // trozoAEncriptar está lleno
                hillCypher(f_out);
                i = 0;
            }
        }
        
    }
    if (i != 0) {
        configureTypeMarker(-1, i);
        while (i < N) { // Padding de 0.
            trozoAEncriptar[i] = 0;
            i++;
        }
        hillCypher(f_out);
    }

    fclose(f_in);
    fclose(f_out);
    return 0;
}
