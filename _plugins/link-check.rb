# Fails the build when a page links to a page, file or id that the site does
# not have, as happens when a note is renamed or a bold term, whose text is
# its id, is reworded. Links to other sites are not fetched.
require "cgi"
require "set"
require "uri"

module LinkCheck
  # Attributes that name a page or file: links, images, scripts, stylesheets,
  # an inline SVG's references and the data files that scripts fetch
  LINK = /\s(?:xlink:href|href|src|data-src|data-index)="([^"]*)"/
  ID = /\sid="([^"]*)"/
  # Another site, or a scheme such as mailto: that names no file here
  EXTERNAL = %r{\A(?:[a-z][a-z0-9+.-]*:|//)}i

  # The written site: the file each path is served from, and the ids in it
  class Site
    def initialize(dest, baseurl)
      @dest = dest
      @baseurl = baseurl
      @ids = {}
    end

    # Whether a link on a page, given as the page's path in the site, leads
    # somewhere. A link with an id must find it in the page it names.
    def resolves?(page, link)
      path, fragment = link.split("#", 2)
      path = path.to_s.sub(/\?.*/m, "")
      target = path.empty? ? File.join(@dest, page) : file(absolute(page, path))
      return false unless target
      return true if fragment.to_s.empty? || !target.end_with?(".html")

      ids(target).include?(URI.decode_uri_component(fragment))
    end

    private

    # A link's path from the site's root, without the base URL
    def absolute(page, path)
      path = URI.decode_uri_component(path)
      return File.expand_path(path, "/#{File.dirname(page)}") unless path.start_with?("/")

      path.start_with?("#{@baseurl}/") ? path.delete_prefix(@baseurl) : path
    end

    # GitHub Pages serves /notes from notes.html or notes/index.html
    def file(path)
      local = File.join(@dest, path)
      [local, "#{local}.html", File.join(local, "index.html")].find { |candidate| File.file?(candidate) }
    end

    def ids(file)
      @ids[file] ||= LinkCheck.read(file).scan(ID).flatten.to_set { |id| CGI.unescapeHTML(id) }
    end
  end

  # The pages are UTF-8 whatever the shell's locale says
  def self.read(file)
    File.read(file, encoding: "UTF-8")
  end

  # Every link in the site at dest that leads nowhere, as "page: link"
  def self.broken(dest, baseurl)
    site = Site.new(dest, baseurl)
    Dir.glob("**/*.html", base: dest).sort.flat_map do |page|
      links = read(File.join(dest, page)).scan(LINK).flatten.uniq
      links.reject { |link| link.match?(EXTERNAL) }.filter_map do |link|
        "#{page}: #{link}" unless site.resolves?(page, CGI.unescapeHTML(link))
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_write do |site|
  broken = LinkCheck.broken(site.dest, site.baseurl.to_s)
  next if broken.empty?

  raise "#{broken.size} links to pages, files or ids that this site does not have:\n  #{broken.join("\n  ")}"
end
