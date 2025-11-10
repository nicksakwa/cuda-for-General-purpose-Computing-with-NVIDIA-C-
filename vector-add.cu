#include <iostream>
#include <vector>
#include <numeric>
__global__ void vectorAdd(const int *A, const int *B, int *C, int N){
    int i= blockIdx.x * blockDim.x + threadIdx.x;
    if(i<N){
        c[i] = A[i] + B[i];
    }
}
int main(){
    const int N = 10;
    size_t size = N * sizeof(int);
    std::vector<int> h_A(N);
    std::vector<int> h_B(N);
    std::vector<int> h_C(N);

    std::iota(h_A.begin(), h_A.end(), 0);
    std::iota(h_B.begin(), h_B.end(), 10);

    int *d_A, *d_B, *d_C;
    cudaMalloc((void**)&d_A, size);
    cudaMalloc((void**)&d_B, size);
    cudaMalloc((void**)&d_C, size);

    cudaMemcpy(d_A, h_A.data(), size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B.data(), size, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int numBlocks = (N + threadsPerBlock - 1) / threadsPerBlock;

    vectorAdd<<<numBlocks, threadsPerBlock>>>(d_A, d_B, d_C, N);
    cudaDeviceSynchronize();
    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess){
        std::cerr << "CUDA Error: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

}