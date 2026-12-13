# Links a term to its definition. The first use in a note of a term that an
# earlier note defines, in reading order, links to that definition's id from
# _plugins/search.rb, e.g. "Bayesian model" in Computational Inference links
# to /notes/bayesian-statistics/bayesian-inference#bayesian-model.
module TermLinks
  # Terms that are also everyday words, or that later notes use in another
  # sense, so most uses are not the defined one. Lowercase, singular.
  UNLINKED = %w[
    addition angle argument binary blocked centre close coefficients columns
    complete conditions control energy equivalent estimate evidence exact
    experiment extends failure field finite generated improper invariant
    inverse linear markov maximum mean minimum minor multiplication necessary
    object occurs open order orientation outcome path potential power
    precision prediction quadratic radial recursive rectangle regular
    remainder rows scale selection separation simple size specification
    speed square success sufficient sum symmetric target transformation unit
    velocity vertex volume
  ].freeze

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
  # different objects, such as "bounded", is left alone.
  def self.links_for(table, position, own_labels)
    table.each_with_object({}) do |(label, definitions), links|
      next if own_labels.include?(label) || UNLINKED.include?(label)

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
  notes.each_with_index do |doc, position|
    own = doc.data["terms"].to_a.map { |label, _| label.downcase }
    links = TermLinks.links_for(table, position, own)
    next if links.empty?

    start = doc.output.index(doc.content)
    raise "Could not find the content of #{doc.relative_path} in its page" unless start

    doc.output = doc.output[0...start] + TermLinks.link(doc.content, links) +
                 doc.output[(start + doc.content.length)..]
  end
end
