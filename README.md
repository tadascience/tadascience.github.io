# tada.science

> From tidy to tada.

Source code and content for the [tada.science](https://tada.science)
website and technical blog.

## Technology

- [Quarto](https://quarto.org/) — website and publishing framework.
- [R](https://www.r-project.org/) — computational content.
- [GitHub Pages](https://pages.github.com/) — hosting.
- [GitHub Actions](https://github.com/features/actions) — publication.

## Development

Clone the repository:

    git clone https://github.com/tadascience/tadascience.github.io.git
    cd tadascience.github.io

Preview the website locally:

    quarto preview

Render the entire website:

    quarto render

Computational outputs are cached using Quarto's freeze mechanism.

## Structure

| Path | Purpose |
| --- | --- |
| `_quarto.yml` | Website configuration |
| `index.qmd` | Landing page |
| `about.qmd` | About tada.science |
| `posts.qmd` | Blog listing |
| `posts/` | Blog articles |
| `styles.css` | Custom styling |
| `_extensions/` | Quarto extensions |
| `_freeze/` | Frozen computational outputs |
| `AGENTS.md` | Development and contribution conventions |

## Blog

Each article lives in a dedicated directory:

    posts/YYYY-MM-DD-slug/index.qmd

Keep article-specific assets alongside the article.
Preserve existing article URLs when editing published content.

## Publication

The website is published through GitHub Actions
and served at https://tada.science.

## Project management

Development and editorial work are coordinated through
the [tada.science GitHub project](https://github.com/orgs/tadascience/projects/3).

See [AGENTS.md](AGENTS.md) for development conventions
and project management instructions.
