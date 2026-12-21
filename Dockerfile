FROM python:3.14-slim AS python

FROM rocker/shiny-verse:latest

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUTF8=1 \
    RETICULATE_PYTHON=/opt/optiroute/.venv/bin/python \
    PORT=3838

COPY --from=python /usr/local /usr/local

WORKDIR /opt/optiroute
COPY requirements.txt install_packages.R ./

RUN python3 -m venv .venv \
    && .venv/bin/python -m pip install --no-cache-dir --upgrade pip \
    && .venv/bin/python -m pip install --no-cache-dir -r requirements.txt \
    && Rscript install_packages.R

COPY . .

EXPOSE 3838

CMD ["sh", "-c", "Rscript -e \"shiny::runApp('app.R', host='0.0.0.0', port=as.integer(Sys.getenv('PORT', '3838')), launch.browser=FALSE)\""]
