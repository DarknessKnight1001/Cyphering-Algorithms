#include <stdio.h>
#include <stdlib.h>
#include <math.h>

// CONFIGURATIONS
double Z = 1.65;

// FILES
const char input_file[] = "stats_in.txt";

int countLines(FILE *f_in) {
    int n = 0;
    char c;
    while((c = fgetc(f_in)) != EOF){
        if( c == '\n') {
            n++; 
        }
    }
    rewind(f_in);
    return n;
}

int main() {
    FILE *f_in;
    f_in = fopen(input_file, "r");
    if (f_in == NULL) {
        perror("Error al abrir el archivo de entrada\n");
        return 1;
    }
    
    const int TOTAL_LINES = countLines(f_in)+1;
    const int MAX_DIGITS = 6;
    
    char c;
    int pos_dig = 0;
    int pos_num = 0;
    char num_str[MAX_DIGITS];
    double num[TOTAL_LINES];
    double mean = 0;
    double std_desv = 0;
    printf("num filas: %i\n", TOTAL_LINES); 
    while ((c = fgetc(f_in)) != EOF) {  // Leer carácter a carácter hasta EOF
        if (c == ',') {
            num[pos_num] = atof(num_str);
            mean += num[pos_num];
            // Vaciar (llenar de ceros) num_str
            printf("num: %lf, mean: %lf\n", num[pos_num], mean);
            for (int i = 0; i<MAX_DIGITS; i++) {
                num_str[i] = '0';
            }
            pos_dig = 0;
            pos_num++;
        } else {
            num_str[pos_dig] = c;
            pos_dig++;
        }
    }
    
    // Cálculos
    mean  = mean/(double)TOTAL_LINES;
    for (int i=0; i<pos_num; i++) {
        std_desv += pow(num[i]-mean, 2);
    }
    
    std_desv = sqrt(std_desv/TOTAL_LINES);
    
    double E = (Z*std_desv)/sqrt((double)TOTAL_LINES);
    
    printf("mean: %lf\n", mean);
    printf("std_desv: %lf\n", std_desv);
    
    printf("E=(Z*σ)/√n | E = (%lf*%lf)/√%i = %lf\n", Z, std_desv, TOTAL_LINES, E);
    
    
    fclose(f_in);
    return 0;
}
