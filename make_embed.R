# make_embed.R
# Makes interactive_embed.html: the knitted interactive with its own title, byline
# and write-up sections hidden, so it sits cleanly inside the article's iframe.
#
# It doesn't change the Rmd. It copies the knitted HTML and adds one <style> block.
# Run it from the article/ folder after re-knitting the interactive:
#   Rscript make_embed.R

src <- "../scripts/interactive_visualization.html"
out <- "interactive_embed.html"

html <- readr::read_file(src)
stopifnot(lengths(regmatches(html, gregexpr("</head>", html, fixed = TRUE))) == 1)

embed_css <- paste(
  "<style id='embed-only'>",
  # The article supplies the title, byline, data notes and citations
  "h1.title, h4.author, h4.date, .section.level2 { display: none !important; }",
  # Fill the frame with no side padding, so the map's edges line up with the article's
  "body { max-width: none; padding: 4px 0; }",
  "#app { margin: 0; border-top: 0; padding-top: 0; }",
  "</style>",
  sep = "\n"
)

html <- sub("</head>", paste0(embed_css, "\n</head>"), html, fixed = TRUE)
readr::write_file(html, out)
message("Saved ", out, " (", round(file.size(out) / 1e6, 1), " MB)")
