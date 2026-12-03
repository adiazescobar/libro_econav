# Sesion 7. Que hace la asignacion aleatoria. Lee F7_azar.csv (lo exporta F7_azar.do) y reproduce sus cifras.
# vocab: vocabulario previo (nadie lo mide). y0, y1: aciertos sin y con la lista (en la simulacion se ven los dos).
d <- read.csv("F7_azar.csv")
ate <- mean(d$y1 - d$y0)
cat(sprintf("ATE = %.3f\n", ate))
for (e in c("elige", "azar")) {
  D <- d[[paste0("d_", e)]]
  y <- D * d$y1 + (1 - D) * d$y0
  cat(sprintf("\n== Escenario: %s ==\n", e))
  print(aggregate(cbind(vocab, y0) ~ D, data = data.frame(D, vocab = d$vocab, y0 = d$y0), FUN = mean))
  cat(sprintf("Con-sin = %.3f   ATE = %.3f\n", mean(y[D == 1]) - mean(y[D == 0]), ate))
  cat(sprintf("Sesgo de seleccion = %.3f\n", mean(d$y0[D == 1]) - mean(d$y0[D == 0])))
  cat(sprintf("Cov(D, vocab) = %.3f\n", cov(D, d$vocab)))
}
# Densidades del vocabulario previo en cada escenario
par(mfrow = c(1, 2))
for (e in c("elige", "azar")) {
  D <- d[[paste0("d_", e)]]
  plot(density(d$vocab[D == 0]), col = "navy", lwd = 2, main = e, xlab = "Vocabulario previo", ylim = c(0, .65))
  lines(density(d$vocab[D == 1]), col = "darkorange", lwd = 2)
}
