FROM rocker/shiny-verse:latest

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUTF8=1 \
    RETICULATE_PYTHON=/opt/optiroute/.venv/bin/python \
    PORT=3838

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv python3-pip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/optiroute
COPY . .

RUN python3 -m venv .venv \
    && .venv/bin/python -m pip install --no-cache-dir --upgrade pip \
    && .venv/bin/python -m pip install --no-cache-dir -r requirements.txt \
    && Rscript install_packages.R

EXPOSE 3838

CMD ["sh", "-c", "Rscript -e \"shiny::runApp('app.R', host='0.0.0.0', port=as.integer(Sys.getenv('PORT', '3838')), launch.browser=FALSE)\""]
