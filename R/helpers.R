# Fonctions d'affichage communes aux pages Shiny.
defaut <- function(x, autre = NA_real_) if (is.null(x) || !length(x)) autre else x
fmt <- function(x, d = 0, unite = "") {
  x <- defaut(x)
  ifelse(is.na(x) | !is.finite(x), "—",
         paste0(formatC(x, digits = d, format = "f", big.mark = " ", decimal.mark = ","), unite))
}
duree <- function(t) {
  ifelse(t < 0.1, fmt(t * 1000, 2, " ms"), fmt(t, 2, " s"))
}

statuts <- c(REALISABLE = "Réalisable", TIME_LIMIT = "Temps limite atteint", OPTIMAL = "Optimum prouvé",
             GAP_LIMIT = "Tolérance atteinte", INFEASIBLE = "Irréalisable", MEMORY_LIMIT = "Limite mémoire",
             STAGNATION = "Stagnation", ITERATIONS = "Itérations terminées",
             ECHEC_REPARATION = "Réparation impossible", ECHEC_INITIALISATION = "Initialisation impossible")
etat <- function(x) ifelse(x %in% names(statuts), statuts[x], x)

carte <- function(titre, ..., outil = NULL, classe = "") {
  div(class = paste("panneau", classe), div(class = "entete", tags$h3(titre), outil), ...)
}
kpi <- function(nom, valeur, note, symbole, ton = "bleu") {
  div(class = "kpi", div(class = "kpi-haut", span(nom), span(class = paste("pastille", ton), icon(symbole))),
      tags$strong(valeur), tags$small(note))
}
badge <- function(texte, type = "vert") span(class = paste("badge-etat", type), texte)
telecharger <- function(id, texte = "Exporter en CSV") downloadButton(id, texte, class = "secondaire")
grille <- function(...) div(class = "grille", ...)
table_interactive <- function(x, n = 8, recherche = TRUE, liens = FALSE, fixe = FALSE) {
  langue <- list(search = "Rechercher", lengthMenu = "_MENU_ lignes", info = "_START_ à _END_ sur _TOTAL_",
                 infoEmpty = "Aucune ligne", zeroRecords = "Aucun résultat", emptyTable = "Aucune donnée",
                 infoFiltered = "(sur _MAX_)", paginate = list(previous = "Précédent", "next" = "Suivant",
                 first = "Début", last = "Fin"))
  DT::datatable(x, rownames = FALSE, escape = if (liens) setdiff(names(x), "Source") else TRUE,
    extensions = if (fixe) "FixedHeader" else character(0), selection = "none",
    class = "compact hover stripe", options = list(pageLength = n, scrollX = TRUE, fixedHeader = fixe,
      language = langue, searching = recherche, lengthChange = FALSE, autoWidth = TRUE, order = list()))
}

# Une ligne par camion. La demande et la capacité ont la même unité.
donnees_tournees <- function(r, capacite) {
  trajets <- character(length(r$routes))
  for (i in seq_along(r$routes)) {
    trajets[i] <- paste(r$routes[[i]], collapse = " → ")
  }
  data.frame(Véhicule = seq_along(trajets), Tournée = trajets,
             Charge = r$charges, Capacité = capacite, Distance = r$distances) |>
    mutate(Remplissage = round(100 * Charge / Capacité, 1))
}

# Rejouer les fusions de Clarke-Wright dans l'ordre.
routes_etape <- function(sommets, matrice, fusions, etape) {
  routes <- list()
  for (i in sommets$id[-1]) routes[[i]] <- c(0, i, 0)

  for (i in seq_len(min(etape, length(fusions)))) {
    fusion <- fusions[[i]]
    routes[[fusion$gauche]] <- fusion$chemin
    routes[[fusion$droite]] <- numeric(0)
  }
  routes <- routes[lengths(routes) > 0]

  charges <- distances <- numeric(length(routes))
  for (i in seq_along(routes)) {
    lignes <- routes[[i]] + 1
    charges[i] <- sum(sommets$demande[lignes])
    for (j in 2:length(lignes)) {
      distances[i] <- distances[i] + matrice[lignes[j - 1], lignes[j]]
    }
  }
  list(routes = routes, charges = charges, distances = distances)
}

matrice_df <- function(m) {
  x <- as.data.frame(m)
  names(x) <- as.character(seq_len(ncol(x))-1L)
  data.frame(Sommet = seq_len(nrow(x))-1L, x, check.names = FALSE)
}
afficher_modele <- function() {
  # Protéger les délimiteurs LaTeX du traitement des caractères Markdown.
  brut <- readLines("documentation/modele_mathematique.md", encoding = "UTF-8", warn = FALSE)
  brut <- gsub("\\", "\\\\", brut, fixed = TRUE)
  HTML(commonmark::markdown_html(paste(brut, collapse = "\n")))
}
afficher_comparatif <- function(d) {
  tableau <- d |>
    mutate(distance = fmt(distance), vehicules = fmt(vehicules),
           temps_s = duree(temps_s), memoire_mo = fmt(memoire_mo, 1),
           gap_pct = fmt(gap_pct, 2, " %"))
  names(tableau) <- c("Algorithme", "Distance", "Véhicules", "Temps", "Mémoire (Mo)",
                      "Référence", "Écart", "Statut", "Origine", "Réalisable", "Preuve")
  table_interactive(tableau, 3, FALSE)
}

lien <- function(texte, url) tags$a(texte, href = url, target = "_blank", rel = "noopener")
