# the base miniconda3 image
FROM continuumio/miniconda3:latest

ENV DATA_DIR=/data
ENV CODE_DIR=/code
ENV APP_DIR=/ide-app

RUN mkdir -p "$APP_DIR"

WORKDIR "$APP_DIR"

RUN mkdir -p "$DATA_DIR"
RUN mkdir -p "$CODE_DIR"

# load in the environment.yml file - this file controls what Python packages we install
ADD environment.yml "$APP_DIR"

# install the Python packages we specified into the base environment
RUN conda install -n base -c conda-forge mamba -y && \
    mamba env update -n base -f environment.yml && \
    conda clean -afy

# download and install the latest code-server
RUN apt-get update && apt-get install -y curl && \
    curl -fsSL https://code-server.dev/install.sh | sh && \
    rm -rf /var/lib/apt/lists/*

COPY docker-entrypoint.sh /usr/local/bin/



VOLUME ["$(pwd)/data:$DATA_DIR", "$(pwd)/code:$CODE_DIR"]

ENTRYPOINT ["docker-entrypoint.sh"]