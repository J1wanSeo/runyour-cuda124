# Runyour Cloud (SNU GPU First) template: official SSH image + CUDA 12.4 build toolchain.
FROM mondrianai/runyourai-ubuntu-22.04:v0.1-ssh
USER root
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends wget gnupg ca-certificates git build-essential \
      libgmp-dev libssl-dev libtommath-dev python3-pip zstd pkg-config \
 && wget -q https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/x86_64/cuda-keyring_1.1-1_all.deb \
 && dpkg -i cuda-keyring_1.1-1_all.deb && rm cuda-keyring_1.1-1_all.deb \
 && apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends \
      cuda-nvcc-12-4 cuda-cudart-dev-12-4 cuda-nvml-dev-12-4 cuda-cccl-12-4 cuda-profiler-api-12-4 \
      libnccl2 libnccl-dev \
 && python3 -m pip install -q --no-cache-dir "cmake>=3.28,<4" \
 && rm -rf /var/lib/apt/lists/*
# Containers ship only the versioned NVML driver library; provide the link CMake's find_library expects.
RUN ln -sf /usr/local/cuda-12.4/targets/x86_64-linux/lib/stubs/libnvidia-ml.so /usr/local/lib/libnvidia-ml.so && ldconfig
ENV PATH=/usr/local/cuda-12.4/bin:${PATH} \
    CUDA_HOME=/usr/local/cuda-12.4 \
    LD_LIBRARY_PATH=/usr/local/cuda-12.4/lib64
RUN nvcc --version && cmake --version
