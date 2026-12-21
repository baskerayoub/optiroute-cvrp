# OptiRoute | Lancer avec Run App depuis le dossier CVRP_Project.
# Sous Windows, conserver les accents et les chemins en arabe.
racine_initiale <- getwd()
python_initial <- if (.Platform$OS.type == "windows") ".venv/Scripts/python.exe" else ".venv/bin/python"
python_initial <- file.path(racine_initiale, python_initial)
if (file.exists(python_initial)) {
  Sys.setenv(RETICULATE_PYTHON = gsub("\\\\", "/", path.expand(python_initial)), PYTHONUTF8 = "1")
  reticulate::py_config()
}
if (.Platform$OS.type == "windows") {
  Sys.setenv(LC_ALL = "French_France.UTF-8")
  if (!l10n_info()[["UTF-8"]]) Sys.setlocale("LC_CTYPE", "French_France.UTF-8")
}
library(shiny)
library(DT)
options(sass.cache = file.path(tempdir(), "optiroute-sass"))

# Données, statistiques et graphiques du cours.
source("analyse.R", local = TRUE, encoding = "UTF-8")
source("R/plots.R", local = TRUE, encoding = "UTF-8")
articles <- read_csv("data/literature_results.csv", show_col_types = FALSE)
conditions <- jsonlite::read_json("results/conditions.json")

# Connexion aux algorithmes et affichage dans Shiny.
source("R/python_connection.R", local = TRUE, encoding = "UTF-8")
racine <- getwd()
pont <- connexion(racine)
source("R/helpers.R", local = TRUE, encoding = "UTF-8")
source("R/ui.R", local = TRUE, encoding = "UTF-8")
source("R/server.R", local = TRUE, encoding = "UTF-8")

ui <- interface(pont$get_available_instances())
shinyApp(ui = ui, server = serveur)
