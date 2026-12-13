# Links a term to its definition. The first use in a note of a term that an
# earlier note defines, in reading order, links to that definition's id from
# _plugins/search.rb, e.g. "Bayesian model" in Computational Inference links
# to /notes/bayesian-statistics/bayesian-inference#bayesian-model. Terms of
# several words are found automatically; single words are linked only where
# _data/term-links.yml lists them.
module TermLinks
  # Elements whose text is never linked: a link may not nest in another, bold
  # is a definition, and KaTeX's MathML and TeX are not prose
  SKIP = %w[a strong code pre script style h1 h2 h3 h4 h5 h6 math].freeze
  VOID = %w[area base br col embed hr img input link meta source track wbr].freeze
  TOKEN = %r{(<!--.*?-->|<[^>]*>)}m

  Definition = Struct.new(:position, :url)

  # Every note in reading order, with the position used to tell earlier notes
  # from later ones
  def self.notes(site)
    Search.topics(site).flat_map do |collection|
      collection.docs.select { |doc| Search.note?(doc) }
    end
  end

  # Label, lowercased, to its definitions. A term with a formula in or before
  # its bold label, such as ε-close, cannot be found in prose, so only labels
  # of plain text are kept.
  def self.definitions(site, notes)
    table = Hash.new { |hash, key| hash[key] = [] }
    notes.each_with_index do |doc, position|
      doc.data["terms"].to_a.uniq { |label, _| label.downcase }.each do |label, id|
        next unless label.match?(/\A[\p{L}\p{N}]/) &&
                    doc.content.include?(%(<strong id="#{id}">#{escape(label)}</strong>))

        table[label.downcase] << Definition.new(position, "#{site.baseurl}#{doc.url}##{id}")
      end
    end
    table
  end

  def self.escape(text)
    text.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
  end

  # The definition a note links a label to: the only earlier one. A label the
  # note defines itself, or that earlier notes define more than once for
  # different objects, such as "positive definite", is left alone. So is a
  # single word: "sum", "set" or "mean" is as often everyday English or
  # another sense as the defined term, while a phrase such as "posterior
  # distribution" almost always is the term.
  def self.links_for(table, position, own_labels)
    table.each_with_object({}) do |(label, definitions), links|
      next if own_labels.include?(label) || !label.include?(" ")

      earlier = definitions.select { |definition| definition.position < position }
      links[label] = earlier.first.url if earlier.size == 1
    end
  end

  # Longest labels first, so "posterior distribution" wins over "distribution".
  # A plural adds s or es. A hyphen on either side means the label is part of
  # a compound, such as "-algebra" after a formula.
  def self.pattern(labels)
    return nil if labels.empty?

    alternatives = labels.sort_by { |label| -label.length }.map do |label|
      escape(label).split(/\s+/).map { |word| Regexp.escape(word) }.join('\s+')
    end
    /(?<![\p{L}\p{N}\-])(?:#{alternatives.join("|")})(?:e?s)?(?![\p{L}\p{N}\-])/i
  end

  # The label a match was made from, which may have been made plural
  def self.label_of(match)
    text = CGI.unescapeHTML(match).gsub(/\s+/, " ").downcase
    [text, text.delete_suffix("s"), text.delete_suffix("es")]
  end

  # Links the first use of each label in the note's HTML, outside the
  # elements in SKIP and KaTeX's own markup
  def self.link(html, links)
    pattern = pattern(links.keys) or return html
    linked = {}
    skipping = []
    html.split(TOKEN).map do |part|
      if part.start_with?("<")
        track(part, skipping)
        next part
      end
      next part unless skipping.empty?

      part.gsub(pattern) do |match|
        url = links.values_at(*label_of(match)).compact.first
        next match if url.nil? || linked[url]

        linked[url] = true
        %(<a class="term-link" href="#{url}">#{match}</a>)
      end
    end.join
  end

  # The listed single-word links, by note, each checked against the notes and
  # the defined terms so a typo or a renamed term fails the build
  def self.listed(site, notes)
    entries = site.data["term-links"] || {}
    raise "_data/term-links.yml must map notes to lists of links" unless entries.is_a?(Hash)

    paths = notes.to_h { |doc| [doc.url.delete_prefix("/notes/"), doc] }
    ids = notes.flat_map do |doc|
      doc.data["terms"].to_a.map { |_, id| "#{doc.url.delete_prefix("/notes/")}##{id}" }
    end.to_set
    entries.each_with_object({}) do |(note, links), listed|
      doc = paths[note] or raise "_data/term-links.yml: no note #{note}"
      links.each do |entry|
        unless entry.is_a?(Hash) && entry["text"].is_a?(String) && ids.include?(entry["target"])
          raise "_data/term-links.yml: #{note} has a link without text or with an unknown target: #{entry.inspect}"
        end
      end
      listed[doc] = links
    end
  end

  # Links each listed word at its use: the first, or the use-th, whose text
  # since the last tag or formula ends with the words given as "before". All
  # are found in one pass, so one link never moves another's "before".
  def self.link_listed(html, links, base, note)
    return html if links.empty?

    pending = links.map do |entry|
      { entry: entry, seen: 0, wanted: entry.fetch("use", 1),
        before: entry["before"].to_s.gsub(/\s+/, " ").strip.downcase,
        word: /(?<![\p{L}\p{N}\-])#{Regexp.escape(escape(entry["text"]))}(?![\p{L}\p{N}\-])/i }
    end
    skipping = []
    result = html.split(TOKEN).map do |part|
      if part.start_with?("<")
        track(part, skipping)
        next part
      end
      next part unless skipping.empty?

      spans = []
      pending.each do |link|
        next if link[:seen] >= link[:wanted]

        part.scan(link[:word]) do
          match = Regexp.last_match
          prefix = CGI.unescapeHTML(match.pre_match).gsub(/\s+/, " ").strip.downcase
          next unless link[:before].empty? || prefix == link[:before] || prefix.end_with?(" #{link[:before]}")

          link[:seen] += 1
          spans << [match.begin(0), match.end(0), link[:entry]["target"]] if link[:seen] == link[:wanted]
        end
      end
      spans.sort.each_cons(2) do |(_, to, _), (from, _, _)|
        raise "_data/term-links.yml: two links in #{note} share the words at \"#{part[from, 30]}\"" if from < to
      end
      spans.sort.reverse.reduce(part) do |text, (from, to, target)|
        %(#{text[0...from]}<a class="term-link" href="#{base}/notes/#{target}">#{text[from...to]}</a>#{text[to..]})
      end
    end.join
    pending.each do |link|
      next if link[:seen] >= link[:wanted]

      raise "_data/term-links.yml: no use of \"#{link[:entry]["text"]}\" after \"#{link[:before]}\" in #{note}"
    end
    result
  end

  # Keeps a stack of open elements that are skipped, or sit in one that is.
  # KaTeX's output is a span with the class katex, whose own spans nest inside.
  def self.track(tag, skipping)
    return if tag.start_with?("<!--")

    name = tag[%r{\A</?([a-zA-Z][\w-]*)}, 1].to_s.downcase
    return if name.empty? || VOID.include?(name) || tag.end_with?("/>")

    if tag.start_with?("</")
      index = skipping.rindex(name)
      skipping.slice!(index..) if index
    elsif !skipping.empty? || SKIP.include?(name) || tag.match?(/\bclass="katex/)
      skipping << name
    end
  end
end

# The notes' HTML is final once every note is rendered, so the links are added
# to each note's content inside the output the layout made from it
Jekyll::Hooks.register :site, :post_render do |site|
  notes = TermLinks.notes(site)
  table = TermLinks.definitions(site, notes)
  listed = TermLinks.listed(site, notes)
  notes.each_with_index do |doc, position|
    own = doc.data["terms"].to_a.map { |label, _| label.downcase }
    html = TermLinks.link(doc.content, TermLinks.links_for(table, position, own))
    html = TermLinks.link_listed(html, listed.fetch(doc, []), site.baseurl.to_s, doc.relative_path)
    next if html == doc.content

    start = doc.output.index(doc.content)
    raise "Could not find the content of #{doc.relative_path} in its page" unless start

    doc.output = doc.output[0...start] + html + doc.output[(start + doc.content.length)..]
  end
end
