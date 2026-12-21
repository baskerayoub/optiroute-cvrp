FROM rocker/shiny:latest

WORKDIR /app

RUN apt-get update && apt-get install -y python3 python3-venv python3-pip && rm -rf /var/lib/apt/lists/*

COPY . .

RUN python3 -m venv .venv && .venv/bin/pip install -r requirements.txt && Rscript install_packages.R

EXPOSE 10000

CMD ["Rscript", "-e", "shiny::runApp('app.R', host='0.0.0.0', port=10000, launch.browser=FALSE)"]
