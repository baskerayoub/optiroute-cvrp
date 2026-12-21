# Installer uniquement les dépendances utilisées par l'application.
options(repos=c(CRAN="https://cloud.r-project.org"), timeout=300)
if (getRversion()<"4.3.0") stop("Utilisez une version récente de R 64 bits.")
paquets <- c("readr", "dplyr", "ggplot2", "plotly",
             "shiny", "bslib", "DT", "jsonlite", "commonmark", "reticulate", "callr")
absents <- setdiff(paquets,rownames(installed.packages()))
if ("dplyr" %in% rownames(installed.packages()) && packageVersion("dplyr") < "1.1.0") {
  absents <- c(absents, "dplyr")  # summarise(..., .by = ...)
}
if(length(absents)) {
  if (!any(file.access(.libPaths(),2)==0)) {
    cible <- strsplit(Sys.getenv("R_LIBS_USER"),.Platform$path.sep,fixed=TRUE)[[1]][1]
    dir.create(cible,recursive=TRUE,showWarnings=FALSE)
    .libPaths(c(cible,.libPaths()))
  }
  install.packages(absents,dependencies=NA)
}
for (nom in paquets) {
  if(!requireNamespace(nom,quietly=TRUE)) stop("Installation impossible pour ",nom)
  message(nom," ",as.character(packageVersion(nom)))
}
message("Dépendances R disponibles.")
