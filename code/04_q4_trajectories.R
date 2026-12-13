source("code/00_setup.R")

mine <- pan %>%
  filter(countrycode %in% my_iso) %>%
  mutate(country = my_names[countrycode])

# Figure 4a
ends <- mine %>% filter(year == 2022)
fig4a <- ggplot() +
  geom_line(data = pan, aes(year, gdppc, group = countrycode),
            colour = "grey82", linewidth = 0.3) +
  geom_line(data = mine, aes(year, gdppc, group = countrycode, colour = countrycode),
            linewidth = 1) +
  geom_text_repel(data = ends, aes(year, gdppc, label = country, colour = countrycode),
                  hjust = 0, nudge_x = 1, direction = "y", xlim = c(2023, 2045),
                  segment.color = NA, size = 3.5) +
  scale_y_log10(labels = scales::comma) +
  scale_x_continuous(limits = c(1950, 2045), breaks = seq(1950, 2020, 10)) +
  scale_colour_manual(values = cols, guide = "none") +
  labs(title = "GDP per capita, 141 countries, 1950-2022 (log axis)",
       x = NULL, y = "GDP per capita (log scale)")
ggsave("figures/fig4a_spaghetti.svg", fig4a, width = 10, height = 6)

# Figure 4b: event time
dbl <- mine %>%
  group_by(countrycode) %>%
  summarise(y1950 = gdppc[year == 1950],
            dyear = min(year[gdppc >= 2 * y1950]), .groups = "drop")
print(dbl)    # doubling years to REPORT (focus = MUS)
stopifnot(all(is.finite(dbl$dyear)))

ev <- mine %>%
  left_join(dbl, by = "countrycode") %>%
  group_by(countrycode) %>%
  mutate(t = year - dyear, idx = 100 * gdppc / gdppc[t == 0]) %>%
  ungroup() %>%
  filter(t >= -10, t <= 25)

fig4b <- ggplot(ev, aes(t, idx, colour = countrycode, group = countrycode)) +
  geom_hline(yintercept = 100, linetype = "dotted") +
  geom_vline(xintercept = 0, linetype = "dotted") +
  geom_line(linewidth = 1) +
  geom_text_repel(data = ev %>% group_by(countrycode) %>% slice_max(t, n = 1),
                  aes(label = country), hjust = 0, nudge_x = 1, direction = "y",
                  segment.color = NA, size = 3.5, xlim = c(26, 40)) +
  scale_y_log10() +
  scale_x_continuous(limits = c(-10, 40), breaks = seq(-10, 25, 5)) +
  scale_colour_manual(values = cols, guide = "none") +
  labs(title = "Event time: GDP per capita index (100 = doubling year)",
       x = "Years since doubling year (t = 0)", y = "Index (log scale)")
ggsave("figures/fig4b_event_time.svg", fig4b, width = 10, height = 6)

# Figure 4c: sigma convergence
sig <- bind_rows(
  pan  %>% group_by(year) %>% summarise(sd_log = sd(log(gdppc)), .groups = "drop") %>%
    mutate(group = "All 141 countries"),
  mine %>% group_by(year) %>% summarise(sd_log = sd(log(gdppc)), .groups = "drop") %>%
    mutate(group = "My six countries"))

print(sig %>% filter(year %in% c(1950, 2022)) %>% mutate(sd_log = sprintf("%.2f", sd_log)))

fig4c <- ggplot(sig, aes(year, sd_log, colour = group)) +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = c("All 141 countries" = "grey40", "My six countries" = "#D55E00"),
                      name = NULL) +
  labs(title = "Sigma convergence: dispersion of log GDP per capita",
       x = NULL, y = "Std. deviation of ln(GDP per capita)") +
  theme(legend.position = "bottom")
ggsave("figures/fig4c_sigma.svg", fig4c, width = 9, height = 5)