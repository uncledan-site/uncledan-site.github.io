# frozen_string_literal: true

require "erb"

# Crea le pagine di /gallery/ e /archive/ dagli elenchi in `_data/`:
#   gallery.yml          una pagina per album, più l'indice
#   archive.yml          una pagina per cartella, navigabile come un indice di Apache
#   archive_esclusi.yml  file e cartelle da non mostrare
# Gli indirizzi dei file esterni sono in _config.yml (gallery_url, archive_url).
class PagineDaElenco < Jekyll::Generator
  safe true
  # Prima di jekyll-redirect-from e jekyll-sitemap, che devono vedere queste pagine
  priority :high

  def generate(site)
    @site = site
    galleria(site.data["gallery"] || [])
    archivio(site.data["archive"] || [], site.data["archive_esclusi"] || [])
  end

  private

  # `elenco` è il file di _data/ da cui prendere la data di ultima modifica
  def pagina(url, elenco, dati)
    raise "Due pagine con lo stesso indirizzo: #{url}" if (@url ||= {})[[@site.time, url]]

    @url[[@site.time, url]] = true
    pagina = Jekyll::PageWithoutAFile.new(@site, @site.source, url, "index.html")
    data = Jekyll::LastModifiedAt::Determinator.new(@site.source, @site.in_source_dir("_data", elenco))
    pagina.data.merge!("last_modified_at" => data).merge!(dati)
    @site.pages << pagina
  end

  # Codifica ogni parte del percorso, lasciando le barre
  def indirizzo(base, *parti)
    percorso = parti.reject(&:empty?).join("/").split("/").map { |p| ERB::Util.url_encode(p) }
    [base, *percorso].join("/")
  end

  def galleria(album)
    base = @site.config["gallery_url"]
    schede = album.map do |a|
      foto = a["foto"].map do |nome|
        { "nome"      => nome,
          "url"       => indirizzo(base, a["cartella"], nome),
          "miniatura" => indirizzo(base, "media/thumbs", a["cartella"], nome) }
      end
      { "titolo" => a["titolo"], "url" => "/gallery/#{a["slug"]}/", "foto" => foto, "vecchia" => a["vecchia"] }
    end

    pagina("/gallery/", "gallery.yml",
           "layout" => "gallery", "title" => "Gallery", "album" => schede,
           "description" => "#{schede.size} album, #{schede.sum { |s| s["foto"].size }} foto.")
    schede.each_with_index do |s, i|
      pagina(s["url"], "gallery.yml",
             "layout" => "album", "title" => s["titolo"], "foto" => s["foto"],
             "description"   => "Gallery: #{s["titolo"]}, #{s["foto"].size} foto.",
             "redirect_from" => ["/gallery/#{s["vecchia"]}"],
             "prec"          => (schede[i - 1] if i.positive?),
             "succ"          => schede[i + 1])
    end
  end

  def archivio(elenco, esclusi)
    cartelle = {}
    elenco.each do |c|
      next if escluso?(c["cartella"], esclusi)

      file = (c["file"] || []).reject { |f| escluso?([c["cartella"], f["nome"]].join("/"), esclusi) }
      cartelle[c["cartella"]] = file
    end
    # Le cartelle senza file, nemmeno più in basso, non si mostrano
    cartelle.select! do |nome, _|
      nome.empty? || cartelle.any? { |altra, file| file.any? && (altra == nome || altra.start_with?("#{nome}/")) }
    end

    cartelle.each { |nome, file| cartella(nome, file, cartelle) }
  end

  def cartella(nome, file, cartelle)
    passi = nome.split("/")
    percorso = passi.each_index.map { |i| { "nome" => passi[i], "url" => url_cartella(passi[0..i].join("/")) } }
    sotto = cartelle.keys.reject(&:empty?).select { |c| (File.dirname(c) == "." ? "" : File.dirname(c)) == nome }
    base, resto = origine(nome)

    pagina(url_cartella(nome), "archive.yml",
           "layout" => "archive", "title" => passi.last || "File Archive",
           "description" => "File Archive: /#{nome}",
           "percorso"    => percorso,
           "superiore"   => (url_cartella(passi[0..-2].join("/")) unless passi.empty?),
           "cartelle"    => sotto.map { |c| { "nome" => File.basename(c), "url" => url_cartella(c) } },
           "file"        => file.map { |f| f.merge("url" => indirizzo(base, resto, f["nome"]), "peso" => peso(f["byte"])) })
  end

  def origine(nome)
    prima, resto = nome.split("/", 2)
    speciale = (@site.config["archive_url_cartelle"] || {})[prima]
    speciale ? [speciale, resto.to_s] : [@site.config["archive_url"], nome]
  end

  def url_cartella(nome)
    ["/archive", *nome.split("/").map { |p| Jekyll::Utils.slugify(p, :mode => "latin") }, ""].join("/")
  end

  def escluso?(percorso, esclusi)
    esclusi.any? { |e| File.fnmatch(e, percorso) || File.fnmatch("#{e}/*", percorso) }
  end

  def peso(byte)
    return "#{byte} B" if byte < 1000

    valore = byte.to_f
    unita = %w(kB MB GB).find { (valore /= 1000) < 999.5 } || "GB"
    "#{format(valore < 10 ? "%.1f" : "%.0f", valore).tr(".", ",")} #{unita}"
  end
end
