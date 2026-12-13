source("code/00_setup.R")

# Figure 2a
X <- cs %>% mutate(gdppc_ppp = log(gdppc_ppp)) %>% select(all_of(inds))
R <- cor(X, method = "spearman")

ord <- hclust(as.dist(1 - R), method = "average")$order
lv  <- colnames(R)[ord]

hm <- as.data.frame(as.table(R)) %>%
  rename(row = Var1, col = Var2, rho = Freq) %>%
  mutate(row = factor(row, levels = rev(lv)), col = factor(col, levels = lv))

fig2a <- ggplot(hm, aes(col, row, fill = rho)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = sprintf("%.2f", rho)), size = 3) +
  scale_fill_gradient2(low = "#B2182B", mid = "white", high = "#2166AC",
                       midpoint = 0, limits = c(-1, 1), name = "Spearman rho") +
  coord_fixed() +
  labs(title = "Rank correlations among eight indicators, 137 countries",
       subtitle = "GDP per capita in logs; rows/columns reordered by hierarchical clustering",
       x = NULL, y = NULL) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), panel.grid = element_blank())
ggsave("figures/fig2a_heatmap.svg", fig2a, width = 8, height = 7)

# which indicator is least correlated with the others?
avg_abs <- (rowSums(abs(R)) - 1) / (ncol(R) - 1)
print(sort(round(avg_abs, 3)))
print(round(R, 2))

# Figure 2b: small multiples
lab_s <- c(s_gdp = "GDP pc (log)", s_life = "Life exp.", s_u5 = "Under-5 mort. (rev.)",
           s_ter = "Tertiary enr.", s_int = "Internet", s_lfp = "Women LFP")

prof <- S %>%
  filter(iso3 %in% my_iso) %>%
  pivot_longer(-iso3, names_to = "indicator", values_to = "score") %>%
  mutate(indicator = factor(unname(lab_s[indicator]), levels = lab_s),
         country   = factor(my_names[iso3], levels = my_names))

world_med <- S %>% select(-iso3) %>% summarise(across(everything(), median)) %>%
  pivot_longer(everything(), names_to = "indicator", values_to = "median") %>%
  mutate(indicator = factor(unname(lab_s[indicator]), levels = lab_s))

fig2b <- ggplot(prof, aes(indicator, score, group = iso3, colour = iso3)) +
  geom_line(data = world_med, aes(indicator, median, group = 1),
            inherit.aes = FALSE, colour = "grey55", linetype = "dashed") +
  geom_line(linewidth = 1) + geom_point(size = 2) +
  facet_wrap(~ country, ncol = 3) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_y_continuous(limits = c(0, 1)) +
  labs(title = "Goalpost-score profiles (dashed = world median of 137 countries)",
       x = NULL, y = "Score (0-1)") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("figures/fig2b_profiles.svg", fig2b, width = 10, height = 6)

print(prof %>% select(country, indicator, score) %>%
        pivot_wider(names_from = indicator, values_from = score) %>%
        mutate(across(where(is.numeric), ~ round(.x, 2))))