# Analítica de béisbol en R: expectativa pitagórica en la MLB

Las carreras anotadas y permitidas de un equipo dicen mucho sobre cuánto debió ganar. Este proyecto prueba esa idea con las Grandes Ligas y compara métricas de bateo y pitcheo.

## ¿Qué fórmula se equivoca menos?

`pct esperado = R^x / (R^x + RA^x)`, donde R son las carreras anotadas y RA las permitidas. Los parámetros se ajustaron con 2000-2015 y se evaluaron en 2016-2025, sin la temporada corta de 2020.

| Fórmula | Error en porcentaje (RMSE) | Error en victorias por 162 juegos |
|---|---|---|
| Exponente 2 | 0,0276 | 4,47 |
| Exponente 1,83 | 0,0256 | 4,16 |
| Exponente ajustado | 0,0260 | 4,22 |
| Pythagenpat | 0,0258 | 4,19 |

El exponente ajustado fue 1,878 y el parámetro de Pythagenpat 0,286. En las temporadas de prueba el menor error fue el de **exponente 1,83**; las diferencias entre las tres mejores son de centésimas de victoria.

## ¿Qué anticipa mejor la temporada siguiente?

| Dato de este año | Pares de temporadas | Correlación con el porcentaje del año siguiente |
|---|---|---|
| Porcentaje de victorias del año | 210 | 0,582 |
| Expectativa pitagórica del año | 210 | 0,629 |

## Victorias reales frente a esperadas en 2025

![Diferencia entre victorias reales y esperadas](salidas/diferencia_2025.png)

Cleveland Guardians ganó 7,7 partidos más de lo esperado por sus carreras; Chicago White Sox, 10,6 menos.

## Bateo: ¿qué se relaciona más con anotar?

| Métrica | Correlación con carreras por juego |
|---|---|
| Promedio de bateo | 0,735 |
| OBP | 0,887 |
| SLG | 0,918 |
| OPS | 0,950 |

## Pitcheo: describir y anticipar

| Métrica | Carreras permitidas, mismo año | Carreras permitidas, año siguiente |
|---|---|---|
| Efectividad (ERA) | 0,988 | 0,603 |
| WHIP | 0,936 | 0,602 |
| FIP base | 0,877 | 0,553 |

Las correlaciones usan valores centrados por temporada. La efectividad se parece mucho a las carreras permitidas del mismo año porque se calcula a partir de las carreras limpias. A nivel de equipo y con esta versión simplificada, el FIP no anticipó el año siguiente mejor que la efectividad.

## Cómo ejecutarlo

Necesitas R 4.2 o posterior, sin paquetes adicionales. Desde la carpeta del repositorio:

```bash
Rscript tests/pruebas.R
Rscript scripts/01_pitagorica.R
Rscript scripts/02_bateo_pitcheo.R
```

## Datos

Tabla de equipos de la base de béisbol de Sean Lahman ([sitio de SABR](https://sabr.org/lahman-database/)), tomada del paquete de R [Lahman](https://github.com/cdalzell/Lahman) en una versión fija. El repositorio no la incluye: se descarga al ejecutar.

## Limitaciones

- Análisis por equipo y temporada; no entra al nivel de jugador ni de partido.
- El «FIP base» omite la constante de liga y los bateadores golpeados.
- La comparación entre temporadas es descriptiva: la correlación no prueba causa.

## Autoría

Proyecto de Alejandra González, analista de datos y estadística. Más sobre mi trabajo: [alejadata.pro](https://alejadata.pro/).

## Más analítica deportiva

- [Fútbol: modelo de goles Dixon-Coles](https://github.com/alejadata/analitica-futbol-r)
- [Modelo de pronósticos y medición de aciertos](https://github.com/alejadata/pronosticos-y-aciertos-r)
- [NBA: rating Elo y descanso](https://github.com/alejadata/analitica-nba-r)
