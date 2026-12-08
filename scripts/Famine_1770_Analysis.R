library(ncdf4)
library(maps)
library(fields)

# With the README workflow, the working directory is inputs/.
output_dir <- if (basename(getwd()) == "inputs") file.path("..", "results") else "results"
if (!capabilities("cairo")) stop("Use an R build with Cairo support for SVG export.", call. = FALSE)

save_svg <- function(filename, width, height, draw) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  svg(file.path(output_dir, filename), width = width, height = height, bg = "white")
  on.exit(dev.off(), add = TRUE)
  draw()
}

####### SETUP (für beide Figures)
prec <- nc_open("ModE-RA_ensmean_totprec_abs_1420-2009.nc")
slp <- nc_open("ModE-RA_ensmean_slp_abs_1420-2009.nc")
temp <- nc_open("ModE-RA_ensmean_temp2_abs_1420-2009.nc")

time <- prec$dim[[1]]$vals
lon <- prec$dim[[2]]$vals
lat <- prec$dim[[3]]$vals

# lon, lat, Jahr, Monat
umformen <- function(f, var) {
  a <- array(ncvar_get(f, var), dim = c(length(lon), length(lat), 12, length(time)/12))
  aperm(a, c(1, 2, 4, 3))
}
prec3 <- umformen(prec, "totprec")
slp3 <- umformen(slp, "slp")
temp3 <- umformen(temp, "temp2")

yr.ja <- 1421:2008
selyrs <- which(yr.ja == 1771)
selyrs2 <- which(yr.ja %in% 1750:1800 & !(yr.ja %in% 1768:1772))

lon2 <- ifelse(lon > 180, lon - 360, lon)
i <- order(lon2)
j <- order(lat)
lon2 <- lon2[i]
lat2 <- lat[j]

regionen <- list(
  "Swiss Plateau" = list(lon = c(6.5, 9.7), lat = c(46.4, 47.8)),
  "Czech Lands"   = list(lon = c(12, 19),   lat = c(48, 51.5))
)

####### FIGURE 1
gebiet <- function(arr, r) {
  rx <- lon2 >= r$lon[1] & lon2 <= r$lon[2]
  ry <- lat2 >= r$lat[1] & lat2 <= r$lat[2]
  w <- outer(rep(1, sum(rx)), cos(lat2[ry] * pi / 180))
  apply(arr[i[rx], j[ry], , , drop = FALSE], c(3, 4), weighted.mean, w = w)
}

ev <- match(1769:1772, yr.ja)
herbst <- matrix(NA, 2, 4, dimnames = list(names(regionen), 1769:1772))
fruehling <- sommer <- herbst

for (name in names(regionen)) {
  P <- gebiet(prec3, regionen[[name]]) * 86400    # mm/Tag
  TT <- gebiet(temp3, regionen[[name]])
  
  h <- 30 * P[, 9] + 31 * P[, 10]
  f <- (31 * TT[, 3] + 30 * TT[, 4]) / 61
  s <- 31 * P[, 7] + 31 * P[, 8]
  
  herbst[name, ] <- 100 * (h[ev - 1] / mean(h[selyrs2]) - 1)
  fruehling[name, ] <- f[ev] - mean(f[selyrs2])
  sommer[name, ] <- 100 * (s[ev] / mean(s[selyrs2]) - 1)
  
  # Werte fürs Poster (Juli, August 1771)
  for (m in 7:8) {
    ref <- mean(P[selyrs2, m]) * 31
    anom <- P[selyrs, m] * 31 - ref
    cat(month.name[m], "1771,", name, ":", round(anom), "mm,",
        round(100 * anom / ref), "%\n")
  }
}

blau <- "#153F58"
braun <- "#95501C"
ylim_p <- range(herbst, sommer, 0) * 1.3

save_svg("Figure_1_crop_windows.svg", width = 15, height = 4.2, draw = function() {
  par(mfrow = c(1, 3), mar = c(3, 4, 3, 1))
  barplot(herbst, beside = TRUE, col = c(blau, "white"), border = c(blau, braun),
          ylim = ylim_p, las = 1, main = "Autumn precipitation\nprevious Sep-Oct (%)")
  abline(h = 0)
  legend("topleft", names(regionen), pch = c(16, 0), col = c(blau, braun), bty = "n")

  matplot(1769:1772, t(fruehling), type = "b", pch = c(16, 0), lty = c(1, 2),
          lwd = 2, col = c(blau, braun), xaxt = "n", xlab = "", ylab = "", las = 1,
          main = "Spring temperature\nMar-Apr (°C)")
  axis(1, at = 1769:1772)
  abline(h = 0)

  barplot(sommer, beside = TRUE, col = c(blau, "white"), border = c(blau, braun),
          ylim = ylim_p, las = 1, main = "Summer precipitation\nJul-Aug (%)")
  abline(h = 0)
  par(mfrow = c(1, 1))
})

for (name in names(regionen)) {
  P <- gebiet(prec3, regionen[[name]]) * 86400
  s <- 31 * (P[, 7] + P[, 8])          # Juli + August in mm
  ref <- mean(s[selyrs2])
  anom <- s[ev] - ref
  
  cat(paste0("JA ", 1769:1772, ", ", name, ": ",
             round(anom), " mm, ", round(100 * anom / ref), " %"), sep = "\n")
}

####### FIGURE 2
x <- lon2 >= -27.5 & lon2 <= 32.5
y <- lat2 >= 35 & lat2 <= 65
farben <- colorRampPalette(c("#8c510a", "#d8b365", "#f5f5f5", "#5ab4ac", "#01665e"))(100)

anomalie <- function(m) {
  referenz <- apply(prec3[, , selyrs2, m], c(1, 2), mean)
  ((prec3[, , selyrs, m] - referenz) * 86400 * 31)[i, j]
}
grenze <- max(abs(anomalie(7)[x, y]), abs(anomalie(8)[x, y]))

save_svg("Figure_2_weather_1771.svg", width = 10.6, height = 6, draw = function() {
  altes_par <- par(mfrow = c(1, 2), oma = c(5, 0, 0, 0), mar = c(5, 4, 4, 2))
  for (m in 7:8) {
    image(lon2, lat2, pmax(pmin(anomalie(m), grenze), -grenze),
          col = farben, zlim = c(-grenze, grenze),
          xlim = c(-27.5, 32.5), ylim = c(35, 65), xlab = "lon", ylab = "lat",
          main = paste(month.name[m], "1771 (mm/month)"))
    contour(lon2[x], lat2[y], (slp3[, , selyrs, m][i, j] / 100)[x, y],
            levels = seq(950, 1050, by = 5), add = TRUE)
    map("world", add = TRUE, col = "grey30")
  }

  par(mfrow = c(1, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), new = TRUE)
  image.plot(legend.only = TRUE, zlim = c(-grenze, grenze), col = farben,
             horizontal = TRUE, smallplot = c(0.2, 0.8, 0.08, 0.11),
             legend.args = list(text = "Precipitation Anomaly (mm/month)",
                                side = 3, line = 0.3))
  par(altes_par)
})

message("SVG figures saved to ", normalizePath(output_dir, winslash = "/"))
