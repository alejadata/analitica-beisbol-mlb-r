# Expectativa pitagórica: pct esperado = R^x / (R^x + RA^x)
pitagorica <- function(carreras, permitidas, x) {
  1 / (1 + (permitidas / carreras)^x)
}
# Pythagenpat: el exponente depende del ambiente de anotación.
exponente_pat <- function(carreras, permitidas, juegos, z) ((carreras + permitidas) / juegos)^z

rmse <- function(a, b) sqrt(mean((a - b)^2))

ajustar_exponente <- function(d)
  optimize(function(x) rmse(d$pct, pitagorica(d$carreras, d$permitidas, x)), c(1, 3))$minimum

ajustar_pat <- function(d)
  optimize(function(z) rmse(d$pct, pitagorica(d$carreras, d$permitidas,
    exponente_pat(d$carreras, d$permitidas, d$juegos, z))), c(0.1, 0.5))$minimum

# Une cada equipo con su temporada siguiente (misma franquicia, año + 1).
emparejar_siguiente <- function(d) {
  s <- d; s$anio <- s$anio - 1
  merge(d, s, by = c("franquicia", "anio"), suffixes = c("", "_sig"))
}
