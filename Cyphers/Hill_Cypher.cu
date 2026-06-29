#include <stdio.h>
#include <cuda_runtime.h>

#define BUFFER_SIZE 4172256  // Tamaño del buffer para leer el archivo
#define N 3		            // Tamaño del lado de la matriz

int configureTypeMarker(int c, int i);
// KEYS:
const int K1[N*N] = {  // Matriz clave INVERTIBLE 3x3 con valores iniciales
         11, 0, 3,
         9, 22, 0,
         6, 6, 11
    };

const char caracterRelleno = 0x00; // Zero Padding

const char input_file[] = "../../../carga0.txt";
const char output_file[] = "resultadoHC.txt";

// Kernel para multiplicar la matriz de texto por la clave
__global__ void hillCypherEncrypt(char *d_text, int *d_key, char *d_result, size_t bytesRead) {
    // Índice real de en qué posición del buffer de salida le corresponde escribir a este hilo
	int idx = threadIdx.x + (blockIdx.x * blockDim.x);
	bool dataLeft = false;
	int amountSubs;
	
	if (d_text[idx] == EOF) { // Ha llegado a EOF
		d_text[idx] = caracterRelleno;
	}
	
	// Comprobamos que quedan datos. Si no quedan (todo ceros), no hay que seguir encriptando
	for (int i = 0; i<N; i++) {
		if (d_text[idx+i] != caracterRelleno) {
			dataLeft = true;
			break;
		}
	}
	
	// Comprobamos qué tipo de letra es (mayúscula o minúscula)
	if(d_text[idx]>=65 && d_text[idx]<=90) { // MAYUS
        amountSubs = 65;
    } else if (d_text[idx]>=97 && d_text[idx]<=122) { // minus
        amountSubs = 97;
    }
    
    // Multiplicamos por la K1 para encriptar
    if (idx < bytesRead && dataLeft) {
        int sum = 0;
        d_text[idx] = d_text[idx] - amountSubs;
    	int idxMult = idx - threadIdx.x; // Índice en el que se basará el proceso de multiplicación
    	
    	for (int j = 0; j < N; j++) {
			sum += d_text[idxMult + j] * d_key[N*threadIdx.x + j];  // Multiplicación fila por columna
		}
		
	    d_result[idx] = sum % 26 + amountSubs;  // Mod 26 + 65 para que quede en rango A-Z
    }
}

void encryptFileGPU(FILE *f_in, FILE *f_out) {
    size_t bytesRead;
    
    char buffer[BUFFER_SIZE];
    char resultBuffer[BUFFER_SIZE];
    char *d_text, *d_result;
    int *d_key;
    
    cudaMalloc((void**)&d_text, BUFFER_SIZE);
    cudaMalloc((void**)&d_key, N * N * sizeof(int));
    cudaMalloc((void**)&d_result, BUFFER_SIZE);
    
    cudaMemcpy(d_key, K1, N * N * sizeof(int), cudaMemcpyHostToDevice);
    
    while ((bytesRead = fread(buffer, sizeof(char), BUFFER_SIZE, f_in)) > 1) {
    	if(bytesRead != BUFFER_SIZE) {
    		// Rellena buffer con caracterRelleno antes de fread
    		memset(buffer + bytesRead-1, caracterRelleno, BUFFER_SIZE - bytesRead+1);
    	}
    	// Copiamos el contenido del buffer en la entrada de la GPU
        cudaMemcpy(d_text, buffer, bytesRead, cudaMemcpyHostToDevice);
        
        // Llamada al método de GPU para realizar el proceso de encriptado
        hillCypherEncrypt<<<bytesRead/N, N>>>(d_text, d_key, d_result, bytesRead);

		// Escribe el resultado en el resultBuffer
        cudaMemcpy(resultBuffer, d_result, bytesRead, cudaMemcpyDeviceToHost);
        fwrite(resultBuffer, 1, bytesRead, f_out);
    }
    printf("\n");

    cudaFree(d_text);
    cudaFree(d_key);
    cudaFree(d_result);
}

int main() {
	FILE *f_in = fopen(input_file, "r");
	if (f_in == NULL) {
		perror("Error al abrir el archivo de entrada");
		return 1;
	}

	FILE *f_out = fopen(output_file, "w");
	if (f_out == NULL) {
		perror("Error al abrir el archivo de salida");
		fclose(f_in);
		return 1;
	}
	encryptFileGPU(f_in, f_out);

	fclose(f_in);
    fclose(f_out);
    	
	return 0;
}
