FROM quay.io/uninuvola/base:main

# DO NOT EDIT USER VALUE
USER root

## -- ADD YOUR CODE HERE !! -- ##

ENV PATH="/opt/conda/bin:${PATH}"
ENV JUPYTER_PATH="/usr/local/share/jupyter/kernels"


RUN apt update && \
    apt install -y gcc g++ 

RUN conda create -n test-rag python=3.12.9 && \
    conda init && \
    /opt/conda/bin/conda shell.bash activate  test-rag && \
    /opt/conda/envs/test-rag/bin/pip install ipykernel pandas numpy scikit-learn scipy seaborn matplotlib scikit-learn&& \
    /opt/conda/envs/test-rag/bin/pip install langchain-core langchain-text-splitters langchain-community langchain-chroma \
                                             chromadb pydantic-settings pypdf llama-cpp-python huggingface_hub && \
    /opt/conda/envs/test-rag/bin/python -m ipykernel install --name  test-rag --display-name test-rag && \
    /opt/conda/bin/conda shell.bash deactivate

RUN echo "/opt/conda/bin/conda init > /dev/null " >> /etc/profile.d/conda.sh && \
    echo "exec /bin/bash" >> /etc/profile

## --------------------------- ##

# DO NOT EDIT USER VALUE
USER jovyan
