source "https://rubygems.org"

# Tema e motore (Hydejack free 9.2.1, stessa base dello starter kit ufficiale)
gem "jekyll", "~> 4.4"
gem "jekyll-theme-hydejack", "~> 9.2"

# Matematica KaTeX (duktape fornisce il runtime JavaScript)
gem "kramdown-math-katex"
gem "duktape"

# Server locale per `jekyll serve` con Ruby 3
gem "webrick"

# Non più incluso di default da Ruby 3.4
gem "bigdecimal"

group :jekyll_plugins do
  gem "jekyll-default-layout"
  gem "jekyll-feed"
  gem "jekyll-optional-front-matter"
  gem "jekyll-paginate"
  gem "jekyll-readme-index"
  gem "jekyll-redirect-from"
  gem "jekyll-relative-links"
  gem "jekyll-seo-tag"
  gem "jekyll-sitemap"
  # 0.5.3 toglie dal testo il titolo `#` anche quando il titolo è nel front matter;
  # dalla 0.6.0 non più, e nei post il titolo comparirebbe due volte
  gem "jekyll-titles-from-headings", "0.5.3"
  gem "jekyll-include-cache"
  # Plugin non supportati dalla build classica di GitHub Pages
  gem "jekyll-last-modified-at"
  gem "jekyll-compose"
end

# Windows
gem "wdm" if Gem.win_platform?
gem "tzinfo-data" if Gem.win_platform?
