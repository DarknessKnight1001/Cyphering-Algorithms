#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <time.h>

#define keySize 16
#define BUFFER_SIZE 4172256 // Tamaño del buffer para leer el archivo

// ***************************CPU***************************
void initParams();

void generateExpandedKey();
void generateRoundKey(int iter);
void developRcon(int iter, int *rcon);
void getT(int col, int *t);
void setRoundKeyCol(int col, int *t_res);
void rotate(int *t);

void subBytesT(int *t);

void initGaloisTables();

// aux
void printArray(char *fragmText, unsigned char *buffer, size_t bytesRead);
// *********************************************************

// ***************************GPU***************************
__global__ void aesCypher(unsigned char *d_text, unsigned char *d_result, int d_nbrRounds, size_t bytesRead, int padding_number);

__device__ void addRoundKey(unsigned char *trozoAEncriptar, int round);

__device__ void subBytes(unsigned char *trozoAEncriptar);
__device__ unsigned char getSBoxValue(unsigned char num);

__device__ void shiftRows(unsigned char *trozoAEncriptar);
__device__ void shiftRow(unsigned char *trozoAEncriptar, int nbr_despl);

__device__ void mixColumns(unsigned char *trozoAEncriptar);
__device__ void mixColumn(unsigned char *c);


// aux
__device__ void printTrozoAEncriptar(char *fragmText, unsigned char *trozoAEncriptar);
__device__ void printRoundKey(char *fragmText, unsigned char *roundKey);
// *********************************************************

// KEYS:
unsigned char sbox[256] = {
    // 0     1    2      3     4    5     6     7      8    9     A      B    C     D     E     F
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,  // 0
    0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,  // 1
    0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,  // 2
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,  // 3
    0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,  // 4
    0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,  // 5
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,  // 6
    0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,  // 7
    0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,  // 8
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,  // 9
    0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,  // A
    0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,  // B
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,  // C
    0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,  // D
    0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,  // E
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16}; // F
    
unsigned char Rcon[10] = {0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36};

unsigned char key[keySize] = {0x2b, 0x28, 0xab, 0x09,
                              0x7e, 0xae, 0xf7, 0xcf,
                              0x15, 0xd2, 0x15, 0x4f,
                              0x16, 0xa6, 0x88, 0x3c};

unsigned char roundKey[keySize];
unsigned char *expandedKey;

// Vars
int typeMarker[16];
int nbrRounds;

unsigned char mul2[256];
unsigned char mul3[256];

__constant__ unsigned char d_key[keySize];
__constant__ unsigned char d_roundKey[keySize];
__constant__ unsigned char d_expandedKey[256]; // Tamaño max
__constant__  unsigned char d_sbox[256];
__constant__ unsigned char d_mul2[256];
__constant__ unsigned char d_mul3[256];

// FILES
const char input_file[] = "../../../carga0.txt";
const char output_file[] = "resultadoAES.txt";
int type_marker;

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
    
    initParams();
    size_t bytesRead;
    int padding_number;
    int numBlocks;
    
    unsigned char buffer[BUFFER_SIZE];
    unsigned char resultBuffer[BUFFER_SIZE];
    unsigned char *d_text, *d_result;
    
    cudaMalloc((void**)&d_text, BUFFER_SIZE * sizeof(unsigned char));
    cudaMalloc((void**)&d_result, BUFFER_SIZE * sizeof(unsigned char));
    
    while ((bytesRead = fread(buffer, sizeof(unsigned char), BUFFER_SIZE, f_in)) >= 1) {
    
    	if (bytesRead % keySize != 0) {
    		// Rellena buffer con padding_number, que es el número de carácteres que faltan para rellenar el último trozoAEncriptar
    		padding_number = (BUFFER_SIZE - bytesRead) % keySize;
    		memset(buffer + bytesRead, padding_number, BUFFER_SIZE - bytesRead);
        }
        
    	// Copiamos el contenido del buffer en la entrada de la GPU
        cudaMemcpy(d_text, buffer, bytesRead+padding_number, cudaMemcpyHostToDevice);
        
        // Llamamos a la GPU para realizar el proceso de encriptado
        numBlocks = (bytesRead+15)/keySize;

        // Llamada al método de GPU para realizar el proceso de encriptado
        aesCypher<<<numBlocks, 1>>>(d_text, d_result, nbrRounds, bytesRead, padding_number);
        
		cudaError_t err = cudaGetLastError();
		cudaDeviceSynchronize();

		// Escribe el resultado en el resultBuffer
        cudaMemcpy(resultBuffer, d_result, bytesRead+padding_number, cudaMemcpyDeviceToHost);

        // printArray("\nfinal: ", resultBuffer, bytesRead+padding_number); // Descomentar para debugging
        fwrite(resultBuffer, 1, bytesRead+padding_number, f_out);
    }

    cudaFree(d_text);
    cudaFree(d_result);
    
    free(expandedKey);
    fclose(f_in);
    fclose(f_out);
    return 0;
}

