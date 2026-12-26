require 'nokogiri'
require 'json'
require 'uri'
require 'time'

# Include standalone JSON-LD, nested nodes and @graph entries across all scripts.
def schema_nodes(value)
  case value
  when Array then value.flat_map { |item| schema_nodes(item) }
  when Hash
    nodes = value.key?('@type') ? [value] : []
    nodes + value.values.flat_map { |item| schema_nodes(item) }
  else []
  end
end

def audit_article(doc, nodes, path, errors)
  article_types = %w[Article BlogPosting NewsArticle TechArticle]
  articles = nodes.select do |node|
    Array(node['@type']).any? { |type| article_types.include?(type.split('/').last) }
  end
  doc.css('[itemtype], [typeof]').each do |node|
    types = (node['itemtype'] || node['typeof']).split.map { |type| type.split(/[\/:]/).last }
    errors << [path, 'duplicate article markup outside JSON-LD'] if (types & article_types).any?
  end
  unless articles.size == 1 && articles.first['@type'] == 'Article'
    errors << [path, "expected one JSON-LD Article, found #{articles.size} article nodes"]
    return
  end

  article = articles.first
  title = doc.at_css('h1')&.text.to_s.strip
  titles = [article['headline'], article['name'], doc.at_css('meta[property="og:title"]')&.[]('content'),
            doc.at_css('meta[name="twitter:title"]')&.[]('content')]
  errors << [path, 'article title mismatch'] unless !title.empty? && titles.all? { |t| t == title }
  canonical = doc.at_css('link[rel="canonical"]')&.[]('href')
  errors << [path, 'article canonical mismatch'] unless article['url'] == canonical && article['mainEntityOfPage'] == canonical
  locale = doc.at_css('meta[property="og:locale"]')&.[]('content').to_s.tr('_', '-')
  errors << [path, 'article language mismatch'] unless article['inLanguage'] == locale && locale.split('-').first == doc.at_css('html')['lang']
  image = doc.at_css('meta[property="og:image"]')&.[]('content')
  errors << [path, 'article image mismatch'] unless image.to_s.start_with?('https://') && article['image'] == image
  author = nodes.find { |node| node['@type'] == 'Person' && node['@id'] == 'https://fmarslan.com/#person' }
  byline = doc.at_css('.post-byline a[rel="author"]')
  unless author && byline && article['author'] == {'@id' => author['@id']} && author['name'] == byline.text.strip
    errors << [path, 'article author does not resolve to byline']
  end
  begin
    published = Time.iso8601(article['datePublished'].to_s)
    modified = Time.iso8601(article['dateModified'].to_s)
    errors << [path, 'article date mismatch'] unless modified >= published && article['datePublished'] == doc.at_css('.post-byline time')&.[]('datetime')
  rescue ArgumentError
    errors << [path, 'invalid article dates']
  end
end

root = File.expand_path(ARGV[0] || '_site')
errors = []
pages = {}
article_count = 0
Dir.glob("#{root}/**/*.html").each do |file|
  doc = Nokogiri::HTML(File.read(file))
  next if doc.at_css('meta[http-equiv="refresh"]')
  next unless doc.at_css('meta[name="generator"][content="Jekyll"]')
  path = file.delete_prefix(root)
  pages[path] = doc
  errors << [path, 'missing language'] if doc.at_css('html')['lang'].to_s.empty?
  errors << [path, 'missing title'] if doc.at_css('title')&.text.to_s.strip.empty?
  errors << [path, 'canonical count'] unless doc.css('link[rel="canonical"]').size == 1
  errors << [path, 'expected one main heading'] unless doc.css('h1').size == 1
  errors << [path, 'automatic language redirect'] if doc.css('script[src]').any? { |n| n['src'].include?('language-redirect') }
  doc.css('img').each do |img|
    errors << [path, "missing image dimensions #{img['src']}"] unless img['width'].to_i > 0 && img['height'].to_i > 0
    errors << [path, "HTTP image #{img['src']}"] if img['src'].to_s.start_with?('http:')
  end
  %w[description robots twitter:card twitter:title twitter:description twitter:image twitter:image:alt].each do |name|
    errors << [path, "missing #{name}"] if doc.at_css("meta[name='#{name}']")&.[]('content').to_s.strip.empty?
  end
  %w[og:title og:description og:image og:image:alt og:url og:type].each do |name|
    errors << [path, "missing #{name}"] if doc.at_css("meta[property='#{name}']")&.[]('content').to_s.strip.empty?
  end
  errors << [path, 'missing JSON-LD'] if doc.css('script[type="application/ld+json"]').empty?
  nodes = []
  doc.css('script[type="application/ld+json"]').each do |script|
    begin
      nodes.concat(schema_nodes(JSON.parse(script.text)))
    rescue JSON::ParserError => e
      errors << [path, "invalid JSON-LD: #{e.message[0, 80]}"]
    end
  end
  errors << [path, 'missing page schema'] unless nodes.any? { |node| %w[WebPage Article ProfilePage].include?(node['@type']) }
  if doc.at_css('.post-article, meta[property="og:type"][content="article"]')
    article_count += 1
    audit_article(doc, nodes, path, errors)
  end
  doc.css('meta[property="og:image"], link[rel="icon"], link[rel="alternate icon"]').each do |node|
    url = node['content'] || node['href']
    uri = URI.parse(URI::DEFAULT_PARSER.escape(url, /[^\x21-\x7e]/))
    next if uri.host && uri.host != 'fmarslan.com'
    asset = File.join(root, URI::DEFAULT_PARSER.unescape(uri.path))
    errors << [path, "missing asset #{url}"] unless File.file?(asset)
  end
