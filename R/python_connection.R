# Le chemin doit être fixé avant tout import Python, y compris dans le processus de calcul.
connexion <- function(racine = getwd()) {
  relatif <- if (.Platform$OS.type == "windows") ".venv/Scripts/python.exe" else ".venv/bin/python"
  exe <- file.path(racine, relatif)
  if (!file.exists(exe)) stop("Environnement Python absent. Exécutez setup_windows.bat.")
  exe <- gsub("\\\\", "/", path.expand(exe))
  Sys.setenv(RETICULATE_PYTHON = exe, PYTHONUTF8 = "1")
  reticulate::use_python(exe, required = TRUE)
  configuration <- reticulate::py_config()
  actif <- gsub("\\\\", "/", path.expand(configuration$python))
  if (tolower(normalizePath(actif, winslash = "/")) != tolower(normalizePath(exe, winslash = "/"))) stop("Redémarrez la session R pour changer de Python.")
  reticulate::import_from_path("python.shiny_bridge", path = racine, convert = TRUE)
}

# callr transmet uniquement des chaînes, nombres et listes sérialisés.
calcul_separe <- function(racine, nom, methode, reglages) {
  callr::r_bg(function(racine, nom, methode, reglages) {
    setwd(racine)
    source("R/python_connection.R", encoding = "UTF-8", local = TRUE)
    pont <- connexion(racine)
    pont$lancer(nom, methode, reglages)
  }, args = list(racine, nom, methode, reglages), supervise = TRUE)
}

# Seule cette partie gère les boutons, le processus et les résultats de la session.
gerer_calculs <- function(input, output, session, cache) {
  en_cours <- reactiveVal(NULL)
  message_calcul <- reactiveVal(NULL)
  reglages <- reactive({
    p <- list(scip = list(time_limit = input$limite, gap = input$gap/100, threads = input$threads, seed = input$graine_scip),
              alns = list(iterations = input$iterations, seed = input$graine, runs = input$essais,
                        temperature = input$temperature, refroidissement = input$froid,
                        retrait = input$retrait/100, reaction = input$reaction, patience = input$patience))
    if (any(!is.finite(unlist(p)))) stop("Complétez tous les paramètres numériques.")
    p
  })

  # Le clic lance le calcul. Shiny reste disponible pour changer de page.
  demarrer <- function(methode) {
    if (!is.null(en_cours())) return()
    tryCatch({
      parametres <- reglages()
      processus <- calcul_separe(racine, input$instance, methode, parametres)
      en_cours(list(travail = processus, nom = input$instance, methode = methode, debut = Sys.time()))
      session$sendCustomMessage("occupation", TRUE)
      message_calcul(NULL)
    }, error = function(e) message_calcul(div(class = "statut rouge", conditionMessage(e))))
  }
  observeEvent(input$lancer, demarrer(input$algo))
  observeEvent(input$comparer, demarrer("Tous"))
  observe({
    job <- en_cours()
    if (is.null(job)) return()
    if (job$travail$is_alive()) {
      invalidateLater(400, session)
      return()
    }
    tryCatch({
      resultats <- job$travail$get_result()
      for (r in resultats) {
        r$origine <- "Session actuelle"
        cache[[paste(r$instance, r$algorithme)]] <- r
      }
      message_calcul(div(class = "statut vert", icon("check"), job$nom,
        if (length(resultats)>1) "Trois méthodes calculées. Consultez la comparaison." else
          paste(resultats[[1]]$algorithme, "·", etat(resultats[[1]]$statut))))
    }, error = function(e) {
      message_calcul(div(class = "statut rouge", "Échec du calcul.", conditionMessage(e)))
    }, finally = {
      en_cours(NULL)
      session$sendCustomMessage("occupation", FALSE)
    })
  })
  session$onSessionEnded(function() {
    job <- isolate(en_cours())
    if (!is.null(job) && job$travail$is_alive()) job$travail$kill()
  })
  observeEvent(input$reset, {
    valeurs <- c(limite = 20, gap = 0, threads = 1, graine_scip = 42, iterations = 600, graine = 42,
                 temperature = 12, froid = .993, retrait = 16, reaction = .25, patience = 350, essais = 1)
    for (id in names(valeurs)) updateNumericInput(session, id, value = valeurs[[id]])
    for (a in names(couleurs)) cache[[paste(input$instance, a)]] <- NULL
    updateCheckboxInput(session, "tous_reglages", value = FALSE)
    message_calcul(NULL)
  })
  observeEvent(list(input$algo, input$instance), message_calcul(NULL), ignoreInit = TRUE)
  output$progression <- renderUI({
    job <- en_cours()
    if (is.null(job)) return(message_calcul())
    invalidateLater(1000, session)
    div(class = "statut bleu", span(class = "attente"), "Calcul en cours ·", job$nom, "·",
        if (job$methode=="Tous") "Trois méthodes" else job$methode, "·",
        fmt(as.numeric(difftime(Sys.time(), job$debut, units = "secs")), 0, " s"))
  })
}
