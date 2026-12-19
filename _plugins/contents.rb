# A contents list for a long page: links to its sections, placed before the
# first of them.
#
#   {{ content | with_contents }}
#
# The sections are the page's <h2> headings. kramdown gives a Markdown page's
# headings their ids. A heading without one, as on a page written in HTML,
# gets one made from its text. A page with fewer than three sections has no
# use for a list and is returned as it is.
require "set"

module Contents
  HEADING = %r{<h2(?<attributes>[^>]*)>(?<inner>.*?)</h2>}m
  ID = /\sid="([^"]*)"/
  MIN_SECTIONS = 3

  def with_contents(html)
    taken = html.scan(ID).flatten.to_set
    sections = []
    html = html.gsub(HEADING) do
      attributes = Regexp.last_match[:attributes]
      inner = Regexp.last_match[:inner]
      # The heading's text is already escaped HTML, so it goes into the list
      # as it is, without any tags it held
      title = inner.gsub(/<[^>]+>/, "").strip
      id = attributes[ID, 1]
      unless id
        id = Contents.free_id(title, taken)
        attributes = %( id="#{id}"#{attributes})
      end
      sections << [id, title]
      "<h2#{attributes}>#{inner}</h2>"
    end
    return html if sections.size < MIN_SECTIONS

    links = sections.map { |id, title| %(<li><a href="##{id}">#{title}</a></li>) }
    list = <<~HTML
      <nav class="contents" aria-label="Contents">
      <p class="contents-label">Contents</p>
      <ul>
      #{links.join("\n")}
      </ul>
      </nav>
    HTML
    html.sub("<h2") { "#{list}<h2" }
  end

  # An id from a heading's text that no element of the page has yet
  def self.free_id(title, taken)
    base = title.downcase.gsub(/&[a-z0-9#]+;/, "").gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")
    base = "section" if base.empty?
    id = base
    count = 1
    id = "#{base}-#{count += 1}" while taken.include?(id)
    taken << id
    id
  end
end

Liquid::Template.register_filter(Contents)
