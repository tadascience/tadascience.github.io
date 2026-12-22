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
| `software/` | Software pages, listed in `software/_software.yml` |
| `styles.css` | Custom styling |
| `assets/fingerprint.lua` | After a render, adds a version to the address of `styles.css`, so that browsers do not mix new pages with old styles |
| `assets/images/team/` | Copies of the avatars in [tadascience/team](https://github.com/tadascience/team) |
| `_extensions/` | Quarto extensions |
| `_freeze/` | Frozen computational outputs |
| `AGENTS.md` | Development and contribution conventions |

## Blog

Each article lives in a dedicated directory:

    posts/YYYY-MM-DD-slug/index.qmd

Keep article-specific assets alongside the article.
Preserve existing article URLs when editing published content.

## Software

`/software/` shows cards of what we build, listed in
`software/_software.yml`. Each project has a page,
`software/<name>/index.qmd`, whose front matter gives its card.

Articles and software link to each other when an article has the `category`
of the project among its categories. The front matter of the page can also
name other articles, ours or published on other sites.

## Publication

The website is automatically rendered and published by GitHub
Actions on pushes to `main`.

The publishing workflow can also be triggered manually, from
`main` only. Deployments run one at a time, in order.

Pull requests are rendered by a separate, read-only workflow
that never publishes. The rendered website is attached to the
workflow run as an artifact for review.

Both workflows pin the same Quarto version. Update them together.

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
