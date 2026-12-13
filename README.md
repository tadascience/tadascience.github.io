# tada.science

> From tidy to tada.

Source code and content for the [tada.science](https://tada.science)
website and technical blog.

## Technology

- [Quarto](https://quarto.org/) — website and publishing framework.
- [R](https://www.r-project.org/) — computational content.
- [Pixi](https://pixi.sh/) — authoring environment.
- [GitHub Pages](https://pages.github.com/) — hosting.
- [GitHub Actions](https://github.com/features/actions) — publication.

## Development

Clone the repository:

    git clone https://github.com/tadascience/tadascience.github.io.git
    cd tadascience.github.io

Install [Pixi](https://pixi.sh/), then preview the website locally:

    pixi run preview

Render the entire website:

    pixi run render

The Pixi environment (`pixi.toml`, locked in `pixi.lock`) provides
the pinned Quarto version, R, knitr and rmarkdown. Add the
packages a new article needs to `pixi.toml`.

Computational outputs are cached using Quarto's freeze mechanism.
Existing articles are not expected to re-execute: some rely on
packages or services that are no longer available.

## Structure

| Path | Purpose |
| --- | --- |
| `_quarto.yml` | Website configuration |
| `pixi.toml` | Authoring environment |
| `index.qmd` | Landing page |
| `about.qmd` | About tada.science |
| `posts.qmd` | Blog listing |
| `posts/` | Blog articles |
| `styles.css` | Custom styling |
| `assets/images/team/` | Copies of the avatars in [tadascience/team](https://github.com/tadascience/team) |
| `_extensions/` | Quarto extensions |
| `_freeze/` | Frozen computational outputs |
| `AGENTS.md` | Development and contribution conventions |

## Blog

Each article lives in a dedicated directory:

    posts/YYYY-MM-DD-slug/index.qmd

Keep article-specific assets alongside the article.
Preserve existing article URLs when editing published content.

## Publication

The website is automatically rendered and published by GitHub
Actions on pushes to `main`.

The publishing workflow can also be triggered manually, from
`main` only. Deployments run one at a time, in order.

Pull requests are rendered by a separate, read-only workflow
that never publishes. The rendered website is attached to the
workflow run as an artifact for review.

Both workflows pin the same Quarto version as `pixi.toml`.
Update the three together. The pull request check fails if its
version differs from `pixi.toml`.

Rendered content is deployed to the `gh-pages` branch and
served at https://tada.science.

Computational articles are executed locally. Commit the
corresponding `_freeze` outputs so that publication does not
require the original computational environment.

## Project management

Development and editorial work are coordinated through
the [tada.science GitHub project](https://github.com/orgs/tadascience/projects/3).

See [AGENTS.md](AGENTS.md) for development conventions
and project management instructions.
