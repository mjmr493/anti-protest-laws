# Scrollytelling article

A Quarto + [Closeread](https://closeread.dev) article that tells the story with scroll-driven charts, then embeds the full interactive map. It's published free with GitHub Pages.

## What's here

| File | What it is |
|---|---|
| `index.qmd` | The article. Edit the text here. The text is a **draft to rewrite in your own voice**. |
| `prep_article_data.R` | Re-runs the data chunks of `../scripts/interactive_visualization.Rmd` and saves `article_data.rds`, so the article's numbers match the interactive. It also prepares the Minnesota case-study data, using the same filters as `r_visualization_2.Rmd`. It also joins each bill to the party that controlled the state government that year (`../data/state_party_control.csv`) and saves the counts as `party_laws` and `party_summary`. |
| `article_data.rds` | Small summary data the article reads (no raw data). |
| `make_embed.R` | Copies `../scripts/interactive_visualization.html` to `interactive_embed.html`, hiding its title, byline and write-up sections (the article has those). The Rmd isn't changed. |
| `interactive_embed.html` | The embed-only map the article's iframe loads. The frame grows to fit it. |
| `theme_project.R` | **Copy** of `../scripts/theme_project.R`, with one added line so it works alongside `fonts/`. |
| `article.css` | Page font and iframe size. |
| `fonts/` | Source Sans 3 (SIL Open Font License, see `OFL.txt`). |
| `_extensions/` | Closeread itself (installed with `quarto add qmd-lab/closeread`). |
| `docs/` | **The built site.** GitHub Pages serves this folder. Don't edit it by hand. |

## R packages needed to render

tidyverse, sf, scales, patchwork, ragg, systemfonts, and **ggiraph** (the hoverable Minnesota scatterplot; `install.packages("ggiraph")`). The prep script also needs tigris, tidycensus, rvest, plotly, htmlwidgets, jsonlite.

## Update workflow

1. If the data or the interactive changed:
   - Re-knit `scripts/interactive_visualization.Rmd`.
   - Run `Rscript make_embed.R` to rebuild `interactive_embed.html`.
   - If a new year of party control is needed, add it to `../scripts/build_state_party_control.R` and run it from `scripts/` (source: [Ballotpedia, State government trifectas](https://ballotpedia.org/State_government_trifectas)).
   - Run `Rscript prep_article_data.R`.
2. Edit `index.qmd`.
3. Run `quarto render`. Quarto ships with RStudio. In a plain terminal, the full path is `"C:\Program Files\RStudio\resources\app\bin\quarto\bin\quarto.exe" render`.
4. Commit and push. The site updates in a minute or two.

## Publish with GitHub Pages (one time)

1. On github.com, create a new **public** repository, e.g. `protest-laws`. Don't add a README.
2. In this folder:
   ```powershell
   git init
   git add .
   git commit -m "First version of the article"
   git branch -M main
   git remote add origin https://github.com/<your-username>/protest-laws.git
   git push -u origin main
   ```
3. On GitHub, go to the repository's **Settings → Pages**. Under "Build and deployment", choose **Deploy from a branch**, then branch `main`, folder `/docs`, and click **Save**.
4. The site will be at `https://<your-username>.github.io/protest-laws/`.

## Closeread syntax, briefly

```markdown
:::::{.cr-section}

A paragraph of narrative. @cr-mychart          <- this paragraph shows the sticky "cr-mychart"

:::{#cr-mychart}
(an R chunk or an image)
:::

:::::
```

- Each paragraph ending in `@cr-<id>` is a scroll step.
- Several paragraphs can point at the same sticky.
- Effects: `[@cr-mychart]{scale-by="1.5"}`, `{pan-to="20%,-10%"}`, `{zoom-to="3"}` (for code/text: `{highlight="2-4"}`).
- Docs: <https://closeread.dev>

## Limits worth knowing

- GitHub Pages: site up to 1 GB, soft limit of 100 GB of traffic a month. The embedded map is about 8.6 MB, so roughly 10,000 views a month.
- The repository must be public for free Pages.
