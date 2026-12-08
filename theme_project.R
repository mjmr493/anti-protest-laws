# theme_project.R
# Visual system for the protest + state-response portfolio (PPOL 5202).
# Source from a clean session:  source("theme_project.R")
#
# Semantic rule behind every color:
#   gray  = context       blue = protest / mobilization       red = state action / force

library(ggplot2)

# ---- Fonts -----------------------------------------------------------------
# Stack, most preferred first. The first installed family wins; "sans" always exists.
pp_font_stack <- c("Source Sans 3", "Montserrat", "Arial", "sans")

# Source Sans 3 and Montserrat ship with the project (fonts/, SIL Open Font License),
# so they work without a system install. 
pp_register_font <- function(name, folder, prefix) {
  dir <- file.path(c("../fonts", "fonts"), folder, "static")
  dir <- dir[dir.exists(dir)][1]
  if (is.na(dir) || !requireNamespace("systemfonts", quietly = TRUE)) return(invisible(FALSE))
  # Article copy only: newer systemfonts finds ./fonts by itself, so skip if already known
  if (name %in% systemfonts::system_fonts()$family) return(invisible(TRUE))
  f <- function(style) file.path(dir, paste0(prefix, "-", style, ".ttf"))
  systemfonts::register_font(name = name, plain = f("Regular"), bold = f("Bold"),
                             italic = f("Italic"), bolditalic = f("BoldItalic"))
  invisible(TRUE)
}

pp_register_font("Source Sans 3", "source_sans_3", "SourceSans3")
pp_register_font("Montserrat",    "montserrat",    "Montserrat")


pp_available_fonts <- function() {
  if (!requireNamespace("systemfonts", quietly = TRUE)) return(character(0))
  unique(c(systemfonts::registry_fonts()$family, systemfonts::system_fonts()$family))
}

pp_pick_font <- function(stack = pp_font_stack) {
  installed <- pp_available_fonts()
  hit <- stack[stack %in% installed]
  if (length(hit) > 0) hit[1] else "sans"
}

pp_font <- pp_pick_font()

# ---- Base palette: Okabe-Ito (built into R >= 4.0, colorblind-safe)
oi <- unname(grDevices::palette.colors(palette = "Okabe-Ito"))

pp_oi <- c(
  vermillion = oi[7],                           # #D55E00
  ember      = colorspace::darken(oi[7], 0.40), # #813600,  vermillion
  orange     = oi[2],                           # #E69F00
  teal       = colorspace::darken(oi[4], 0.25), # #007554,  bluish green
  blue       = colorspace::darken(oi[6], 0.15), # #006098,  blue
  plum       = colorspace::darken(oi[8], 0.20), # #A85B86,  reddish purple
  sky        = oi[3]                            # #56B4E9
)

# ---- Core colors -----------------------------------------------------------
pp_colors <- c(
  ink          = "#1E1E24",               # titles, labels, axis text
  ink_soft     = "#4A4A52",               # subtitles, captions
  paper        = "#FFFFFF",               # background
  context_gray = "#A3A3A3",               # default marks that are not the point of the chart
  rule_gray    = "#E4E4E4",               # gridlines and reference-period bands (e.g., 2020 wave)
  state_action = pp_oi[["vermillion"]],   # laws, arrests, force: the primary highlight
  mobilize     = pp_oi[["blue"]],         # protest activity when protest *is* the point
  no_data      = "#F0F0F0"                # no CCC coverage (not the same as zero); always labeled
)

# ---- Domain palettes -------------------------------------------------------

pp_valence <- c(
  "left wing"     = pp_oi[["teal"]],
  "right wing"    = pp_oi[["ember"]],
  "other/neither" = pp_colors[["context_gray"]]
)

# Political parties: follows the red/blue convention on purpose. Parties are the
# establishment, so they get the conventional primary red and blue; protest valence
# (groups outside the establishment) keeps its muted teal/brown so the two never read
# as the same thing. In Minnesota, Democrat = Democratic-Farmer-Labor (DFL).
# Republican red drifts toward right-wing brown under deuteranopia, so keep party and
# valence colors in separate panels and always print the party letter (R / D).
pp_party <- c(
  "Republican" = "#C8102E",
  "Democrat"   = "#1D3FCC"
)

# When bills are colored by their chief author's party: full color = enacted,
# light tint = never enacted (the party version of Convention 2)
pp_party_light <- setNames(colorspace::lighten(pp_party, 0.65),
                           paste(names(pp_party), "(not enacted)"))

# ICNL bill status
pp_status <- c(
  "enacted"            = pp_colors[["state_action"]],
  "pending"            = colorspace::lighten(pp_oi[["vermillion"]], 0.55),  # tint of state_action
  "defeated / expired" = pp_colors[["context_gray"]]
)

