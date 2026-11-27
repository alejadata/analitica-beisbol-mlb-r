source("R/datos.R"); source("R/modelo.R")
descargar_datos()
d <- leer_equipos()
d <- d[d$anio >= 2016 & d$anio != 2020, ]
dir.create("salidas", showWarnings = FALSE)
d$ops <- d$obp + d$slg
# Correlaciones dentro de cada año, para que los cambios de ambiente no las inflen.
centrar <- function(v) v - ave(v, d$anio)
bateo <- data.frame(metrica = c("Promedio de bateo", "OBP", "SLG", "OPS"),
  correlacion_con_carreras = vapply(list(d$promedio, d$obp, d$slg, d$ops),
    function(m) cor(centrar(m), centrar(d$carreras_juego)), 0))
write.csv(bateo, "salidas/bateo.csv", row.names = FALSE)
print(bateo, digits = 3, row.names = FALSE)

pares <- emparejar_siguiente(d)
z <- function(v, anio) v - ave(v, anio)
pitcheo <- data.frame(metrica = c("Efectividad (ERA)", "WHIP", "FIP base"),
  mismo_anio = vapply(list(d$efectividad, d$whip, d$fip_base),
    function(m) cor(centrar(m), centrar(d$permitidas_juego)), 0),
  anio_siguiente = vapply(list(pares$efectividad, pares$whip, pares$fip_base),
    function(m) cor(z(m, pares$anio), z(pares$permitidas_juego_sig, pares$anio)), 0))
write.csv(pitcheo, "salidas/pitcheo.csv", row.names = FALSE)
cat("\nCorrelación con carreras permitidas por juego:\n")
print(pitcheo, digits = 3, row.names = FALSE)
