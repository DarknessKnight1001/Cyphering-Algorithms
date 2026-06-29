// Este código presenta una ligera diferencia con respecto al Vigènere Cypher clásico. En el Vigènere Cypher clásico, los carácteres 
// especiales (incluidos los espacios) son ignorados por completo y no se usa ninguna posición de las letras de la clave  para 
// encriptarlos.
// En esta versión, se ignoran a nivel de que no se modifican, pero sí afectan al idx de la clave cifradora (añade un desplazamiento 
// aunque no se haga).
// Si quisiéramos corregirlo (no ha resultado de interés para el estudio), podríamos añadir un const int global que aumente cada vez 
// que se ignora un carácter y restarlo al índice real justo antes de calcular el valor de la variable "pos". De este modo, ignoraríamos 
// por completo el carácter.

#include <stdio.h>
#include <string.h>

// KEYS:
const char K1[] = "code";
const int keyLength = strlen(K1);

const char input_file[] = "../../../carga3.txt";
const char output_file[] = "resultado0.txt";



char vigenereCypher(int c, int i) {
    int pos = i%keyLength;
    int scaledKey;
    
    if(K1[pos]>=65 && K1[pos]<=90) {
        scaledKey = K1[pos]-65;
    } else if (K1[pos]>=97 && K1[pos]<=122) {
        scaledKey = K1[pos]-97;
    }
    
    // CODIFICACIÓN DEL CARÁCTER: (Sería c=c+K1[pos], pero se requiere ajuste de la tabla ASCII para poner las letras del 0 al 26, de allí el ajuste)
    if(c>=65 && c<=90) { // MAYUS
        c=c-65;
        c = ((c+scaledKey)%26)+65;
    } else if (c>=97 && c<=122){ // minus
        c=c-97;
        c = ((c+scaledKey)%26)+97;
    }
    
    
    return c;
}

int main() {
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
    int i = 0;
    while ((c = fgetc(f_in)) != EOF) {  // Leer carácter a carácter hasta EOF
        fputc(vigenereCypher(c, i), f_out);
        i++;
    }

    fclose(f_in);
    fclose(f_out);
    
    return 0;
}
