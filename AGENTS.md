# tada.science

## Purpose

This repository hosts the tada.science website and technical blog.

The website serves three complementary purposes:

- Present tada.science and its professional services.
- Publish technical articles and experiments.
- Showcase open-source projects and contributions.

## Technical architecture

- Quarto is the website and publishing framework.
- Content is primarily authored in Quarto Markdown (.qmd).
- Custom styling lives in styles.css.
- GitHub Pages hosts the website at https://tada.science.
- GitHub Actions handles publication.

Prefer incremental improvements over architectural rewrites.

## Development

- Use the existing Git worktree and dedicated branches.
- Use the Pixi environment: preview with `pixi run preview` and
  validate with `pixi run render` before submission.
- Preserve existing article URLs.
- Avoid unnecessary dependencies.
- Keep generated files separate from source content.
- Do not modify frozen computational outputs without reason.

## Design

- Favor simplicity, clarity and whitespace.
- Preserve the tada.science visual identity.
- Use pink as an accent rather than a dominant color.
- Consider accessibility and responsive layouts.
- Avoid generic corporate imagery and visual clutter.

## Editorial principles

- Technical credibility over marketing language.
- Demonstrate expertise through concrete examples.
- Maintain a curious, playful and precise editorial voice.
- Distinguish established capabilities from exploratory work.
- Preserve the personality of the existing blog.
- Do not invent benchmarks, testimonials or client references.
- Do not publish confidential client information.
- Obtain human approval before publishing new editorial content.

## Project management

GitHub repository:
https://github.com/tadascience/tadascience.github.io

GitHub project:
https://github.com/orgs/tadascience/projects/3

Create GitHub issues for substantial changes and register them
with the tada-project CLI:

    tada-project website "$url" \
        Workstream=Website \
        Kind=Feature \
        Priority=P2 \
        Status=Todo

### Workstreams

- Website
- Blog
- Branding
- Services
- SEO
- Infrastructure

### Kinds

- Design
- Feature
- Bug
- Refactoring
- Infrastructure
- Documentation
- Content

### Priorities

- P0: Critical
- P1: High
- P2: Normal
- P3: Low

### Status

- Todo
- In Progress
- Done

## Cross-project coordination

The tada.science website is part of the wider tada ecosystem.

Other GitHub projects include:

- R in Jupyter: https://github.com/orgs/tadascience/projects/1
- shi: https://github.com/orgs/tadascience/projects/2

When an article discusses work from another project, reference
the relevant repositories, issues and pull requests.

Keep technical implementation issues in their respective
projects and editorial issues in the website project.