# ICNL issue groups. Default should be one group highlighted + the rest gray
pp_issue_groups <- c(
  "Riot, terrorism & emergencies" = pp_oi[["vermillion"]],
  "Traffic & driver immunity"     = pp_oi[["teal"]],
  "Infrastructure & trespass"     = pp_oi[["orange"]],
  "Funders, liability & costs"    = pp_oi[["plum"]],
  "Campus & face coverings"       = pp_oi[["sky"]],
  "Other"                         = pp_colors[["context_gray"]]
)

# Highlight one level, gray the rest
pp_highlight <- function(levels, focus, color = pp_colors[["state_action"]]) {
  setNames(ifelse(levels == focus, color, pp_colors[["context_gray"]]), levels)
}

# ---- Scales ----------------------------------------------------------------
# Sequential: "mobilize" for protest volume/rates, "state" for force/laws.
pp_seq_ends <- list(
  mobilize = c(colorspace::lighten(pp_colors[["mobilize"]], 0.88),     pp_colors[["mobilize"]]),
  state    = c(colorspace::lighten(pp_colors[["state_action"]], 0.88), pp_colors[["state_action"]])
)

scale_fill_pp_seq <- function(family = c("mobilize", "state"), ...) {
  family <- match.arg(family)
  scale_fill_gradient(low = pp_seq_ends[[family]][1], high = pp_seq_ends[[family]][2],
                      na.value = pp_colors[["no_data"]], ...)
}

scale_colour_pp_seq <- function(family = c("mobilize", "state"), ...) {
  family <- match.arg(family)
  scale_colour_gradient(low = pp_seq_ends[[family]][1], high = pp_seq_ends[[family]][2],
                        na.value = pp_colors[["no_data"]], ...)
}

# Diverging: change after a law. Red = decline (chilling), blue = mobilization.
scale_fill_pp_div <- function(midpoint = 0, ...) {
  scale_fill_gradient2(low = pp_colors[["state_action"]], mid = "#F7F7F7",
                       high = pp_colors[["mobilize"]], midpoint = midpoint,
                       na.value = pp_colors[["no_data"]], ...)
}

scale_fill_pp_valence  <- function(...) scale_fill_manual(values = pp_valence, ...)
scale_colour_pp_valence <- function(...) scale_colour_manual(values = pp_valence, ...)
scale_fill_pp_status   <- function(...) scale_fill_manual(values = pp_status, ...)
scale_fill_pp_party    <- function(...) scale_fill_manual(values = pp_party, ...)
scale_colour_pp_party  <- function(...) scale_colour_manual(values = pp_party, ...)

# ---- Type sizes (pt) --------------------------------------------------------
# geom_text()/annotate() take mm, so divide by .pt: size = pp_type$label / .pt
pp_type <- list(title = 15, subtitle = 11, axis = 9, label = 9, annotation = 8.5, caption = 8)

# ---- Theme -----------------------------------------------------------------
theme_project <- function(base_size = 11, base_family = pp_font) {
  s <- base_size / 11  # scale every element with base_size
  theme_minimal(base_size = base_size, base_family = base_family) +
    theme(
      text  = element_text(colour = pp_colors[["ink"]]),
      plot.background  = element_rect(fill = pp_colors[["paper"]], colour = NA),
      panel.background = element_rect(fill = pp_colors[["paper"]], colour = NA),

      # Titles and captions align with the whole figure, not the panel
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      plot.title    = element_text(size = pp_type$title * s, face = "bold",
                                   margin = margin(b = 4)),
      plot.subtitle = element_text(size = pp_type$subtitle * s, colour = pp_colors[["ink_soft"]],
                                   margin = margin(b = 10)),
      plot.caption  = element_text(size = pp_type$caption * s, colour = pp_colors[["ink_soft"]],
                                   hjust = 0, lineheight = 1.1, margin = margin(t = 10)),

      # Axes: light horizontal grid only, no ticks
      axis.title   = element_text(size = pp_type$axis * s, colour = pp_colors[["ink_soft"]]),
      axis.text    = element_text(size = pp_type$axis * s, colour = pp_colors[["ink_soft"]]),
      panel.grid.major.x = element_blank(),
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_line(colour = pp_colors[["rule_gray"]], linewidth = 0.3),

      # Legends sit on top, left-aligned; prefer direct labels where possible
      legend.position      = "top",
      legend.justification = "left",
      legend.title = element_text(size = pp_type$axis * s),
      legend.text  = element_text(size = pp_type$axis * s),

      # Facets (small multiples by state)
      strip.text = element_text(size = pp_type$axis * s, face = "bold", hjust = 0),

      plot.margin = margin(12, 14, 10, 12)
    )
}
