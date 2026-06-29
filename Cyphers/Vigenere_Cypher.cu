// Este código presenta una ligera diferencia con respecto al Vigènere Cypher clásico. En el Vigènere Cypher clásico, los carácteres 
// especiales (incluidos los espacios) son ignorados por completo y no se usa ninguna posición de las letras de la clave  para 
// encriptarlos.
// En esta versión, se ignoran a nivel de que no se modifican, pero sí afectan al idx de la clave cifradora (añade un desplazamiento 
// aunque no se haga).
// Si quisiéramos corregirlo (no ha resultado de interés para el estudio), podríamos añadir un const int global que aumente cada vez 
// que se ignora un carácter y restarlo al índice real justo antes de calcular el valor de la variable "pos". De este modo, ignoraríamos 
// por completo el carácter.

#include <stdio.h>
#include <cuda_runtime.h>

#define BUFFER_SIZE  4172256 // Tamaño del buffer para leer el archivo
#define MAX_KEY_LENGTH 16

// KEYS
const char K1[] = "code";
const int KL = strlen(K1); // 4

__constant__ char d_K1[MAX_KEY_LENGTH];

// Kernel de CUDA para cifrar en paralelo
__global__ void vigenereCypherKernel(char *data, int size, int keyLength) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx < size) {
    	int pos = idx%keyLength;
		int scaledKey;
		char keyChar = d_K1[pos];

		if(keyChar>=65 && keyChar<=90) {
			scaledKey = keyChar-65;
		} else if (keyChar>=97 && keyChar<=122) {
			scaledKey = keyChar-97;
		}
		
		char c = data[idx];
		// CODIFICACIÓN DEL CARÁCTER: (Sería c=c+K1[pos], pero se requiere ajuste de la tabla ASCII para poner las letras del 0 al 26, de allí el ajuste)
		if(c>=65 && c<=90) { // MAYUS
			c=c-65;
			data[idx] = ((c+scaledKey)%26)+65;
		} else if (c>=97 && c<=122){ // minus
			c=c-97;
			data[idx] = ((c+scaledKey)%26)+97;
		}
    }
}

void encryptFileGPU(FILE *f_in, FILE *f_out) {
    
    char buffer[BUFFER_SIZE];
    char *d_buffer;
    size_t bytesRead;
    
    cudaMemcpyToSymbol(d_K1, K1, KL, 0, cudaMemcpyHostToDevice);
    cudaMalloc((void **)&d_buffer, BUFFER_SIZE);
    
    while ((bytesRead = fread(buffer, 1, BUFFER_SIZE, f_in)) > 0) {
        cudaMemcpy(d_buffer, buffer, bytesRead, cudaMemcpyHostToDevice);
        
        int threadsPerBlock = 256;
        int blocksPerGrid = (bytesRead + threadsPerBlock - 1) / threadsPerBlock;

		// Llamada al método de GPU para realizar el proceso de encriptado
        vigenereCypherKernel<<<blocksPerGrid, threadsPerBlock>>>(d_buffer, bytesRead, KL);
        cudaDeviceSynchronize();
        cudaError_t err = cudaGetLastError();
		printf("Launch error: %s\n", cudaGetErrorString(err));
        
        cudaMemcpy(buffer, d_buffer, bytesRead, cudaMemcpyDeviceToHost);
        fwrite(buffer, 1, bytesRead, f_out);
    }
    
    cudaFree(d_buffer);
    
}

int main() {
	const char *input_file = "../../../carga0.txt";
	const char *output_file = "resultadoVC.txt";

	FILE *f_in = fopen(input_file, "r");
	if (f_in == NULL) {
		perror("Error al abrir el archivo de entrada");
		return;
	}

	FILE *f_out = fopen(output_file, "w");
	if (f_out == NULL) {
		perror("Error al abrir el archivo de salida");
		fclose(f_in);
		return;
	}
    
	encryptFileGPU(f_in, f_out);

	fclose(f_in);
    	fclose(f_out);
    	
	return 0;
}