__global__ void aesCypher(unsigned char *d_text, unsigned char *d_result, int d_nbrRounds, size_t bytesRead, int padding_number) {
    // Índice real de en qué posición del buffer de salida le corresponde escribir a este hilo
	int idx = threadIdx.x + (blockIdx.x * blockDim.x);
	
	int offset = idx * 16;
	unsigned char trozoAEncriptar[keySize];
	for (int i = 0; i < 16; i++) {
    	trozoAEncriptar[i] = d_text[offset + i];
	}
	
    addRoundKey(trozoAEncriptar, -1);

    // Descomentar los comentarios intermedios para debugging. WARNING!!! Los hilos pueden hacer aparecer impresiones repetidas

    // printRoundKey("INITIAL KEY: ");
    // printTrozoAEncriptar("Tras addRoundKey: ", trozoAEncriptar);
    for (int i=0; i<d_nbrRounds-1; i++) {
        
        subBytes(trozoAEncriptar);
        // printTrozoAEncriptar("Tras subBytes: ", trozoAEncriptar);
        
        shiftRows(trozoAEncriptar);
        // printTrozoAEncriptar("Tras shiftRows: ", trozoAEncriptar);
        
        mixColumns(trozoAEncriptar);
        // printTrozoAEncriptar("Tras mixColumns: ", trozoAEncriptar);
		
        addRoundKey(trozoAEncriptar, i);
        // printRoundKey("ROUNDKEY: ");
        // printf("\n*****************************************%i*****************************************\n", i+2);
        // printTrozoAEncriptar("Tras addRoundKey: ", trozoAEncriptar);
    }
    
    // ROUND 10
    subBytes(trozoAEncriptar);
    shiftRows(trozoAEncriptar);
    addRoundKey(trozoAEncriptar, d_nbrRounds-1);
    
    for (int i=0; i<keySize; i++) {
    	if (offset+i < bytesRead+padding_number) {
    		d_result[offset+i] = trozoAEncriptar[i];
    	} else {
    		return;
    	}

    }

}

//_____________________________________________________________***************************_____________________________________________________________
//_____________________________________________________________Auxiliar encryption methods_____________________________________________________________
//_____________________________________________________________***************************_____________________________________________________________

void initParams() {
    switch (keySize) {
      case 16:
          nbrRounds = 10;
          break;
      case 24:
          nbrRounds = 12;
          break;
      case 32:
          nbrRounds = 14;
          break;
      default:
          nbrRounds = 0;
          printf("ERROR: Tamaño de clave desconocido para AES. No se acepta una clave de tamaño %i. Tamaños posibles: 16, 24, 32.", keySize);
          break;
    }
    for (int i = 0; i < keySize; i++) {
      roundKey[i] = key[i];
    }

    generateExpandedKey();
    initGaloisTables();
    
    cudaMemcpyToSymbol(d_key, key, keySize*sizeof(unsigned char));
    cudaMemcpyToSymbol(d_roundKey, roundKey, keySize*sizeof(unsigned char));
    cudaMemcpyToSymbol(d_expandedKey, expandedKey, nbrRounds * 16 * sizeof(unsigned char));
    
    cudaMemcpyToSymbol(d_sbox, sbox, 256*sizeof(unsigned char));
    cudaMemcpyToSymbol(d_mul2, mul2, 256*sizeof(unsigned char));
    cudaMemcpyToSymbol(d_mul3, mul3, 256*sizeof(unsigned char));
}

//__________________________________________________________________________________________________________________________ addRoundKey
__device__ void addRoundKey(unsigned char *trozoAEncriptar, int round) {
    if (round > -1) {
        for (int i = 0; i < 16; i++) {
            trozoAEncriptar[i] = trozoAEncriptar[i] ^ d_expandedKey[16*round+i]; // XOR
        }
    } else {
        for (int i = 0; i < 16; i++) {
            trozoAEncriptar[i] = trozoAEncriptar[i] ^ d_key[i]; // XOR
        }
    }
}

void generateExpandedKey() {

    // Reservar espacio para 16 enteros por ronda
    expandedKey = (unsigned char*) malloc(nbrRounds * 16 * sizeof(unsigned char));

    // Verificar si malloc falló (devuelve NULL)
    if (expandedKey == NULL) {
        printf("Error: No se pudo reservar memoria.\n");
        exit(1); 
    }
    for (int i=0; i<nbrRounds; i++) {
        generateRoundKey(i);
        for (int j=0; j<16; j++) {
            expandedKey[16*i+j] = roundKey[j];
        }
    }
}

void generateRoundKey(int iter) {
    int t[4]; // ej. t Rcon --> {0x9, 0xcf, 0x4f, 0x3c};
    int t_aux[4];
    int t_res[4];

    int rcon[4];

    getT(3, t);

    rotate(t);
    subBytesT(t);

    getT(0, t_aux);
    developRcon(iter, rcon);
    for (int i=0; i<4; i++) {
    t_res[i] = t_aux[i] ^ t[i] ^ rcon[i];
    }
    setRoundKeyCol(0, t_res);

    for (size_t i = 1; i < 4; i++) { // Empezamos con el 1, el 0 ya la pusimos con el triple XOR
        getT(i-1, t);
        getT(i, t_aux);
        for (int j=0; j<4; j++) {
            t_res[j] = t_aux[j] ^ t[j];
        }
        setRoundKeyCol(i, t_res);
    }
  
}

