source("R/datos.R"); source("R/modelo.R")
descargar_datos()
d <- leer_equipos()
# Datos: 30 equipos por temporada, sin duplicados ni faltantes.
stopifnot(table(d$anio) == 30, range(d$anio) == c(2000, 2025),
          !anyDuplicated(d[, c("franquicia", "anio")]), !anyNA(d),
          abs(d$pct - 0.5) < 0.3, d$obp > 0.25, d$obp < 0.4, d$slg > 0.3, d$slg < 0.52)
# Fórmula pitagórica.
stopifnot(pitagorica(700, 700, 2) == 0.5, abs(pitagorica(2, 1, 2) - 0.8) < 1e-12,
          pitagorica(800, 600, 1.83) > 0.5)
x <- ajustar_exponente(d); stopifnot(x > 1.5, x < 2.2)
# Emparejamiento de temporadas consecutivas.
p <- emparejar_siguiente(d)
stopifnot(nrow(p) == 30 * 25)
i <- p$franquicia == p$franquicia[1] & p$anio == 2000
stopifnot(p$pct_sig[i] == d$pct[d$franquicia == p$franquicia[1] & d$anio == 2001])
cat("Todas las pruebas pasaron.\n")
