source("code/00_setup.R")

# HP filter by hand: tau = (I + lambda * D'D)^(-1) y
hp_filter <- function(y, lambda = 100) {
  n <- length(y)
  D <- diff(diag(n), differences = 2)
  as.numeric(solve(diag(n) + lambda * t(D) %*% D, y))
}

base_year <- 1950      # YOUR CHOICE: change it and be ready to defend it

f <- pan %>%
  filter(countrycode == focus) %>%
  arrange(year) %>%
  transmute(year, y = gdppc, ly = log(gdppc)) %>%
  mutate(idx = 100 * y / y[year == base_year],
         ma5 = as.numeric(stats::filter(ly, rep(1/5, 5), sides = 2)),
         hp  = hp_filter(ly, 100))

# numbers to REPORT
growth <- 100 * (log(f$y[f$year == 2022]) - log(f$y[f$year == 1950])) / 72
cat("Base year:", base_year, "\n")
cat("Average annual growth 1950-2022 (%):", sprintf("%.2f", growth), "\n")

# numbers to help you WRITE part (iii)
print(f %>% filter(year >= 2015) %>% select(year, ly, ma5, hp))

# Figure 3
pa <- ggplot(f, aes(year, y)) + geom_line(colour = cols[focus], linewidth = 1) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "(a) Level, linear axis", x = NULL, y = "GDP per capita")
pb <- ggplot(f, aes(year, y)) + geom_line(colour = cols[focus], linewidth = 1) +
  scale_y_log10(labels = scales::comma) +
  labs(title = "(b) Level, log axis", x = NULL, y = "GDP per capita (log scale)")
pc <- ggplot(f, aes(year, idx)) + geom_hline(yintercept = 100, linetype = "dotted") +
  geom_line(colour = cols[focus], linewidth = 1) +
  labs(title = paste0("(c) Index, ", base_year, " = 100"), x = NULL, y = "Index")
pd <- ggplot(f, aes(year)) +
  geom_line(aes(y = ly, colour = "log GDP pc"), linewidth = 0.6) +
  geom_line(aes(y = ma5, colour = "Centered 5-yr MA"), linewidth = 1) +
  geom_line(aes(y = hp,  colour = "HP trend (lambda = 100)"), linewidth = 1) +
  scale_colour_manual(values = c("log GDP pc" = "grey60",
                                 "Centered 5-yr MA" = "#0072B2",
                                 "HP trend (lambda = 100)" = "#D55E00"), name = NULL) +
  labs(title = "(d) Log GDP pc with MA and HP trend", x = NULL, y = "ln(GDP per capita)") +
  theme(legend.position = "bottom")

fig3 <- (pa | pb) / (pc | pd) +
  plot_annotation(title = "Mauritius: GDP per capita, 1950-2022 (four views)")
ggsave("figures/fig3_four_views.svg", fig3, width = 11, height = 8)