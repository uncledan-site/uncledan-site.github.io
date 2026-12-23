# uncledan.it

Codice sorgente di **[www.uncledan.it](https://www.uncledan.it)**, sito personale e blog di Daniele Lolli (UncleDan): articoli dal 2005 su informatica, Linux, Android e Hattrick, una galleria fotografica e un archivio di file.

## Com'è fatto

- [Jekyll](https://jekyllrb.com/) 4 con il tema [Hydejack](https://hydejack.com/) 9.2.1 (versione gratuita) e Ruby 3.3.
- Pubblicazione su **GitHub Pages** con GitHub Actions: [`.github/workflows/pages.yml`](.github/workflows/pages.yml).
- I file pesanti (immagini della galleria, archivio, allegati degli articoli) non sono nel repository: il sito li prende da un archivio esterno.

## Provarlo in locale

```bash
bundle install
bundle exec jekyll serve
```

Il sito risponde su <http://localhost:4000/>.

## Contenuti

| Cosa | Dove |
| --- | --- |
| Articoli | `_posts/`, pubblicati in `/AAAA/MM/GG/titolo/` |
| Pagine | file `.md` nella cartella principale |
| Categorie e tag | `_featured_categories/` e `_featured_tags/`, un file ciascuno |
| Gallery | elenco degli album in `_data/gallery.yml`, foto in `gallery/` |
| File Archive | elenco in `_data/archive.yml`, esclusioni in `_data/archive_esclusi.yml` |
| Menu e impostazioni | `_config.yml` |

Le pagine di `/gallery/` e `/archive/` si creano da sole dagli elenchi, con [`_plugins/pagine_da_elenco.rb`](_plugins/pagine_da_elenco.rb). Gli indirizzi dei file sono in `_config.yml` (`gallery_url`, `archive_url`): se i file si spostano si cambiano quelli e, se serve, gli elenchi.

Gli indirizzi precedenti degli articoli sono in `redirect_from`: a ognuno corrisponde una pagina statica «Pagina spostata». Negli articoli importati `last_modified_at` è fisso: se ne modifichi uno, aggiorna la data o togli la riga.

## Branch e versioni

`master` è il branch pubblicato. Le modifiche ci arrivano con una pull request. Le versioni storiche del sito sono nelle [release](https://github.com/uncledan-site/uncledan-site.github.io/releases).

---
*Copyright © Daniele Lolli (UncleDan).*
