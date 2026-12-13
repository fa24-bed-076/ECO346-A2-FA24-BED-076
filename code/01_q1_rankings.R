source("code/00_setup.R")

five <- c("s_gdp", "s_life", "s_u5", "s_ter", "s_int")

S <- S %>%
  rowwise() %>%
  mutate(I1 = mean(c_across(all_of(five))),
         I2 = exp(mean(log(c_across(all_of(five))))),
         I3 = mean(c_across(c(all_of(five), "s_lfp")))) %>%
  ungroup() %>%
  mutate(across(c(I1, I2, I3), ~ rank(-.x, ties.method = "min"),
                .names = "r_{.col}"))

# numbers to REPORT
print(S %>% filter(iso3 == focus) %>% select(iso3, r_I1, r_I2, r_I3))

# numbers to help you WRITE
print(S %>% filter(iso3 %in% my_iso) %>% select(iso3, I1, I2, I3, r_I1, r_I2, r_I3))
cat("Mean |rank change|, my six countries:\n")
print(S %>% filter(iso3 %in% my_iso) %>%
        summarise(I1_to_I2 = mean(abs(r_I1 - r_I2)), I1_to_I3 = mean(abs(r_I1 - r_I3))))
cat("Mean |rank change|, all 137 countries:\n")
print(S %>% summarise(I1_to_I2 = mean(abs(r_I1 - r_I2)), I1_to_I3 = mean(abs(r_I1 - r_I3))))
cat("Countries whose geometric mean is 0:", sum(S$I2 == 0), "\n")

# Figure 1
long <- S %>%
  filter(iso3 %in% my_iso) %>%
  select(iso3, r_I1, r_I2, r_I3) %>%
  pivot_longer(-iso3, names_to = "index", values_to = "rank") %>%
  mutate(index   = recode(index, r_I1 = "I1", r_I2 = "I2", r_I3 = "I3"),
         country = my_names[iso3],
         lab     = paste0(country, " (", rank, ")"))

fig1 <- ggplot(long, aes(index, rank, group = iso3, colour = iso3)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  geom_text_repel(data = filter(long, index == "I1"), aes(label = lab),
                  nudge_x = -0.25, hjust = 1, direction = "y",
                  segment.color = NA, size = 3.5) +
  geom_text_repel(data = filter(long, index == "I3"), aes(label = lab),
                  nudge_x = 0.25, hjust = 0, direction = "y",
                  segment.color = NA, size = 3.5) +
  scale_y_reverse() +
  scale_x_discrete(expand = expansion(add = c(1.1, 1.1))) +
  scale_colour_manual(values = cols, guide = "none") +
  labs(title = "World rank of six countries under three indices (1 = best of 137)",
       subtitle = "I1 arithmetic mean of 5 scores | I2 geometric mean of 5 | I3 arithmetic mean of 6",
       x = NULL, y = "World rank") +
  theme(panel.grid.minor = element_blank())

ggsave("figures/fig1_slopegraph.svg", fig1, width = 9, height = 6)