end
map = Nokogiri::XML(File.read("#{root}/sitemap.xml"))
urls = map.xpath('//*[local-name()="loc"]').map(&:text)
errors << ['sitemap', 'duplicate URLs'] unless urls.uniq == urls
urls.each do |url|
  uri = URI.parse(url)
  errors << [url, 'non-production URL'] unless uri.scheme == 'https' && uri.host == 'fmarslan.com'
  errors << [url, 'unclean permalink'] if uri.path.match?(/%[0-9A-Fa-f]{2}|,|\.md\.html|[A-Z]/)
  path = URI::DEFAULT_PARSER.unescape(uri.path)
  path += 'index.html' if path.end_with?('/')
  errors << [url, 'missing output'] unless File.file?(File.join(root, path))
  doc = pages[path]
  next unless doc
  errors << [url, 'canonical mismatch'] unless doc.at_css('link[rel="canonical"]')&.[]('href') == url
  errors << [url, 'noindex in sitemap'] if doc.at_css('meta[name="robots"]')&.[]('content').to_s.include?('noindex')
  doc.css('link[hreflang]').each do |link|
    target = URI::DEFAULT_PARSER.unescape(URI.parse(link['href']).path)
    target += 'index.html' if target.end_with?('/')
    target_doc = pages[target]
    errors << [url, "missing alternate #{target}"] unless target_doc
    next if link['hreflang'] == 'x-default' || !target_doc
    errors << [url, "nonreciprocal alternate #{target}"] unless target_doc.css('link[hreflang]').any? { |n| n['href'] == url }
    errors << [url, "alternate language mismatch #{target}"] unless target_doc.at_css('html')['lang'] == link['hreflang']
  end
  x_default = doc.at_css('link[hreflang="x-default"]')
  english = doc.at_css('link[hreflang="en"]')
  language_urls = doc.css('link[hreflang]').reject { |link| link['hreflang'] == 'x-default' }.map { |link| link['href'] }
  errors << [url, 'x-default must match a language version'] if english && !language_urls.include?(x_default&.[]('href'))
end
pages.each do |path, doc|
  doc.css('a[href],img[src],script[src],link[rel="stylesheet"]').each do |node|
    value = node['href'] || node['src']
    next if value.to_s.empty? || value.start_with?('#', 'mailto:', 'tel:', 'data:')
    begin
      base = 'https://fmarslan.com' + URI::DEFAULT_PARSER.escape(path)
      uri = URI.join(base, URI::DEFAULT_PARSER.escape(value, /[^\x21-\x7e]/))
      next unless uri.host == 'fmarslan.com'
      target = File.join(root, URI::DEFAULT_PARSER.unescape(uri.path))
      target = File.join(target, 'index.html') if File.directory?(target)
      errors << [path, "broken internal resource #{value}"] unless File.file?(target)
      if node.name == 'img' && File.file?(target) && File.size(target) > 1_000_000
        errors << [path, "image exceeds 1 MB #{value}"]
      end
    rescue URI::InvalidURIError
      errors << [path, "invalid internal URL #{value}"]
    end
  end
end
errors << ['/', 'default home must be English'] unless pages['/index.html']&.at_css('html')&.[]('lang') == 'en'
errors << ['/tr/', 'Turkish home missing'] unless pages['/tr/index.html']&.at_css('html')&.[]('lang') == 'tr'
['/about/index.html', '/en/about/index.html'].each do |path|
  graph = JSON.parse(pages.fetch(path).at_css('script[type="application/ld+json"]').text).fetch('@graph')
  person = graph.find { |item| item['@type'] == 'Person' }
  profile = graph.find { |item| item['@type'] == 'ProfilePage' }
  errors << [path, 'profile identity missing'] unless person&.fetch('name') == 'Fatih Mehmet Arslan' && person['alternateName'] == 'fmarslan'
  errors << [path, 'profile must reference author'] unless profile&.dig('mainEntity', '@id') == person&.fetch('@id')
end
pages.each do |path, doc|
  next unless doc.at_css('.post-byline')
  expected_profile = doc.at_css('html')['lang'] == 'en' ? '/en/about/' : '/about/'
  errors << [path, 'author profile link missing'] unless doc.at_css('.post-byline a[rel="author"]')&.[]('href') == expected_profile
end
Dir.glob("#{root}/**/*.html").each do |file|
  doc = Nokogiri::HTML(File.read(file))
  refresh = doc.at_css('meta[http-equiv="refresh"]')
  next unless refresh
  target = refresh['content'].to_s.split(/url=/i, 2).last.to_s.strip
  begin
    uri = URI.parse(target)
    raise URI::InvalidURIError unless uri.scheme == 'https' && uri.host == 'fmarslan.com'
    target_path = uri.path.end_with?('/') ? uri.path + 'index.html' : uri.path
    target_doc = pages[target_path]
    errors << [file.delete_prefix(root), "redirect target missing or chained #{target}"] unless target_doc
    errors << [file.delete_prefix(root), 'redirect canonical mismatch'] unless doc.at_css('link[rel="canonical"]')&.[]('href') == target
  rescue URI::InvalidURIError
    errors << [file.delete_prefix(root), "invalid redirect #{target}"]
  end
end
errors << ['site', 'no articles checked'] if article_count.zero?
puts JSON.pretty_generate({pages: pages.size, articles: article_count, sitemap_urls: urls.size, errors: errors})
exit(errors.empty? ? 0 : 1)
