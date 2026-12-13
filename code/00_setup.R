library(tidyverse)
library(ggrepel)
library(patchwork)
library(svglite)

base_url <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/"
wdi <- read_csv(paste0(base_url, "wdi_multi.csv"), show_col_types = FALSE)
mpd <- read_csv(paste0(base_url, "mpd2023.csv"),   show_col_types = FALSE)

my_iso <- c("MUS", "ALB", "OMN", "COL", "LBN", "PAK")
focus  <- "MUS"
my_names <- c(MUS = "Mauritius", ALB = "Albania", OMN = "Oman",
              COL = "Colombia",  LBN = "Lebanon", PAK = "Pakistan")
cols <- c(MUS = "#D55E00", ALB = "#0072B2", OMN = "#009E73",
          COL = "#CC79A7", LBN = "#E69F00", PAK = "#222222")

theme_set(theme_minimal(base_size = 12))
dir.create("figures", showWarnings = FALSE)

inds <- c("gdppc_ppp", "life_exp", "u5mr", "ter_gross",
          "internet", "lfp_female", "fertility", "urban")

cs <- wdi %>%
  filter(year >= 2019, year <= 2024) %>%
  select(iso3, year, all_of(inds)) %>%
  pivot_longer(all_of(inds), names_to = "ind", values_to = "val") %>%
  drop_na(val) %>%
  group_by(iso3, ind) %>%
  slice_max(year, n = 1) %>%
  ungroup() %>%
  select(iso3, ind, val) %>%
  pivot_wider(names_from = ind, values_from = val) %>%
  drop_na()
stopifnot(nrow(cs) == 137)

score <- function(x, lo, hi) pmin(pmax((x - lo) / (hi - lo), 0), 1)

S <- cs %>%
  transmute(iso3,
            s_gdp  = score(log(gdppc_ppp), log(100), log(75000)),
            s_life = score(life_exp, 20, 85),
            s_u5   = score(u5mr, 200, 0),
            s_ter  = score(ter_gross, 0, 100),
            s_int  = score(internet, 0, 100),
            s_lfp  = score(lfp_female, 0, 100))

pan <- mpd %>%
  filter(year >= 1950, year <= 2022, !is.na(gdppc)) %>%
  group_by(countrycode) %>%
  filter(n() == 73) %>%
  ungroup() %>%
  filter(!countrycode %in% c("RUS", "SUN", "CSK", "YUG"))
stopifnot(n_distinct(pan$countrycode) == 141)