void developRcon(int iter, int *rcon) {
  rcon[0] = Rcon[iter];
  for (int i=1; i<4; i++) {
    rcon[i] = 0;
  }
}

void getT(int col, int *t) {
    t[0] = roundKey[col];
    t[1] = roundKey[col+4];
    t[2] = roundKey[col+8];
    t[3] = roundKey[col+12];
}

void setRoundKeyCol(int col, int *t_res) {
    roundKey[col] = t_res[0];
    roundKey[col+4] = t_res[1];
    roundKey[col+8] = t_res[2];
    roundKey[col+12] = t_res[3];
}

void rotate(int *t) {
    int aux = t[0];
    for (size_t i = 0; i < 3; i++) {
        t[i] = t[i+1];
    }
    t[3] = aux;
    
}

//__________________________________________________________________________________________________________________________ subBytes

__device__ void subBytes(unsigned char *trozoAEncriptar) {
    for (int i = 0; i < 16; i++) {
        trozoAEncriptar[i] = getSBoxValue(trozoAEncriptar[i]);
    }
}

void subBytesT(int *t) {
    for (int i = 0; i < 4; i++) {
        t[i] = sbox[t[i]];
    }
}

__device__ unsigned char getSBoxValue(unsigned char num) {
    return d_sbox[num];
}


//__________________________________________________________________________________________________________________________ shiftRows

__device__ void shiftRows(unsigned char *trozoAEncriptar) {
    for (int i = 0; i < 4; i++) { // 4 = num filas
        shiftRow(trozoAEncriptar, i);
    }
}

__device__ void shiftRow(unsigned char *trozoAEncriptar, int nbr_despl) {
    // fila = nbr_despl (0, 1, 2, 3)
    if (nbr_despl != 0) {
        int tmp;
        int min = nbr_despl*4;
        int max = (nbr_despl+1)*4-1;
    
        for (unsigned int i = 0; i < nbr_despl; i++) {
            tmp = trozoAEncriptar[min];
            for (int j = min; j < max; j++) {
                trozoAEncriptar[j] = trozoAEncriptar[j + 1];
            }
            trozoAEncriptar[max] = tmp;
        }
    }   
}


//__________________________________________________________________________________________________________________________ mixColumns

__device__ void mixColumns(unsigned char *trozoAEncriptar) {
    unsigned char column[4];
    // Iteramos sobre las 4 columnas
    for (int i = 0; i < 4; i++) {
        // Se construye una columna iterando sobre 4 filas
        for (int j = 0; j < 4; j++) {
            column[j] = trozoAEncriptar[(j * 4) + i];
        }
        // Aplicamos mixColumn en una columna
        mixColumn(column);
        // Ponemos los valores de vuelta en trozoAEncriptar
        for (int j = 0; j < 4; j++) {
            trozoAEncriptar[(j * 4) + i] = column[j];
        }
    }
}

// DECLARADOS ARRIBA, USADOS AQUÍ
// unsigned char mul2[256];
// unsigned char mul3[256];

__device__ void mixColumn(unsigned char *c) {
    unsigned char a0 = c[0];
    unsigned char a1 = c[1];
    unsigned char a2 = c[2];
    unsigned char a3 = c[3];

    c[0] = d_mul2[a0] ^ a3 ^ a2 ^ d_mul3[a1];
    c[1] = d_mul2[a1] ^ a0 ^ a3 ^ d_mul3[a2];
    c[2] = d_mul2[a2] ^ a1 ^ a0 ^ d_mul3[a3];
    c[3] = d_mul2[a3] ^ a2 ^ a1 ^ d_mul3[a0];
}

void initGaloisTables() {
    for (int i = 0; i < 256; i++) {
        mul2[i] = (i << 1) ^ ((i & 0x80) ? 0x1b : 0x00);
        mul3[i] = mul2[i] ^ i;
    }
}


//_____________________________________________________________*********************************_____________________________________________________________
//_____________________________________________________________Auxiliar possible-reading methods_____________________________________________________________
//_____________________________________________________________*********************************_____________________________________________________________

__device__ void printTrozoAEncriptar(char *fragmText, unsigned char *trozoAEncriptar) {
  printf("%s", fragmText);
  printf("%x", (int)trozoAEncriptar[0]);
  for (int i = 1; i<keySize; i++) {
    printf(", %x", (int)trozoAEncriptar[i]);
  }
  printf("\n");
}

__device__ void printRoundKey(char *fragmText, unsigned char *roundKey) {
  printf("%s", fragmText);
  printf("%x", (int)roundKey[0]);
  for (int i = 1; i<keySize; i++) {
    printf(", %x", (int)roundKey[i]);
  }
  printf("\n");
}

void printArray(char *fragmText, unsigned char *buffer, size_t bytesRead) {
	  printf("%s", fragmText);
	  printf("%x", (int)buffer[0]);
	  for (int i = 1; i<bytesRead; i++) {
		printf(", %x", (int)buffer[i]);
	  }
	  printf("\n");
}
