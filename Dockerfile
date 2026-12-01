FROM quay.io/uninuvola/base:main

# DO NOT EDIT USER VALUE
USER root

## -- ADD YOUR CODE HERE !! -- ##

ENV PATH="/opt/conda/bin:${PATH}"
ENV JUPYTER_PATH="/usr/local/share/jupyter/kernels"

# System packages needed to build llama-cpp-python and to run its OpenMP runtime.
RUN apt-get update && \
    apt-get install -y --no-install-recommends gcc g++ libgomp1 && \
    rm -rf /var/lib/apt/lists/*

# Dedicated conda environment for the project, including data-science libraries
# used in the notebooks and the RAG/LLM stack. HOME=/tmp keeps conda and
# ipykernel from writing their caches/config into the user's home directory.
RUN export HOME=/tmp && \
    conda create -y -n test-rag python=3.12.9 && \
    /opt/conda/envs/test-rag/bin/pip install --no-cache-dir \
        ipykernel pandas numpy scikit-learn scipy seaborn matplotlib && \
    /opt/conda/envs/test-rag/bin/pip install --no-cache-dir \
        langchain langchain-core langchain-text-splitters langchain-community \
        langchain-ollama langchain-chroma chromadb \
        fastapi "uvicorn[standard]" pydantic-settings pypdf huggingface_hub && \
    CMAKE_ARGS="-DGGML_NATIVE=OFF -DGGML_AVX2=ON -DGGML_FMA=ON -DGGML_F16C=ON -DGGML_AVX512=OFF" \
    FORCE_CMAKE=1 \
    /opt/conda/envs/test-rag/bin/pip install --no-cache-dir --no-binary llama-cpp-python llama-cpp-python && \
    /opt/conda/envs/test-rag/bin/python -m ipykernel install --prefix /usr/local --name test-rag --display-name test-rag && \
    conda clean -afy && \
    chown -R 1000:100 /opt/conda/envs && \
    rm -rf /tmp/.conda /tmp/.cache /tmp/.ipython

# The repository is not copied into the image; it is expected to be mounted or
# cloned in the user's home directory at runtime. Add its src/ layout to the
# Python path so `import copilot` works in the test-rag environment.
ENV PYTHONPATH="/home/jovyan/agentic-rag-copilot/src"

RUN echo "/opt/conda/bin/conda init > /dev/null " >> /etc/profile.d/conda.sh && \
    echo "exec /bin/bash" >> /etc/profile

## --------------------------- ##

# DO NOT EDIT USER VALUE
USER jovyan
