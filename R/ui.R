# Les pages partagent une instance et une méthode, toujours accessibles en haut.
titres <- c("Tableau de bord", "Exploration des données", "Matrice des distances", "Optimisation",
            "Visualisation des tournées", "Comparaison des algorithmes", "Analyse ALNS",
            "Comparaison avec la littérature", "Modèle mathématique", "Méthodologie et références")
navigation <- function(i, icone, texte = titres[i]) {
  tags$button(type = "button", class = paste("nav-item", if (i==1)"actif"), 'data-page' = i,
              icon(icone), span(texte))
}
page <- function(i, ...) tags$section(id = paste0("page", i), class = paste("page", if (i==1)"visible"),
                                      'data-title' = titres[i], ...)
champ <- function(id, titre, valeur, min, max, pas = 1) numericInput(id, titre, valeur, min, max, step = pas, width = "100%")
interface <- function(noms) {
  # Une variable par page. Les noms des sorties correspondent à ceux de server.R.
  accueil <- page(1,
    uiOutput("indicateurs"),
    div(class = "principal",
      carte("Plan des tournées", plotlyOutput("plan", height = "413px"),
        outil = tags$button(type = "button", class = "subtil", 'data-page' = 5, "Détail ", icon("arrow-up-right-from-square"))),
      carte("Utilisation de la flotte", uiOutput("charges"), outil = uiOutput("dispo"))),
    uiOutput("fiche"))

  donnees <- page(2, uiOutput("meta"), grille(
    carte("Répartition des demandes", plotlyOutput("histogramme", height = "310px")),
    carte("Positions des clients", plotlyOutput("nuage", height = "310px"))),
    carte("Sommets du réseau", DTOutput("clients"), outil = telecharger("csv_donnees")))

  matrice <- page(3, uiOutput("mat_stats"), carte("Distances entre sommets", DTOutput("matrice"), outil = telecharger("csv_matrice")),
    carte("Carte thermique", plotlyOutput("chaleur", height = "490px")))

  optimisation <- page(4,
    carte("Paramètres de résolution",
      div(class = "resume-choix", uiOutput("choix_actuel"),
        checkboxInput("tous_reglages", "Voir les réglages des trois méthodes", FALSE)),
      conditionalPanel("input.algo == 'Branch-and-Cut' || input.tous_reglages",
        tags$h4("Branch-and-Cut · SCIP"), div(class = "champs",
          champ("limite", "Limite SCIP (s)", 20, .01, 86400, .01),
          champ("gap", "Écart toléré (%)", 0, 0, 99, .1),
          champ("threads", "Fils de calcul maximum", 1, 1, 64), champ("graine_scip", "Graine SCIP", 42, 0, 2147483647))),
      conditionalPanel("input.algo == 'ALNS' || input.tous_reglages",
        tags$h4("Recherche ALNS"), div(class = "champs",
          champ("iterations", "Itérations", 600, 1, 1000000), champ("graine", "Graine initiale", 42, 0, 2147483500),
          champ("temperature", "Température initiale", 12, .001, 1e6, .1),
          champ("froid", "Refroidissement", .993, .001, 1, .001), champ("retrait", "Retrait (%)", 16, 1, 100),
          champ("reaction", "Réaction", .25, .01, 1, .01), champ("patience", "Stagnation (0 désactive)", 350, 0, 1000000),
          champ("essais", "Exécutions indépendantes", 1, 1, 100))),
      conditionalPanel("input.algo == 'Clarke-Wright' || input.tous_reglages",
        tags$h4("Clarke-Wright parallèle"), p("Les économies sont triées par ordre décroissant. La flotte est réparée si nécessaire.")),
      div(class = "actions", actionButton("lancer", "Lancer l’optimisation", icon = icon("play"), class = "primaire"),
        actionButton("comparer", "Comparer les trois méthodes", icon = icon("code-compare"), class = "secondaire"),
        actionButton("reset", "Réinitialiser", icon = icon("rotate-left"), class = "secondaire"),
        telecharger("json_calcul", "Télécharger les résultats"))),
    carte("Résultat sélectionné", uiOutput("details_calcul"), DTOutput("synthese")),
    conditionalPanel("input.algo == 'Clarke-Wright'",
      carte("Construction par économies",
        sliderInput("etape", "Fusions réalisées avant réparation", 0, 1, 0, step = 1, width = "100%"),
        uiOutput("texte_fusion"), plotlyOutput("fusion", height = "365px"),
        tags$details(tags$summary("Matrice des économies"), DTOutput("economies")))))

  tournees <- page(5, carte("Trajets aller-retour",
        div(class = "options", selectInput("vehicule", "Véhicule", c("Tous" = "0"), width = "170px", selectize = FALSE),
            checkboxInput("etiquettes", "Afficher les identifiants", TRUE), checkboxInput("sens", "Sens de parcours", TRUE)),
        plotlyOutput("grand_plan", height = "525px")),
      carte("Détail par véhicule", DTOutput("vehicules"), outil = telecharger("csv_tournees")))

