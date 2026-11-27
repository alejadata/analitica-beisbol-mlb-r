source("R/datos.R"); source("R/modelo.R")
descargar_datos()
d <- leer_equipos()
dir.create("salidas", showWarnings = FALSE)
# Se ajusta con 2000-2015 y se evalúa con 2016-2025.
# 2020 (60 juegos) se deja fuera de la comparación.
entrena <- d[d$anio <= 2015, ]
prueba <- d[d$anio >= 2016 & d$anio != 2020, ]
x <- ajustar_exponente(entrena); z <- ajustar_pat(entrena)
cat(sprintf("Exponente ajustado: %.3f | Pythagenpat z: %.3f\n", x, z))
estimaciones <- list(
  "Exponente 2" = pitagorica(prueba$carreras, prueba$permitidas, 2),
  "Exponente 1,83" = pitagorica(prueba$carreras, prueba$permitidas, 1.83),
  "Exponente ajustado" = pitagorica(prueba$carreras, prueba$permitidas, x),
  "Pythagenpat" = pitagorica(prueba$carreras, prueba$permitidas,
                  exponente_pat(prueba$carreras, prueba$permitidas, prueba$juegos, z)))
tabla <- data.frame(formula = names(estimaciones),
  error_pct = vapply(estimaciones, rmse, 0, b = prueba$pct),
  error_victorias_162 = 162 * vapply(estimaciones, rmse, 0, b = prueba$pct), row.names = NULL)
write.csv(tabla, "salidas/error_formulas.csv", row.names = FALSE)
write.csv(data.frame(exponente = x, z = z), "salidas/parametros.csv", row.names = FALSE)
print(tabla, digits = 4, row.names = FALSE)

# ¿Qué anticipa mejor la temporada siguiente: el récord o las carreras?
pares <- emparejar_siguiente(d[d$anio >= 2016 & d$anio != 2020, ])
esperado <- pitagorica(pares$carreras, pares$permitidas, x)
persistencia <- data.frame(
  predictor = c("Porcentaje de victorias del año", "Expectativa pitagórica del año"),
  pares = nrow(pares),
  correlacion = c(cor(pares$pct, pares$pct_sig), cor(esperado, pares$pct_sig)),
  # error de una regresión simple, ajustada sobre los mismos pares (descriptivo)
  error_regresion = c(sqrt(mean(resid(lm(pares$pct_sig ~ pares$pct))^2)),
                      sqrt(mean(resid(lm(pares$pct_sig ~ esperado))^2))))
write.csv(persistencia, "salidas/persistencia.csv", row.names = FALSE)
print(persistencia, digits = 4, row.names = FALSE)

# Diferencia entre victorias reales y esperadas en 2025.
u <- d[d$anio == 2025, ]
u$esperadas <- pitagorica(u$carreras, u$permitidas, x) * (u$victorias + u$derrotas)
u$diferencia <- u$victorias - u$esperadas
u <- u[order(-u$diferencia), c("equipo", "victorias", "derrotas", "carreras", "permitidas",
                                "esperadas", "diferencia")]
u$esperadas <- round(u$esperadas, 1); u$diferencia <- round(u$diferencia, 1)
write.csv(u, "salidas/victorias_vs_esperadas_2025.csv", row.names = FALSE)
png("salidas/diferencia_2025.png", width = 1300, height = 1300, res = 150)
par(mar = c(4.5, 12, 2.5, 1))
o <- rev(seq_len(nrow(u)))
barplot(u$diferencia[o], names.arg = u$equipo[o], horiz = TRUE, las = 1, cex.names = 0.7,
        col = ifelse(u$diferencia[o] >= 0, "#0072B2", "#D55E00"), border = NA,
        main = "MLB 2025: victorias reales menos esperadas", xlab = "Victorias")
invisible(dev.off())
print(rbind(head(u, 5), tail(u, 5)), row.names = FALSE)
