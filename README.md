# uncledan.it

[![Pubblica su GitHub Pages](https://github.com/uncledan-site/uncledan-site.github.io/actions/workflows/pages.yml/badge.svg)](https://github.com/uncledan-site/uncledan-site.github.io/actions/workflows/pages.yml)

Source of the personal website [www.uncledan.it](https://www.uncledan.it/), built with **Jekyll** and the **Hydejack** theme and published with **GitHub Pages**.

## Repository & Branching

- **Repository:** [uncledan-site/uncledan-site.github.io](https://github.com/uncledan-site/uncledan-site.github.io)
- **Main branch:** [`master`](https://github.com/uncledan-site/uncledan-site.github.io/tree/master) holds the source of the site. Changes reach it through pull requests.
- **Versions:** every frozen version of the site is a [release](https://github.com/uncledan-site/uncledan-site.github.io/releases) with its tag (`v8.1.1`, `v8.5.2`, `v9.0.4-2025`, `v9.0.4-2026`, …), built from its own `release/<tag>` branch.

## Publishing

The site is published by the [Pubblica su GitHub Pages workflow](.github/workflows/pages.yml):

1. A push to `master` (or **Actions → Pubblica su GitHub Pages → Run workflow**) starts it.
2. The workflow builds the site with Jekyll (`_config.yml` plus `_config.github-pages.yml`) and deploys it to GitHub Pages.

The custom domain `www.uncledan.it` is set in **Settings → Pages**.

Large files are not stored in the site: the downloads (`files/`) and the files linked by the posts (`uploads/`) are served from external storage.

## Running Locally

1. Install Ruby 3.3 and Bundler.
2. Run `bundle install`.
3. Run `bundle exec jekyll serve` and open <http://localhost:4000/>.

## Branch Maintenance & Historical Records

> [!NOTE]
> The `hydejack-v9.0.4` branch published the site through Netlify until 2026. It and the other old branches are kept only as historical records: their content is in `master` and in the releases. Release source archives leave out `files/`, `gallery/` and `uploads/` (see `.gitattributes`).

## Credits & Attributions

- **Generator:** [Jekyll](https://jekyllrb.com/) 4.4.
- **Theme:** [Hydejack](https://hydejack.com/) 9.2.1 (free version) by Florian Klampfer, under the [GPL-3.0 license](https://github.com/hydecorp/hydejack/blob/v9/LICENSE.md).
- **Fonts:** [Roboto Slab](https://fonts.google.com/specimen/Roboto+Slab) and [Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans) via Google Fonts (SIL Open Font License).
- **Gallery:** generated with [thumbsup](https://thumbsup.github.io/).

---
*Copyright © Daniele Lolli (UncleDan).*
