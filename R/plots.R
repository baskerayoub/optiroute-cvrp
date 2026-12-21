# Graphiques du cours. Le dépôt a l'identifiant 0 et une demande nulle.
histogramme_demandes <- function(sommets) {
  clients <- sommets |> filter(id != 0)
  ggplot(clients, aes(x = demande)) +
    geom_histogram(bins = 10, fill = "steelblue", color = "white") +
    labs(x = "Demande", y = "Nombre de clients") +
    theme_minimal()
}

positions <- function(sommets) {
  plot_ly(data = sommets, x = ~x, y = ~y, color = ~type,
          colors = c("Client" = "#0796B2", "Dépôt" = "#102849"),
          type = "scatter", mode = "markers", marker = list(size = 10),
          text = ~paste(type, id, "· demande", demande), hoverinfo = "text")
}

boite_distances <- function(essais) {
  ggplot(essais, aes(x = "ALNS", y = distance)) +
    geom_boxplot(fill = "bisque", outlier.shape = NA) +
    geom_point(color = "chocolate") +
    labs(x = NULL, y = "Distance par essai") +
    theme_minimal()
}

barres <- function(methodes, valeurs) {
  plot_ly(x = methodes, y = valeurs, type = "bar",
          marker = list(color = couleurs[methodes]))
}

courbes <- function(historique) {
  plot_ly(data = historique, x = ~iteration, y = ~courant, type = "scatter", mode = "lines",
          name = "Solution courante", line = list(color = "#089BB5")) |>
    add_lines(y = ~meilleur, name = "Meilleure solution", line = list(color = "#244BC1"))
}

carte_thermique <- function(matrice) {
  ids <- 0:(nrow(matrice) - 1)
  plot_ly(x = ids, y = ids, z = matrice, type = "heatmap",
          colors = c("#EFF6FF", "#67D6E4", "#2563EB", "#0F172A")) |>
    layout(yaxis = list(autorange = "reversed"))
}

# Même couleur sur le plan et dans le tableau de bord pour un véhicule donné.
teintes <- c("#2563EB", "#0B9A75", "#E58012", "#8551CE", "#DB4661", "#039FB9",
             "#565A86", "#A14A1B", "#C844AC", "#498518", "#1E7493", "#B89A00")

tracer_routes <- function(sommets, resultat, etiquettes = FALSE, filtre = 0,
                          fleches = FALSE, legende = TRUE) {
  plan <- plot_ly()
  choix <- seq_along(resultat$routes)
  if (filtre %in% choix) choix <- filtre

  for (i in choix) {
    # Le sommet 0 est à la ligne 1 du tableau R, le client 1 à la ligne 2, etc.
    chemin <- resultat$routes[[i]]
    points <- sommets[chemin + 1, ]
    couleur <- teintes[1 + (i - 1) %% length(teintes)]
    info <- paste(points$type, points$id, "· demande", points$demande,
                  "<br>Véhicule", i, "· charge", resultat$charges[i],
                  "· distance", resultat$distances[i])
    plan <- add_trace(plan, x = points$x, y = points$y, type = "scatter",
                      mode = if (etiquettes) "lines+markers+text" else "lines+markers",
                      name = paste("V", i), legendgroup = as.character(i),
                      text = if (etiquettes) ifelse(points$id == 0, "", points$id),
                      textposition = "top center", hovertext = info, hoverinfo = "text",
                      line = list(color = couleur, width = 2),
                      marker = list(color = couleur, size = 8, line = list(color = "white", width = 1)))
    if (fleches) plan <- ajouter_fleches(plan, points, couleur, i)
  }

  plan <- add_markers(plan, x = sommets$x[1], y = sommets$y[1], name = "Dépôt",
                      text = "Dépôt 0", hoverinfo = "text",
                      marker = list(symbol = "diamond", size = 16, color = "#0F172A"))
  finition(plan, legende, axe = TRUE)
}

# Compléments d'affichage propres au plan interactif.
ajouter_fleches <- function(plan, points, couleur, i) {
  dx <- diff(points$x)
  dy <- diff(points$y)
  directions <- c("→", "↗", "↑", "↖", "←", "↙", "↓", "↘")
  angle <- round(atan2(dy, dx) * 4 / pi)
  add_trace(plan, x = head(points$x, -1) + dx / 2, y = head(points$y, -1) + dy / 2,
            type = "scatter", mode = "text", text = directions[1 + angle %% 8],
            textfont = list(color = couleur, size = 17), legendgroup = as.character(i),
            showlegend = FALSE, hoverinfo = "skip")
}

finition <- function(p, legende = FALSE, axe = FALSE) {
  x <- list(title = "", gridcolor = "#E8EDF5", zeroline = FALSE, automargin = TRUE)
  y <- x
  if (axe) y$scaleanchor <- "x"
  p |>
    layout(showlegend = legende, xaxis = x, yaxis = y,
           margin = list(l = 42, r = 18, b = 38, t = 12),
           legend = list(orientation = "h", x = 0, y = -0.15, font = list(size = 11))) |>
    config(locale = "fr", displaylogo = FALSE)
}