  comparaison <- page(6, carte("Résultats par méthode", uiOutput("origine_comparaison"), DTOutput("comparatif"),
               outil = telecharger("csv_comparatif")),
    grille(carte("Distance totale", plotlyOutput("bar_distance", height = "265px")),
           carte("Temps écoulé · s", plotlyOutput("bar_temps", height = "265px")),
           carte("Pic de mémoire · Mo", plotlyOutput("bar_memoire", height = "265px")),
           carte("Écart à la référence · %", plotlyOutput("bar_gap", height = "265px")),
           carte("Véhicules utilisés", plotlyOutput("bar_vehicules", height = "265px")),
           carte("Écarts par taille · campagne livrée", plotlyOutput("tailles", height = "265px"))))

  analyse_alns <- page(7, uiOutput("stats_alns"),
    carte("Convergence de la meilleure exécution", uiOutput("info_alns"), plotlyOutput("convergence", height = "300px"),
          outil = telecharger("csv_historique")),
    grille(carte("Distribution des coûts", plotlyOutput("boite", height = "300px")),
           carte("Sélection des opérateurs", DTOutput("poids"))),
    carte("Trajectoires indépendantes", DTOutput("repetitions")))

  publications <- page(8, carte("Résultats publiés et mesure sélectionnée", uiOutput("lecture_lit"), DTOutput("publications")),
    carte("Coûts comparables", plotlyOutput("graph_lit", height = "310px")),
    carte("Comment lire les écarts", uiOutput("interpretation"),
          p("Les auteurs n'utilisent pas tous le même matériel, le même départ ni le même budget. Le coût SERR de 1 015 part d'une solution de 1 016. Notre initialisation provient de Clarke-Wright."),
          p("Les résultats BLS-PSO restent indicatifs car l'arrondi des distances n'est pas explicité.")))

  modele <- page(9, div(class = "panneau texte", afficher_modele()))

  methodologie <- page(10, div(class = "panneau texte",
    tags$h3("Protocole expérimental"), uiOutput("conditions"),
    tags$h3("Trois approches"),
    tags$h4("Branch-and-Cut"), p("SCIP résout un programme linéaire mixte à flux. Les coupes resserrent les bornes et le branchement sépare les possibilités. Une preuve est possible, au prix d'une recherche parfois très longue."),
    tags$h4("Clarke-Wright"), p("On relie deux extrémités compatibles selon l'économie de distance obtenue. La construction est rapide mais les choix de fusion sont irréversibles."),
    tags$h4("ALNS"), p("On retire puis réinsère des clients. Le recuit autorise des détours temporaires et les succès orientent le choix des opérateurs. La solution dépend des graines et du budget."),
    tags$h3("Indicateurs"), p("Écart de référence (%) = 100 × (coût obtenu − référence) / référence. L'écart SCIP confronte l'incumbent à la borne duale. Seul le statut optimal établit la preuve."),
    p("La durée comprend la construction, la réparation et les contrôles. Le pic de mémoire résidente est échantillonné toutes les 10 ms. Les calculs interactifs incluent la mémoire du processus R. La campagne isole chaque essai Python."),
    tags$h3("Sources"), lien("CVRPLIB · données et solutions officielles", "https://galgos.inf.puc-rio.br/cvrplib/en/instances"),
    uiOutput("references")))

  # Le menu et les deux sélecteurs sont communs à toutes les pages.
  fluidPage(theme = bslib::bs_theme(version = 5, primary = "#2563EB", base_font = "Segoe UI"),
    title = "OptiRoute — Optimisation des tournées CVRP", lang = "fr",
    tags$head(tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
      tags$link(rel = "icon", href = "icone.svg"), tags$link(rel = "stylesheet", href = "style.css"), tags$script(src = "script.js", defer = NA),
      tags$script(src = "mathjax/tex-svg.js", defer = NA)),
    tags$aside(id = "menu",
      div(class = "marque", span(class = "logo", icon("route")), div(tags$b("OptiRoute"), tags$small("Optimisation CVRP"))),
      tags$nav(
        tags$small("Espace de travail"),
        navigation(1, "table-columns"), navigation(2, "database", "Données"), navigation(3, "border-all", "Distances"),
        navigation(4, "sliders"), navigation(5, "route", "Tournées"),
        tags$small("Analyse"),
        navigation(6, "chart-column", "Comparaison"), navigation(7, "chart-line"), navigation(8, "book-open", "Littérature"),
        tags$small("Ressources"),
        navigation(9, "square-root-variable"), navigation(10, "book", "Méthodologie")),
      div(class = "pied-menu", span(class = "point"), "Calcul local", tags$small("R Shiny  /  Python  /  SCIP"))),
    tags$main(
      div(class = "barre", tags$button(id = "burger", type = "button", 'aria-label' = "Menu", icon("bars")),
          div(class = "fil", "OptiRoute", icon("angle-right"), span(id = "chemin", "Tableau de bord")),
          div(class = "choix",
            selectInput("instance", "Instance", setNames(noms, paste(c("Petite", "Moyenne", "Grande"), "·", noms)),
                        selectize = FALSE, width = "205px"),
            selectInput("algo", "Méthode", names(couleurs), selected = "ALNS", selectize = FALSE, width = "163px"))),
      div(class = "contenu",
        div(class = "intro", div(tags$h1(id = "titre", titres[1]), uiOutput("sous_titre")),
            tags$button(type = "button", class = "primaire", id = "vers_calcul", icon("sliders"), "Optimiser")),
        uiOutput("progression"),
        accueil, donnees, matrice, optimisation, tournees,
        comparaison, analyse_alns, publications, modele, methodologie
      )
    )
  )
}
