# Les blocs suivent le menu de l'application.
serveur <- function(input, output, session) {
  # Les données sont relues uniquement si la sélection change.
  instance <- reactive(pont$load_instance(req(input$instance)))
  sommets <- reactive(bind_rows(instance()$sommets))
  distances <- reactive({
    fichier <- paste0("data/matrices/", instance()$instance, ".csv")
    tableau <- read_csv(fichier, show_col_types = FALSE)
    as.matrix(select(tableau, -sommet))
  })

  # Un nouveau calcul remplace le résultat affiché dans cette session.
  cache <- reactiveValues()
  gerer_calculs(input, output, session, cache)
  campagne <- reactive({
    valeurs <- list()
    for (methode in names(couleurs)) {
      r <- pont$get_saved_run(req(input$instance), methode)
      r$origine <- "Campagne livrée"
      valeurs[[methode]] <- r
    }
    valeurs
  })
  resultat <- function(methode) {
    r <- cache[[paste(input$instance, methode)]]
    if (is.null(r)) r <- campagne()[[methode]]
    r
  }
  courant <- reactive(resultat(req(input$algo)))
  alns <- reactive(resultat("ALNS"))
  essais <- reactive(bind_rows(alns()$essais))
  historique <- reactive(bind_rows(alns()$historique))

  # 1. Tableau de bord
  output$sous_titre <- renderUI({
    r <- courant()
    tagList(input$instance, " · ", input$algo, " · ", r$origine,
            if (input$algo=="ALNS") paste0(" · Meilleur sur ", r$statistiques$essais, " essai(s)"))
  })
  output$choix_actuel <- renderUI(tags$b(input$instance, " · ", input$algo))
  output$indicateurs <- renderUI({
    r <- courant()
    div(class = "indicateurs",
        kpi("Distance totale", fmt(r$distance), paste("Optimum CVRPLIB ·", fmt(r$reference)), "route"),
        kpi("Temps d’exécution", duree(r$temps_s), if (input$algo=="ALNS") paste("Graine", r$seed) else etat(r$statut), "stopwatch", "cyan"),
        kpi("Mémoire résidente", fmt(r$memoire_mo, 1, " Mo"), "Pic observé du processus", "microchip", "vert"),
        kpi("Écart de référence", fmt(r$gap_pct, 2, " %"), if (r$preuve) "Optimum prouvé" else "Par rapport à CVRPLIB", "bullseye", "orange"))
  })
  metrique <- function(label, valeur) div(class = "metrique", tags$small(label), tags$b(valeur))
  fiche <- reactive({
    x <- instance()
    div(class = "bande", metrique("Clients", x$clients), metrique("Véhicules disponibles", x$vehicules),
      metrique("Capacité unitaire", x$capacite), metrique("Demande totale", fmt(x$demande)),
      metrique("Référence optimale", fmt(x$reference)), metrique("Convention", x$distance))
  })
  output$fiche <- renderUI(fiche())
  output$meta <- renderUI(tagList(fiche(), p("Dépôt 0 · nœud VRP", instance()$depot_vrp,
    " · Collecte du", instance()$date, " · ", lien("Fiche CVRPLIB", instance()$source))))
  exige_solution <- function(r) validate(need(isTRUE(r$realisable), paste(etat(r$statut), "· Aucune solution validée.")))
  output$dispo <- renderUI(if (courant()$realisable) badge("Réalisable") else badge("Sans solution", "rouge"))
  output$charges <- renderUI({
    r <- courant()
    exige_solution(r)
    q <- instance()$capacite
    lignes <- list()
    for (i in seq_along(r$charges)) {
      couleur <- teintes[i]
      largeur <- 100 * r$charges[i] / q
      lignes[[i]] <- tagList(
        div(class = "ligne-charge",
            span(span(class = "point", style = paste0("background:", couleur)), paste("Véhicule", i)),
            span(paste(r$charges[i], "/", q))),
        div(class = "trait", span(style = paste0("background:", couleur, ";width:", largeur, "%")))
      )
    }
    div(div(class = "total-charge", tags$strong(fmt(100 * mean(r$charges) / q, 1, " %")),
            paste("Remplissage moyen ·", r$vehicules, "véhicules")),
        div(class = "charges", lignes))
  })
  output$plan <- renderPlotly({
    exige_solution(courant())
    tracer_routes(sommets(), courant())
  })

  # 2. Données
  output$clients <- renderDT(table_interactive(sommets(), 10), server = FALSE)
  output$histogramme <- renderPlotly(ggplotly(histogramme_demandes(sommets())))
  output$nuage <- renderPlotly(finition(positions(sommets()), legende = TRUE, axe = TRUE))

  # 3. Distances. Une seule moitié de la matrice suffit pour les statistiques.
  output$mat_stats <- renderUI({
    m <- distances()
    valeurs <- m[upper.tri(m)]
    div(class = "indicateurs",
        kpi("Symétrie", if (isSymmetric(unname(m))) "Oui" else "Non",
            paste(nrow(m), "×", ncol(m)), "border-all"),
        kpi("Minimum", min(valeurs), "Hors diagonale", "arrow-down", "vert"),
        kpi("Maximum", max(valeurs), "Hors diagonale", "arrow-up", "orange"),
        kpi("Moyenne", fmt(mean(valeurs), 2), "Hors diagonale", "calculator", "cyan"))
  })
  output$matrice <- renderDT({
    d <- matrice_df(distances())
    t <- table_interactive(d, 10, fixe = TRUE)
    DT::formatStyle(t, names(d)[-1], backgroundColor = DT::styleInterval(max(distances())*c(.2, .45, .7),
        c("#F8FAFC", "#EAF7FF", "#D2E6FF", "#ADCDFD")))
  }, server = FALSE)
  output$chaleur <- renderPlotly(carte_thermique(distances()))

  # 4. Optimisation. Le fichier enregistré ne contient pas le détail des fusions.
  cw <- reactive({
    r <- resultat("Clarke-Wright")
    if (is.null(r$fusions)) r <- pont$run_clarke_wright(input$instance)
    r
  })
  output$details_calcul <- renderUI({
    r <- courant()
    tagList(badge(etat(r$statut), if (!r$realisable) "rouge" else if (r$statut=="TIME_LIMIT") "orange" else "vert"),
      if (!r$realisable) p("Aucune solution validée. Les valeurs manquantes sont signalées par un tiret."),
      switch(r$algorithme,
        "Clarke-Wright" = p(r$nb_fusions, "fusions ·", r$nb_standard, "tournées avant réparation · Réparation", r$reparation),
        "Branch-and-Cut" = p("Incumbent", fmt(r$incumbent), "· Borne duale", fmt(r$borne, 2),
            "· Écart SCIP", fmt(r$gap_scip_pct, 2, " %"), "· Nœuds", r$noeuds, "·",
            if (r$preuve) "Optimalité prouvée" else "Optimalité non prouvée"),
        "ALNS" = p("Meilleure graine", r$seed, "·", r$statistiques$essais, "essai(s) · Temps cumulé", duree(r$temps_cumule_s))))
  })
  observeEvent(cw()$nb_fusions, updateSliderInput(session, "etape", max = cw()$nb_fusions, value = 0))
  output$texte_fusion <- renderUI({
    n <- min(input$etape, cw()$nb_fusions)
    if (n==0) return(p("Départ avec une tournée par client."))
    f <- cw()$fusions[[n]]
    p("Liaison", f$i, "→", f$j, "· Économie", f$economie, "·", instance()$clients-n, "tournées")
  })
  output$fusion <- renderPlotly({
    etape <- routes_etape(sommets(), distances(), cw()$fusions, input$etape)
    tracer_routes(sommets(), etape, legende = FALSE)
  })
  output$economies <- renderDT(table_interactive(matrice_df(do.call(rbind, cw()$economies))), server = FALSE)

  # 5. Tournées par véhicule
  observeEvent(courant(), {
    n <- length(courant()$routes)
    updateSelectInput(session, "vehicule", choices = c("Tous" = "0", setNames(seq_len(n), paste("Véhicule", seq_len(n)))), selected = "0")
  })
  output$grand_plan <- renderPlotly({
    r <- courant()
    exige_solution(r)
    j <- as.integer(req(input$vehicule))
    tracer_routes(sommets(), r, input$etiquettes, j, input$sens)
  })
  tournees <- reactive({
    exige_solution(courant())
    donnees_tournees(courant(), instance()$capacite)
  })
  output$vehicules <- renderDT({
    t <- table_interactive(tournees(), 12)
    DT::formatStyle(t, "Remplissage", background = DT::styleColorBar(c(0, 100), "#BBF1DD"),
                    backgroundSize = "100% 70%", backgroundRepeat = "no-repeat", backgroundPosition = "center")
  }, server = FALSE)

  # 6. Une ligne par méthode, avec la même référence pour les trois lignes.
  comparaison <- reactive({
    tableau <- data.frame()
    for (methode in names(couleurs)) {
      r <- resultat(methode)
      ligne <- data.frame(algorithme = methode, distance = defaut(r$distance),
                          vehicules = defaut(r$vehicules), temps_s = r$temps_s,
                          memoire_mo = r$memoire_mo, reference = r$reference,
                          gap_pct = defaut(r$gap_pct), statut = etat(r$statut),
                          origine = r$origine, faisable = ifelse(r$realisable, "Oui", "Non"),
                          preuve = ifelse(r$preuve, "Oui", "Non"))
      tableau <- rbind(tableau, ligne)
    }
    tableau
  })
  output$comparatif <- renderDT(afficher_comparatif(comparaison()), server = FALSE)
  output$synthese <- renderDT({
    choix <- comparaison() |> filter(algorithme == input$algo)
    afficher_comparatif(choix)
  }, server = FALSE)
  output$origine_comparaison <- renderUI({
    p("ALNS · Meilleur coût sur", nrow(essais()), "essai(s). Le temps et la mémoire correspondent à cet essai.",
      "La mémoire des calculs interactifs inclut R.")
  })
  output$bar_distance <- renderPlotly(barres(comparaison()$algorithme, comparaison()$distance))
  output$bar_temps <- renderPlotly(barres(comparaison()$algorithme, comparaison()$temps_s))
  output$bar_memoire <- renderPlotly(barres(comparaison()$algorithme, comparaison()$memoire_mo))
  output$bar_gap <- renderPlotly(barres(comparaison()$algorithme, comparaison()$gap_pct))
  output$bar_vehicules <- renderPlotly(barres(comparaison()$algorithme, comparaison()$vehicules))
  output$tailles <- renderPlotly(finition(comparaison_tailles, legende = TRUE))

  # 7. Les statistiques changent aussi après un nouvel essai.
  output$stats_alns <- renderUI({
    exige_solution(alns())
    z <- essais() |>
      summarise(essais = n(), minimum = min(distance, na.rm = TRUE),
                maximum = max(distance, na.rm = TRUE), moyenne = mean(distance, na.rm = TRUE),
                mediane = median(distance, na.rm = TRUE), ecart_type = sd(distance, na.rm = TRUE),
                taux_realisable_pct = 100 * mean(realisable), temps_moyen_s = mean(temps_s))
    div(class = "indicateurs", kpi("Meilleur coût", fmt(z$minimum), paste("Maximum", fmt(z$maximum)), "trophy", "vert"),
        kpi("Moyenne", fmt(z$moyenne, 2), paste("Médiane", fmt(z$mediane, 1)), "calculator"),
        kpi("Écart-type", fmt(z$ecart_type, 2), paste(z$essais, "essai(s)"), "chart-line", "orange"),
        kpi("Réalisabilité", fmt(z$taux_realisable_pct, 0, " %"), paste("Moyenne", duree(z$temps_moyen_s)), "check", "cyan"))
  })
  output$info_alns <- renderUI(p(alns()$origine, "· Graine", alns()$seed, "·", alns()$ameliorations,
      "améliorations · Abscisse en itérations, ordonnée en distance"))
  output$convergence <- renderPlotly({
    exige_solution(alns())
    finition(courbes(historique()), legende = TRUE)
  })
  output$boite <- renderPlotly({
    exige_solution(alns())
    ggplotly(boite_distances(essais()))
  })
  output$poids <- renderDT({
    exige_solution(alns())
    d <- bind_rows(alns()$operateurs) |>
      mutate(poids = fmt(poids, 2),
             frequence = fmt(100 * selections / alns()$iterations_effectuees, 1, " %"))
    names(d) <- c("Famille", "Opérateur", "Poids", "Sélections", "Fréquence")
    table_interactive(d, 6, FALSE)
  }, server = FALSE)
  output$repetitions <- renderDT({
    d <- essais() |>
      select(seed, distance, gap_pct, temps_s, memoire_mo, iterations_effectuees, statut) |>
      mutate(gap_pct = round(gap_pct, 3), temps_s = round(temps_s, 3),
             memoire_mo = round(memoire_mo, 3), statut = etat(statut)) |>
      arrange(seed)
    names(d) <- c("Graine", "Coût", "Écart (%)", "Temps (s)", "Mémoire (Mo)", "Itérations", "Arrêt")
    table_interactive(d, 10, FALSE)
  }, server = FALSE)

  # 8. Comparer les coûts quand la convention de distance est connue.
  selection_lit <- reactive({
    articles |>
      filter(instance == input$instance) |>
      mutate(obtenu = defaut(courant()$distance),
             ecart = ifelse(comparabilite == "Coûts comparables", 100 * (obtenu - resultat) / resultat, NA))
  })
  comparables <- reactive(selection_lit() |> filter(!is.na(ecart)) |> arrange(resultat))
  output$lecture_lit <- renderUI(p(input$instance, " · ", input$algo, " · Écart relatif au coût publié. Un tiret indique une comparaison non établie."))
  output$publications <- renderDT({
    x <- selection_lit()
    d <- data.frame(Instance = x$instance, Méthode = x$algorithme, Publié = x$resultat, Obtenu = fmt(x$obtenu),
      Écart = fmt(x$ecart, 2, " %"), Référence = instance()$reference, Année = x$annee,
      Source = sprintf('<a target="_blank" rel="noopener" href="https://doi.org/%s">DOI · tab. %s</a>', x$doi, x$tableau),
      Auteurs = x$auteurs, Statistique = x$statistique, Convention = x$distance, Portée = x$comparabilite)
    table_interactive(d, 8, FALSE, TRUE)
  }, server = FALSE)
  output$graph_lit <- renderPlotly({
    exige_solution(courant())
    d <- comparables()
    finition(plot_ly(x = c(d$algorithme, paste("Notre", input$algo)), y = c(d$resultat, courant()$distance),
       type = "bar", marker = list(color = c(rep("#06B6D4", nrow(d)), unname(couleurs[input$algo])))))
  })
  output$interpretation <- renderUI({
    x <- comparables()
    if (nrow(x)) {
      p("Par rapport au meilleur coût comparable de cette sélection (", x$algorithme[1], "), la différence signée est de",
        fmt(x$obtenu[1]-x$resultat[1]), "unités. Un signe positif indique une distance plus longue.")
    }
  })

  # 9 et 10. Le modèle est affiché directement dans ui.R.
  output$conditions <- renderUI({
    x <- conditions
    m <- x$machine
    tagList(p(m$cpu, "·", fmt(m$ram_go, 1, " Go"), "·", m$systeme, "· SCIP", m$SCIP),
      p("Campagne livrée ·", x$runs, "essais ALNS par taille, graines", x$alns$seed, "à", x$alns$seed+x$runs-1,
        "·", x$alns$iterations, "itérations au maximum, arrêt après", x$alns$patience,
        "sans progrès · SCIP limité à", x$scip$time_limit, "s avec un fil et une tolérance nulle."))
  })
  output$references <- renderUI({
    x <- articles[!duplicated(articles$doi), ]
    sources <- list()
    for (i in 1:nrow(x)) {
      sources[[i]] <- p(x$auteurs[i], paste0(" (", x$annee[i], "). "),
                        lien(x$titre[i], x$source[i]), " · ", x$revue[i])
    }
    tagList(sources)
  })

  # Les cinq exports CSV utilisent le même principe.
  csv <- function(nom, donnees) downloadHandler(
    filename = function() paste0(input$instance, "_", nom, ".csv"),
    content = function(f) write.csv(donnees(), f, row.names = FALSE, fileEncoding = "UTF-8", na = ""))
  output$csv_donnees <- csv("clients", sommets)
  output$csv_matrice <- csv("distances", function() matrice_df(distances()))
  output$csv_tournees <- csv("tournees", tournees)
  output$csv_comparatif <- csv("comparaison", comparaison)
  output$csv_historique <- csv("convergence", historique)
  output$json_calcul <- downloadHandler(filename = function() paste0(input$instance, "_resultats.json"),
    content = function(f) jsonlite::write_json(list(selection = input$algo, resultat = courant(), comparaison = comparaison()),
      f, auto_unbox = TRUE, pretty = TRUE, na = "null", null = "null", digits = NA))
}
