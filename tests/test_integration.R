# Depuis la racine du projet, lancer Rscript tests/test_integration.R.
if (.Platform$OS.type == "windows") {
  Sys.setenv(LC_ALL="French_France.UTF-8")
  if (!l10n_info()[["UTF-8"]]) Sys.setlocale("LC_CTYPE","French_France.UTF-8")
}
source("app.R", encoding="UTF-8")
stopifnot(distance_tournee == 65, nrow(resultats) == 36, nrow(meilleurs) == 9, nrow(bilan_alns) == 3,
          all(abs(resultats$gap_pct - mesures$ecart) < 1e-8))
stats_python <- read_csv("results/alns_statistics.csv", show_col_types = FALSE)
for (colonne in c("essais", "minimum", "maximum", "moyenne", "mediane", "ecart_type")) {
  stopifnot(isTRUE(all.equal(bilan_alns[[colonne]], stats_python[[colonne]])))
}
for (taille in pont$get_available_instances()) {
  fichier <- paste0("data/matrices/", taille, ".csv")
  matrice <- as.matrix(select(read_csv(fichier, show_col_types = FALSE), -sommet))
  stopifnot(all(matrice == do.call(rbind, pont$get_distance_matrix(taille))))
  cw <- pont$run_clarke_wright(taille)
  points <- bind_rows(pont$load_instance(taille)$sommets)
  etape <- routes_etape(points, matrice, cw$fusions, cw$nb_fusions)
  stopifnot(sum(etape$distances) == cw$distance, all(etape$charges == cw$charges))
  h <- bind_rows(pont$get_saved_run(taille, "ALNS")$historique)
  series <- plotly_build(courbes(h))$x$data
  stopifnot(length(series) == 2, all(series[[1]]$y == h$courant), all(series[[2]]$y == h$meilleur))
}
message("Statistiques, matrices, fusions et courbes vérifiées pour les trois tailles.")
nom <- "A-n32-k5"
stopifnot(length(pont$get_available_instances())==3L,pont$load_instance(nom)$clients==31L,
          length(pont$get_distance_matrix(nom))==32L,
          length(pont$get_benchmark_results()$resultats)==36L,
          length(pont$get_literature_results())>=3L)
options_test <- list(scip=list(time_limit=1,threads=1L),alns=list(iterations=20L,seed=82L,runs=2L))
rs <- pont$run_all_algorithms(nom,options_test)
stopifnot(length(rs)==3L,length(rs[[3]]$essais)==2L)
for(r in rs) {
  controle <- pont$validate_solution(nom,r$routes)
  stopifnot(isTRUE(r$realisable),length(r$routes)==5L,identical(controle$distance,r$distance))
}
travail <- calcul_separe(racine,nom,"ALNS",options_test)
travail$wait(90000)
stopifnot(!travail$is_alive(),travail$get_result()[[1]]$distance==rs[[3]]$distance)
stopifnot(inherits(interface(pont$get_available_instances()),"shiny.tag.list") ||
          inherits(interface(pont$get_available_instances()),"shiny.tag"))
shiny::testServer(serveur, {
  session$setInputs(instance="A-n32-k5", algo="ALNS", vehicule="0", etiquettes=FALSE, sens=FALSE, etape=0)
  stopifnot(nrow(sommets())==32, nrow(tournees())==5, nrow(comparaison())==3,
            !is.null(output$indicateurs), !is.null(output$plan), !is.null(output$matrice),
            distances()[1,2]==35, tournees()$Distance[1]==distance_tournee)
  session$setInputs(instance="M-n151-k12", algo="Clarke-Wright")
  stopifnot(nrow(sommets())==151, nrow(tournees())==12, length(cw()$fusions)>0)
})
message("Liaison directe, calcul asynchrone et serveur Shiny vérifiés.")
