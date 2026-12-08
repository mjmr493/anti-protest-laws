# prep_article_data.R
# Builds article_data.rds for index.qmd.
#
# It runs the data chunks of scripts/interactive_visualization.Rmd (setup through
# data-join), so every number in the article matches the interactive map exactly.
# Run it from the article/ folder whenever the data or the Rmd's data steps change:
#   Rscript prep_article_data.R
#
# The raw data (data/, about 2.5 GB) stays out of the article. Only the small
# summary file article_data.rds is needed to render and publish.

library(knitr)

article_dir <- getwd()
rmd_dir     <- normalizePath("../scripts")

# Pull the R code out of the Rmd and keep the chunks before export-json
code_file <- tempfile(fileext = ".R")
purl(file.path(rmd_dir, "interactive_visualization.Rmd"), output = code_file, quiet = TRUE)
code <- readLines(code_file, encoding = "UTF-8")
code <- code[seq_len(grep("^## ----export-json", code)[1] - 1)]

# The Rmd uses paths relative to scripts/, so run it from there
setwd(rmd_dir)
invisible(capture.output(eval(parse(text = code, encoding = "UTF-8"), envir = globalenv())))
setwd(article_dir)

# ---- Minnesota case study: same filters as r_visualization_2.Rmd, so the charts match that report
ccc_cases <- read_csv("../data/ccc_events.csv",
                      col_types = cols(fips_code = col_character(), participant_deaths = col_logical()),
                      col_select = c(date, state, online, valence)) %>%
  filter(!(online %in% TRUE))
icnl_all <- read_csv("../data/icnl_bills.csv", show_col_types = FALSE)

# Minnesota: left-wing share of protest vs bills introduced, one row per state
states_lean <- ccc_cases %>%
  filter(!is.na(valence), state %in% state.abb) %>%
  group_by(state) %>%
  summarise(events = n(), left_share = mean(valence == "left wing")) %>%
  left_join(icnl_all %>% filter(state %in% state.abb) %>% count(state, name = "bills"), by = "state") %>%
  mutate(bills = replace_na(bills, 0L))

# Minnesota: protest valence and the bills' chief authors
mn_events <- ccc_cases %>% filter(state == "MN", !is.na(valence))
mn_bills  <- read_csv("../data/mn_bill_sponsors.csv", show_col_types = FALSE) %>%
  arrange(date_introduced) %>%
  select(sponsor_party, status, date_introduced)

# ---- Party control (Ballotpedia; built by scripts/build_state_party_control.R)
# Matched to each bill by state and year: the year a law was signed (law_year, as the
# interactive computes it) and the year a bill was introduced.
party <- read_csv("../data/state_party_control.csv", show_col_types = FALSE)

laws_party <- bills %>%
  filter(enacted) %>%
  left_join(party, by = c("state", "law_year" = "year"))
stopifnot(!anyNA(laws_party$legislature))

bills_party <- bills %>%
  mutate(intro_year = year(date_introduced)) %>%
  left_join(party, by = c("state", "intro_year" = "year"))

article <- list(
  # One row per state, all years combined
  states_all = state_periods %>%
    filter(key == "all") %>%
    select(state, name, events, pop, rate, laws),

  # State shapes (Alaska and Hawaii shifted), for the static maps
  shapes = us_states %>% select(state = STUSPS, geometry),

  # Events recorded each full year, nationally
  yearly = events %>%
    mutate(year = lubridate::year(date)) %>%
    filter(year <= 2025) %>%
    count(year, name = "events"),

  # Anti-protest laws enacted each year (ICNL)
  laws_yearly = bills %>%
    filter(enacted, !is.na(law_year)) %>%
    count(year = law_year, name = "laws"),

  # Median state rate with a law vs without, per period
  medians = medians %>%
    mutate(key = as.character(key)) %>%
    left_join(periods %>% select(key, label), by = "key"),

  # Numbers quoted in the text
  numbers = list(
    nat_pct     = round(100 * (nat_growth - 1)),
    n_rising    = n_rising,
    n_enacted   = sum(bills$enacted),
    n_law_states = n_distinct(bills$state[bills$enacted]),
    strict      = strict
  ),

  # Party control: who held the legislature / whole government when each law was signed,
  # how often each kind of control occurs (the baseline), and enactment rates
  party_laws = laws_party %>%
    select(state, bill, title, law_year, status, off_books, governor, senate, house, legislature, trifecta),
  party_summary = list(
    laws_by_legislature = laws_party %>% count(legislature),
    laws_by_trifecta    = laws_party %>% count(trifecta),
    baseline_legislature = party %>% count(legislature) %>% mutate(share = n / sum(n)),
    baseline_trifecta    = party %>% count(trifecta) %>% mutate(share = n / sum(n)),
    enact_rate_by_legislature = bills_party %>%
      group_by(legislature) %>%
      summarise(introduced = n(), enacted = sum(enacted), .groups = "drop") %>%
      mutate(pct_enacted = 100 * enacted / introduced)
  ),

  # Minnesota case study
  states_lean  = states_lean,
  mn_valence_n = mn_events %>% count(valence),
  mn_dates     = range(mn_events$date),
  mn_bills     = mn_bills,

  # Map styling, so the static maps match the interactive
  rate_breaks = rate_breaks,
  rate_levels = rate_levels,
  rate_colors = rate_colors
)

saveRDS(article, "article_data.rds")
message("Saved article_data.rds")
