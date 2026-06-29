#include <stdio.h>
#include <time.h>
#include <cuda_runtime.h>

#define CESAR_ADD 1
#define BUFFER_SIZE 4172256  // Tamaño del buffer para leer el archivo

unsigned int numIter = 1;

// Kernel de CUDA para cifrar en paralelo
__global__ void cesarCypherKernel(char *data, int size) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    char c;
    if (idx < size) {
    	if (CESAR_ADD != 0) {
    		c = data[idx];
		    if (c == 90) {
		      c = 64+CESAR_ADD;
		    } else if (c == 122) {
		      c = 96+CESAR_ADD;
		    } else if((c>=65 && c<90) || (c>=97 && c<122)) { // Sólo codificamos letras en inglés
		        c = c + CESAR_ADD;
		    }
    	}
        
    }
}

void encryptFileGPU(FILE *f_in, FILE *f_out) {
    
    char buffer[BUFFER_SIZE];
    char *d_buffer;
    size_t bytesRead;
    
    cudaMalloc((void **)&d_buffer, BUFFER_SIZE);
    
    while ((bytesRead = fread(buffer, 1, BUFFER_SIZE, f_in)) > 0) {
        cudaMemcpy(d_buffer, buffer, bytesRead, cudaMemcpyHostToDevice);
        
        int threadsPerBlock = 256;
        int blocksPerGrid = (bytesRead + threadsPerBlock - 1) / threadsPerBlock;
    	
        // Llamada al método de GPU para realizar el proceso de encriptado
		cesarCypherKernel<<<blocksPerGrid, threadsPerBlock>>>(d_buffer, bytesRead);
        
        cudaDeviceSynchronize();
        
        cudaMemcpy(buffer, d_buffer, bytesRead, cudaMemcpyDeviceToHost);
        fwrite(buffer, 1, bytesRead, f_out);
    }
    
    cudaFree(d_buffer);
    
}

int main() {
	const char *input_file = "../../../carga0.txt";
	const char *output_file = "resultadoCC.txt";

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
    
    CESAR_ADD = CESAR_ADD % 26; // Cualquier número CESAR_ADD mayor que el tamaño del alfabeto no es más que empezar de nuevo la rueda
	encryptFileGPU(f_in, f_out);

	fclose(f_in);
    fclose(f_out);
    
	return 0;
}
