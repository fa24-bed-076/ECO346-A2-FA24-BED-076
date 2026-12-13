# ECO346 Assignment 2 (Fall 2026), Section B

**Name:** Uswah Zahid  
**Registration number:** FA24-BED-076  
**Language:** R  
**Focus country:** Mauritius (MUS)  
**Other countries:** Albania, Oman, Colombia, Lebanon, plus Pakistan (benchmark)

## How to reproduce
Run the scripts in `code/` from the project root, in the order 01 to 04. `00_setup.R` is loaded automatically by each of them and reads the data directly from the course repository.

## Question 1: Ranking the world three ways

![Figure 1: slopegraph of world ranks](figures/fig1_slopegraph.svg)

**World ranks of Mauritius (focus country):** I1 = 85, I2 = 83, I3 = 80

Changing the indicators had a greater effect on the countries' rankings than changing the formula. For my six countries, moving from I1 to I2 changed the average rank by only 2.5 places, while moving from I1 to I3 caused an average change of 7.5 places. Oman dropped from 60th to 74th and Pakistan from 116th to 128th. The five original indicators are strongly correlated (around 0.7 to 0.9), so countries have similar scores across them, and arithmetic and geometric means produce almost the same rankings. Women's labour force participation, however, has very little correlation with the other indicators, so adding it brings new information and pulls down countries where it is low, such as Oman and Pakistan. One limitation is that rankings show positions, not actual differences: Lebanon (79th) and Mauritius (85th) have very close index values.

## Question 2: How the indicators move together

![Figure 2a: Spearman correlation heatmap](figures/fig2a_heatmap.svg)

![Figure 2b: country profiles](figures/fig2b_profiles.svg)

**Least-correlated indicator:** lfp_female (women's labour force participation)

(i) Women's labour force participation has the lowest correlation with all the other indicators, with rank correlations no larger than 0.13 in absolute value. This means it measures something different from the other indicators. Adding it to the index can lower a country's overall ranking even if it performs well in the remaining five indicators.

(ii) Oman is an interesting example. Its income and internet use scores are quite high (around 0.9 and 0.95), but its tertiary enrolment score is only about 0.4, which is below the world median. Women's labour force participation is also low at around 0.3.

(iii) I used small multiples because they make it easier to compare each country's indicators with the world median. However, directly comparing different countries becomes slightly difficult.

## Question 3: One country, four views

![Figure 3: Mauritius, four views of GDP per capita](figures/fig3_four_views.svg)

**Base year:** 1950  
**Average annual growth rate of GDP per capita, 1950-2022:** 2.30% per year

(i) Panel (b), which uses a log scale, shows the growth pattern more accurately. On a log scale, constant growth appears as a straight line, and equal vertical distances represent equal percentage changes. In comparison, the linear scale in panel (a) makes steady growth look faster over time because the same growth rate is applied to an increasing value. Mauritius had an average annual growth rate of approximately 2.30%.

(ii) I selected 1950 as the base year because it is the starting year of the data, which makes it easy to see how much the economy has grown since then. In panel (c), the index reaches around 524, meaning GDP per capita is about five times its original level. Another base year would not change the overall pattern, but it would change the index values and how large later growth or dips look to a reader. For example, a base year at a peak would make later growth look smaller. This matters most when several countries are compared on one chart.

(iii) The centred 5-year moving average ends in 2020 because it requires two years of data on both sides. The HP trend covers 2022, but its estimates near the end of the data are less reliable.

## Question 4: Your countries among the world's trajectories

![Figure 4a: all 141 countries](figures/fig4a_spaghetti.svg)

![Figure 4b: event time around the doubling year](figures/fig4b_event_time.svg)

![Figure 4c: sigma convergence](figures/fig4c_sigma.svg)

**Doubling year of Mauritius:** 1979  
**Standard deviation of log GDP per capita, my six countries:** 1950 = 0.66, 2022 = 0.72

(i) Neither group showed continuous convergence. For my six selected countries, the standard deviation of log GDP per capita decreased to around 0.5 in 1980 but increased afterwards, ending at 0.72 in 2022 compared with 0.66 in 1950. For all 141 countries, it rose from 0.94 to 1.27, showing even greater divergence across the world.

(ii) Figure 4b compares countries according to their development stage rather than the same calendar year. It shows that Lebanon doubled its 1950 income by 1972, but four years later its income fell to around 30% of its doubling-year level. This means the increase was temporary. Oman, on the other hand, experienced a sharp rise after its doubling year in 1967. These changes are less noticeable in Figure 4a because it uses calendar years.

(iii) One limitation is that the sample contains only six countries. Events such as Lebanon's war and Oman's oil growth can strongly affect the results. Also, these countries were assigned rather than randomly sampled, so the findings cannot represent the whole world.
