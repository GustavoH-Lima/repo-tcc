#include "func.h"
double** aloca_matriz(int tam)
{
    double **M;
    int i;
    M = (double**) calloc(tam,sizeof(double*));
    if(!M)
    {
        printf("Não foi possível alocar a matriz\n");
        exit(1);
    }
    for(i=0;i<tam;i++)
    {
        M[i] = (double*)calloc(tam,sizeof(double));
        if(!M[i])
        {
            printf("Não foi possível alocar a matriz\n");
            exit(1); 
        }
    }
    return M;
}

double* aloca_vetor(int tam)
{
    double *M;
    M = (double *) calloc(tam,sizeof(double));
    if(!M)
    {
        printf("Não foi possível alocar a matriz\n");
        exit(1);
    }
    return M;
}

double** le_matriz(char **argv,int i, int *tam)
{
    FILE *fp;
    double ** M;
    fp = fopen(argv[i],"rb");
    if(!fp)
    {
        printf("Não foi possível ler a matriz %s\n",argv[i]);
        exit(1);
    }
    fread(tam,sizeof(int),1,fp);
    M = aloca_matriz(*tam);
    for(int j=0;j<*tam;j++)
    {
        fread(M[j],sizeof(double),*tam,fp);
    }
    fclose(fp);
    return M;
}

double* le_vetor(char **argv,int i,int *tam)
{
    FILE *fp;
    double *M;
    fp = fopen(argv[i],"rb");
    if(!fp)
    {
        printf("Não foi possível ler do arquivo\n");
        exit(1);
    }
    fread(tam,sizeof(int),1,fp);
    M = aloca_vetor((*tam)*(*tam));
    fread(M,sizeof(double),(*tam)*(*tam),fp);
    fclose(fp);
    return M;
}

void imprime_matriz(double **m,int tam)
{
    for(int i=0;i<tam;i++)
    {
        for(int j=0;j<tam;j++)
        {
            printf("%f ",m[i][j]);
        }
        printf("\n");
    }
}
void imprime_vetor(double *m, int tam)
{
    for(int i=0;i<tam;i++)
    {
        for(int j=0;j<tam;j++)
        {
            printf("%f ",m[i * tam + j]);
        }
        printf("\n");
    }
}

void escreve_arquivo_vect(char *nome,int tam,double*V)
{
    FILE *fp;
    fp = fopen(nome,"wb");
    int novo_tam = tam*tam;
    fwrite(V,sizeof(double),novo_tam,fp);
    fclose(fp);
}

void escreve_arquivo_matriz(char *nome,int tam,double **V)
{
    FILE *fp;
    fp = fopen(nome,"wb");
    for(int i = 0; i<tam;i++)
    {
        fwrite(V[i],sizeof(double),tam,fp);
    }
    fclose(fp);
}
void transpor(double* M,int tam)
{
    double temp;
    for(int i = 0;i<tam;i++)
    {
        for(int j=i;j<tam;j++)
        {
            temp = M[i * tam + j];
            M[i * tam + j] = M[j* tam + i];
            M[j*tam + i] = temp;
        }
    }
}

double** v1(double**A,double**B,int tam) /*Algoritmo ingênuo de Multiplicação de Matrizes, 3 laços aninhados e salvando direto na memória*/
{
    double **C;
    C = aloca_matriz(tam);
    int i,j,k;
    for(i = 0;i<tam;i++)
    {
        for(j=0;j<tam;j++)
        {
            C[i][j] = 0;
            for (k=0;k<tam;k++)
            {
                C[i][j] += A[i][k] * B[k][j];
            }
        }
    }
    return C;
}

double* v6(double* A, double* B, int tam, int blockSize)
{
    double *C;
    double *pa, *pb, *pc;
    C = aloca_vetor(tam*tam);
    for (int ii = 0; ii < tam; ii += blockSize) {
        for (int jj = 0; jj < tam; jj += blockSize) {
            for (int kk = 0; kk < tam; kk += blockSize) {
                for (int i = ii; i < ii + blockSize && i < tam; i++) {
                    pa = A + i * tam;
                    pc = C + i * tam;

                    for (int j = jj; j < jj + blockSize && j < tam; j++) {
                        pb = B + j * tam;

                        register double sum = *(pc + j);

                        for (int k = kk; k < kk + blockSize && k < tam; k++) {
                            sum += pa[k] * pb[k];
                        }

                        *(pc + j) = sum;
                    }
                }
            }
        }
    }
    return C;
}