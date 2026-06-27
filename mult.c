#include "func.h"

int main(int argc, char** argv)
{
    int tam;
    if (argc != 4)
    {
        printf("Entre: %s <matriz 1> <matriz 2> <Caso de teste desejado(1 - 6)>\n",argv[0]);
        exit(1);
    }
    int opt;
    opt = atoi(argv[3]);
    double inicio, fim;
    if (opt == 1)
    {
        double **A, **B, **C;
        inicio = omp_get_wtime();
        A = le_matriz(argv,1,&tam);
        B = le_matriz(argv,2,&tam);
        // puts("A");
        // imprime_matriz(A,tam);
        // puts("B");
        // imprime_matriz(B,tam);

        // puts("C - v1");
        C = v1(A,B,tam);
        // imprime_matriz(C,tam);
        
        fim = omp_get_wtime();
        free(A);
        free(B);
        escreve_arquivo_matriz("Resultado",tam,C);
        free(C);
    }
    else
    {
        double *A2, *B2, *C2;
        A2 = le_vetor(argv,1,&tam);
        B2 = le_vetor(argv,2,&tam);
        inicio = omp_get_wtime();

        transpor(B2,tam);
        C2 = v6(A2,B2,tam,16);
        // imprime_vetor(C2,tam);
        // puts("C - v6");
        // imprime_vetor(C2,tam);
        
        fim = omp_get_wtime();
        free(A2);
        free(B2);
        escreve_arquivo_vect("Resultado",tam,C2);
        free(C2);
    }
    // imprime_matriz(C,tam);
    printf("%lf",fim - inicio);
    return 0;
}