# A callout on a project page: a few sentences set apart, of one of the four
# kinds in docs/figures.md.
#
#   {% callout limitation %}
#   Only abrupt changes were tested.
#   {% endcallout %}
#
# The label and icon come from the kind, so a page cannot name one differently
# from another, and an unknown kind fails the build.
module Callout
  # Kind to its label and its icon in _includes/icons
  KINDS = {
    "key" => ["Key idea", "idea"],
    "result" => ["Result", "result"],
    "method" => ["Method", "method"],
    "limitation" => ["Limitation", "limitation"]
  }.freeze

  class Tag < Liquid::Block
    def initialize(tag_name, markup, tokens)
      super
      @kind = markup.strip
      return if KINDS.key?(@kind)

      raise Liquid::SyntaxError, "callout: unknown kind \"#{@kind}\"; use one of #{KINDS.keys.join(", ")}"
    end

    def render(context)
      label, icon = KINDS.fetch(@kind)
      site = context.registers[:site]
      svg = File.read(site.in_source_dir("_includes", "icons", "#{icon}.svg"), encoding: "UTF-8").strip
      # kramdown reads the body as Markdown only when told to, and leaves the
      # label's HTML alone. A page written in HTML has no kramdown to tell.
      markdown = context.registers[:page]["path"].to_s.end_with?(".md")
      <<~HTML
        <aside class="callout callout-#{@kind}" role="note"#{' markdown="1"' if markdown}>
        <p class="callout-label"#{' markdown="0"' if markdown}>#{svg}#{label}</p>

        #{super.strip}

        </aside>
      HTML
    end
  end
end

Liquid::Template.register_tag("callout", Callout::Tag)
