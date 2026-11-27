# Tabla de equipos de la base de béisbol de Sean Lahman, tomada del paquete de R
# "Lahman" en una versión fija. El repositorio no incluye los datos.
VERSION_DATOS <- "af8aee24bf14e8f7d51f4aa7779bb04a6695afc6"

descargar_datos <- function(carpeta = "datos") {
  dir.create(carpeta, showWarnings = FALSE)
  destino <- file.path(carpeta, "Teams.RData")
  if (file.exists(destino)) return(invisible(destino))
  url <- sprintf("https://raw.githubusercontent.com/cdalzell/Lahman/%s/data/Teams.RData",
                 VERSION_DATOS)
  temporal <- paste0(destino, ".parcial")
  download.file(url, temporal, mode = "wb", quiet = TRUE)
  file.rename(temporal, destino)
}

# Temporadas de las ligas Americana y Nacional desde 2000.
leer_equipos <- function(carpeta = "datos") {
  e <- new.env()
  load(file.path(carpeta, "Teams.RData"), envir = e)
  t <- as.data.frame(e$Teams)
  t <- t[t$yearID >= 2000 & t$lgID %in% c("AL", "NL"), ]
  # sencillos, dobles, triples y jonrones -> bases totales
  sencillos <- t$H - t$X2B - t$X3B - t$HR
  bases <- sencillos + 2 * t$X2B + 3 * t$X3B + 4 * t$HR
  innings <- t$IPouts / 3
  data.frame(
    anio = t$yearID, franquicia = as.character(t$franchID), equipo = t$name,
    juegos = t$G, victorias = t$W, derrotas = t$L,
    pct = t$W / (t$W + t$L), carreras = t$R, permitidas = t$RA,
    carreras_juego = t$R / t$G, permitidas_juego = t$RA / t$G,
    promedio = t$H / t$AB,
    obp = (t$H + t$BB + t$HBP) / (t$AB + t$BB + t$HBP + t$SF),
    slg = bases / t$AB,
    efectividad = t$ERA,
    whip = (t$BBA + t$HA) / innings,
    # FIP sin la constante de liga y sin golpeados (la tabla no los trae para el pitcheo)
    fip_base = (13 * t$HRA + 3 * t$BBA - 2 * t$SOA) / innings)
}
