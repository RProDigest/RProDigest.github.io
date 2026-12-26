# Mubanga Nsofu: personal website

A Quarto website for sharing R, data science and AI-in-telecoms knowledge: writing, a gallery of charts, projects, publications and an about page.

## Run it on your computer

You need [Quarto](https://quarto.org/docs/get-started/) 1.4 or later. R is only needed when you change a post that runs R code.

```bash
quarto preview      # opens the site in your browser and reloads as you edit
quarto render       # builds the whole site into _site/
```

In RStudio or Positron, open the folder as a project and press **Render** on any `.qmd` file.

R packages the posts use: `ggplot2`, `dplyr`, `tidyr`, `scales`, `ragg`, `knitr`, `rmarkdown` and `banditlab` (`remotes::install_github("RProDigest/banditlab")`). The machine-learning posts show code without running it, so the site builds without their packages: `tidymodels`, `probably`, `glmnet`, `ranger`, `xgboost`, `mlr3`, `mlr3learners`, `mlr3pipelines`, `mlr3tuning`, `mlr3mbo`, `mlr3filters`, `mlr3viz`, `precrec` and `pROC`. The Inter font makes the charts match the site, but any font works.

## How it is organised

| Path | What it holds |
|---|---|
| `_quarto.yml` | Site settings: title, menu, footer, fonts, social links, site address |
| `index.qmd` | Home page (hero with a featured chart, three ways in, featured charts, tools, latest posts, about strip) |
| `visuals.qmd` + `visuals.yml` | The chart gallery. Add a chart by adding an entry to `visuals.yml` |
| `projects.qmd` + `projects.yml` | Project cards. Add a project by adding an entry to `projects.yml` |
| `blog/` | One folder per post, each with an `index.qmd` |
| `publications.qmd`, `about.qmd`, `contact.qmd` | The other pages |
| `assets/theme.scss`, `assets/theme-dark.scss` | Colours and fonts for light and dark mode (one blue accent plus greys) |
| `assets/site.css` | Layout of the home page, cards, gallery and page titles |
| `assets/site-js.html` | Copy buttons, chart filters and share links at the end of posts |
| `assets/*.ejs` | Small templates that turn the YAML lists into cards and galleries |
| `images/` | Logo, favicon, social card, hero collage and chart thumbnails |
| `_freeze/` | Saved results of R code, so the site builds without re-running it. Keep it in git |

## Common jobs

**Write a new post.** Copy one of the folders in `blog/`, rename it (for example `2027-01-my-post`), and edit `index.qmd`. Set `title`, `description`, `date`, `categories` and `image`, and write two sentences in the "short version" box at the top. Run `quarto render blog/2027-01-my-post/index.qmd` once so its results are frozen.

**Add a chart to the gallery.** Put a full-size JPG or PNG (about 1600 px wide) and a WebP thumbnail (about 720 px wide) in `images/visuals/`, then add an entry to `visuals.yml`, with the packages it uses. Set `home: true` to feature it on the home page (six look best).

**Add a project.** Add an entry to `projects.yml`. Use `kind: package` for R packages and `home: true` to feature it on the home page.

**Change the menu or footer.** Edit `website: navbar` and `page-footer` in `_quarto.yml`.

## Publishing on GitHub Pages

The workflow in `.github/workflows/publish.yml` renders the site and publishes it to a `gh-pages` branch whenever you push to `main`.

1. Create a repository. A repository named `RProDigest.github.io` gives the address `https://rprodigest.github.io/`. Any other name gives `https://rprodigest.github.io/<name>/`; in that case update `site-url` in `_quarto.yml`.
2. Push this folder to `main`.
3. Run `quarto publish gh-pages` once from your computer, so the branch exists.
4. In the repository's **Settings > Pages**, choose **Deploy from a branch**, branch `gh-pages`, folder `/ (root)`.

Later pushes to `main` update the site automatically.
