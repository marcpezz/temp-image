FROM quay.io/uninuvola/base:main

# DO NOT EDIT USER VALUE
USER root

## -- ADD YOUR CODE HERE !! -- ##

ENV PATH="/opt/conda/bin:${PATH}"
ENV JUPYTER_PATH="/usr/local/share/jupyter/kernels"


RUN apt update && \
    apt install -y gcc g++ 


RUN conda create -y -n test-rag python=3.12.9 && \
    /opt/conda/envs/test-rag/bin/pip install --no-cache-dir \
        ipykernel pandas numpy scikit-learn scipy seaborn matplotlib && \
    /opt/conda/envs/test-rag/bin/pip install --no-cache-dir \
        langchain-core langchain-text-splitters langchain-community langchain-chroma \
        chromadb pydantic-settings pypdf huggingface_hub && \
    CMAKE_ARGS="-DGGML_NATIVE=OFF -DGGML_AVX2=ON -DGGML_FMA=ON -DGGML_F16C=ON -DGGML_AVX512=OFF" \
    FORCE_CMAKE=1 \
    /opt/conda/envs/test-rag/bin/pip install --no-cache-dir --no-binary llama-cpp-python llama-cpp-python && \
    /opt/conda/envs/test-rag/bin/python -m ipykernel install --name test-rag --display-name test-rag
    
RUN echo "/opt/conda/bin/conda init > /dev/null " >> /etc/profile.d/conda.sh && \
    echo "exec /bin/bash" >> /etc/profile

## --------------------------- ##

# DO NOT EDIT USER VALUE
USER jovyan
