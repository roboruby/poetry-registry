# frozen_string_literal: true

# What a change in Poetry reaches in the catalog, read from the pages as
# the pilot host draws them. A proof made on one Poetry still holds on
# another for an item when a browser would be handed the same thing on
# both. The files a browser is handed as files are read by the file
# rules (script/poetry_reach.rb); what the server makes of the rest of
# Poetry (its Ruby, templates, translations, registries, manifests and
# rake files) is read here, by drawing each page on both and holding the
# two answers against each other:
#
# - each side is the repository as it is on disk, copied beside a Poetry
#   of its own (the commit the proof was made on, and Poetry as it is
#   now), with the stylesheet built there. The copies stand outside the
#   repository, under PORTS_DRAWN_ROOT (~/Library/Caches/poetry-ports
#   when it is not set);
# - a page is asked for with no browser (script/draw_pages.rb), in the
#   environment the proof starts the host in, once as a browser asks and
#   once as the scripts ask that read a page with no browser, with a
#   session of its own, one seed, one clock and one secret on every
#   side, so the same host on the same Poetry answers the same bytes
#   whenever it is asked;
# - what is kept of an answer (tmp/drawn, by Poetry) is its status, its
#   headers, a digest of its body and one of what the session holds. Of
#   the headers, the ones made for the one request keep their name alone
#   (the request's id, its times, the value of the cookie the session is
#   sealed in), and the ones made from the body (its length, its tag)
#   say so;
# - one part of the body is set aside: the script map, which is the
#   import map and the links that preload its scripts. It names every
#   pinned script by a stamp of its content, so it changes on every page
#   when any script does. It is kept pin by pin, each with the file it
#   is served from, and every difference in it must be a script Poetry's
#   change names: a pin whose stamp changed is a script that changed, a
#   pin that came is one that came, a pin that went is one that went, and
#   those scripts are the file rules' to read. Any other difference (a
#   pin under another name, a pin whose file did not change, a preload
#   that came or went alone, the preloads in another order) reaches
#   every item;
# - an item whose answers are the same on both is carried: the proof
#   holds, and the item owes poetry:check, which reads Ruby no page
#   exercises. An item whose answers differ is reached.
#
# A place the drawing does not look counts as every item, never as none.
# So the drawing answers for an item only while its pages are kept for
# both sides, drawn from the files the repository holds now (every file
# git does not ignore, short of the screenshots: the stylesheet under
# every page is built from the class names in all of them) and on the
# work Poetry's checkout holds now, answered 200 on both, and name no
# address the host would answer that was not drawn.
# A page names an address wherever its text holds one: in an attribute a
# browser follows, as a path or a query in quotes, as a path where a
# word starts, written whole with the host's name, or as a pin of its
# script map. An address is no question when it is an asset (the file
# rules read those, and the page names each by a stamp of its content),
# a file the host serves from public/ (the same file on both sides), or
# one no route of the host takes, while the host answers such an address
# the same way on both sides. Any other is an answer nobody drew: a link
# to the list of items, a page of a table, a frame that loads from the
# server.
#
# So is what an item asks a server for as it runs, wherever that can be
# read, for what it is answered then nobody drew: a stream its page
# opens; a form that names no address, which asks for the page again
# with what is filled in, where a route of the host takes the page's
# path the way the form is sent; a script that asks by itself (ASKS: it
# fetches, goes to another address, opens a connection), whether it is
# written in the page, in a script of the item or of an item it builds
# on, in a script of the host's that is no item's, or in the item's
# probe; and a probe that holds an address the host answers, other than
# the item's own as they are drawn. A page that reads the database is
# left out the same way, for the pages are drawn on a database with no
# row, and what the page shows of a row is not drawn. Where the drawing
# does not answer (for one item, or for all: a side that does not start,
# other layers before the routes or one that is Poetry's own, a folder
# served that the file rules do not read), the answer is the file rules'
# alone, as it is without any drawing.
#
# What the drawing cannot see at all is said here so nobody takes it for
# seen. The scripts that are Poetry's own and the libraries' ask a
# server too, and every page is handed them: they are taken to ask where
# a page says (an address in an attribute, a form, a stream's element),
# which is read above, so one that puts an address together by itself
# is not seen, and neither is a way of asking that ASKS does not list.
# A page is drawn at one moment with one seed, so what it shows only at
# another hour or on another draw of a number is not compared. And a
# page is asked for with the headers named here: a host that answers
# another browser another way is not asked as that one.
require_relative "catalog"
require "cgi"
require "rbconfig"
require "uri"
require "zlib"

module DrawnReach
  module_function

  # The form the drawings are kept in: one kept in another is not read.
  FORM = "3"
  # What every page is asked for with, on every side.
  HOST = "localhost"
  SEED = 2_141
  CLOCK = [ 2100, 6, 15, 12, 0, 0 ].freeze
  SECRET = "one secret for the pages drawn to be compared, the same on every side".unpack1("H*")
  # Who asks for a page in a proof, each with the headers it sends: the
  # browser, and the scripts that read a page with no browser to save it
  # and to see that the host is up (script/export_demos,
  # script/axe_registry).
  ASKERS = {
    "a browser" => { "HTTP_ACCEPT" => "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8",
                     "HTTP_USER_AGENT" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) " \
                                          "HeadlessChrome/140.0.0.0 Safari/537.36" },
    "a script" => { "HTTP_ACCEPT" => "*/*", "HTTP_USER_AGENT" => "Ruby", "HTTP_ACCEPT_ENCODING" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3" }
  }.freeze
  # The names the host goes by on the machine it runs on.
  LOCAL = %w[localhost 127.0.0.1 0.0.0.0 ::1 [::1]].freeze
  # The headers made for the one request: its id and how long it took.
  PER_REQUEST = %w[x-request-id x-runtime server-timing].freeze
  # A header made from the body, as it is kept.
  OF_THE_BODY = "of the body"
  # The script map in a page: the import map, and a link that preloads
  # one of its scripts.
  IMPORTMAP = %r{(<script\b[^>]*\btype=["']importmap["'][^>]*>)(.*?)(</script>)}m
  PRELOAD = %r{[ \t]*<link\b[^>]*\brel=["']modulepreload["'][^>]*>\n?}
  HREF = /(\bhref=)(["'])(.*?)\2/
  # The attributes a browser reads an address from, and a path in quotes
  # anywhere else in a page (the quotes as written, or as an attribute
  # holds them).
  ADDRESSED = /(?<=\s)(?:href|src|action|formaction|poster|data|cite|ping|manifest|background|xlink:href)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`&][^\s"'=<>`]*))/i
  SEVERAL = /(?<=\s)(?:srcset|imagesrcset)\s*=\s*(?:"([^"]*)"|'([^']*)')/i
  QUOTED = %r{(?:["'`]|&quot;|&\#39;|&\#x27;)(/(?!/)[^"'`\s<>&]*(?:&amp;[^"'`\s<>&]*)*)(?=["'`]|&quot;|&\#39;|&\#x27;)}
  # A path where a word starts, anywhere in a text: in prose, in a
  # script, after url( or after an equals sign.
  WORD = %r{(?<![\w.:/~@$-])/(?!/)[\w~%.+-][^\s"'`<>()\[\]{}\\,;|^&]*}
  # An address written whole that names the host, anywhere in a text.
  WHOLE = %r{\b(?:https?|wss?)://(?:localhost|127\.0\.0\.1|0\.0\.0\.0|\[::1\])(?::\d+)?(/[^\s"'`<>()\[\]{}\\,;|^&]*)?}i
  # A query in quotes, which asks for the page it stands in again.
  QUERIED = %r{(?:["'`]|&quot;|&\#39;|&\#x27;)(\?[\w\[\]%.-]+=[^"'`\s<>&]*(?:&amp;[^"'`\s<>&]*)*)(?=["'`]|&quot;|&\#39;|&\#x27;)}
  # An element that asks the host for a stream as the page loads, and names no address for it.
  STREAM = /<turbo-(?:cable-)?stream-source\b/i
  # A form as its tag opens, the address it names, the one way it is
  # sent that asks no server, the way that writes, and a button that
  # says for itself how the form is sent.
  FORMED = /<form\b(?:[^>"']|"[^"]*"|'[^']*')*>/i
  SENT_TO = /\saction\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+))/i
  CLOSES = /\smethod\s*=\s*["']?dialog\b/i
  POSTS = /\smethod\s*=\s*["']?post\b/i
  BY_BUTTON = /\sformmethod\s*=/i
  # How a request reads, and how it writes: a form that posts may be
  # sent as any of these, by a field that names another.
  READS = %w[GET].freeze
  WRITES = %w[POST PUT PATCH DELETE].freeze
  # How a script asks a server for something as it runs, wherever it is
  # written: it fetches, goes to another address, opens a window or a
  # connection. A form a script sends goes where the page says, and is
  # read there. A location set to a bare number in a list is where a
  # shader lays a value out, and no address.
  ASKS = /Turbo\.visit|\blocation\b(?:\.\w+)?\s*=(?!=)(?!\s*\d+\s*[,)])|\blocation\.(?:assign|replace|reload)\b|\bfetch\s*\(|XMLHttpRequest|sendBeacon|
          window\.open|new\s+(?:WebSocket|EventSource)|\b(?:get|create)Consumer\b/x
  # A script, by where it stands in a host.
  SCRIPT = /\.m?js\z/
  # The folders of a gem whose files a browser is handed as files, and
  # the generators, which write a host and draw no page: the file rules
  # read these. The rest of a gem the host loads acts on a proof through
  # what the server sends, which is drawn.
  HANDED = %r{\A(?:app/(?:javascript|assets)|(?:lib|vendor)/assets|vendor/javascript|dist)/|\Alib/generators/}
  # What of the repository no page is drawn from: an item's screenshot.
  # Every other file git does not ignore is: the stylesheet under every
  # page is built from the class names in all of them, prose and tests
  # too, and the script map names every script.
  APART = %r{\Aregistry/items/[^/]+/screenshot\.webp\z}
  # How the frame marks a layer of the host's that is Poetry's own.
  OWN = " (Poetry's own)"
  # How a folder is copied whole: as a clone where the disk makes one.
  COPY = RUBY_PLATFORM.include?("darwin") ? %w[cp -cR] : %w[cp -R]

  # What the drawing says of the items of one Poetry: the items whose
  # pages are the same on both sides, those whose pages differ and those
  # it does not answer for, each with why, and why every item is reached
  # when the script map differs in a way Poetry's change does not name.
  Answer = Struct.new(:same, :differs, :unknown, :every, keyword_init: true)

  # Forgets what was read, for a run that changes the repository as it goes.
  def forget = instance_variables.each { remove_instance_variable(_1) }

  # Where the drawings of the pages on one Poetry are kept.
  def kept(stamp) = File.join(Catalog::ROOT, "tmp/drawn", "#{stamp}.json")

  # Where the copies stand that the pages are drawn from: one folder for
  # each repository that draws, and in it one for each Poetry.
  def cache
    root = ENV.fetch("PORTS_DRAWN_ROOT") { File.join(Dir.home, "Library/Caches/poetry-ports") }
    File.join(root, "#{File.basename(Catalog::ROOT)}-#{Catalog.digest(Catalog::ROOT)[0, 8]}")
  end

  # The files of the repository under +root+ as they are on disk: the
  # ones git holds and the new ones it does not ignore, short of what is
  # kept of the drawings themselves. nil where git cannot say.
  def listed(root = Catalog::ROOT)
    out, status = Open3.capture2("git", "-C", root, "ls-files", "-co", "--exclude-standard", "-z", err: File::NULL)
    out.split("\0").select { !_1.start_with?("tmp/drawn/") && File.file?(File.join(root, _1)) }.sort if status.success?
  end

  # What the pages of the repository under +root+ are drawn from, of its
  # +files+: one digest of all of them, with the form the drawings are
  # kept in and the Ruby that draws. A page is drawn from its item's
  # files and the host's own, and every page stands in what is made of
  # all the files together, so a drawing is kept for the files exactly
  # as they were.
  def inputs(root, files)
    drawn_from = files.grep_v(APART).map { "#{_1} #{Catalog.file_digest(File.join(root, _1))}" }
    Catalog.digest([ FORM, RUBY_VERSION, *drawn_from ].join("\n"))[0, 16]
  end

  # What the pages are drawn from as the repository is now; nil where
  # git cannot list its files.
  def on_disk
    return @on_disk if defined?(@on_disk)

    files = listed
    @on_disk = files && inputs(Catalog::ROOT, files)
  end

  # The addresses the pilot host draws for an item: its demo, and the
  # page it shares with others where it keeps one, on a document of its
  # own. +root+ is the repository the item is read in.
  def addresses(name, root = Catalog::ROOT)
    together = File.file?(File.join(root, "registry/items", name, "together.html.erb"))
    [ "/items/#{name}", ("/items/#{name}/together?document=drawn" if together) ].compact
  end

  # The pages a proof asks the host for, for an item: each of its
  # addresses, by each of those who ask.
  def asked(name, root = Catalog::ROOT) = addresses(name, root).product(ASKERS.keys)

  # Reads one answer of the host into what is kept of it. +host+ says of
  # a path whether the host serves it as a file (serves?), whether a
  # route of the host takes it, by any verb or by one of those given
  # (answers?), which file an asset is served
  # from (source), and the name of the cookie that holds the session
  # (cookie). +as+ is who asked. Returns what is kept of the page and its
  # script map.
  def read(address, status, headers, body, host, as: ASKERS.keys.first)
    maps = []
    rest = body.gsub(IMPORTMAP) do
      maps << $2
      "#{$1}#{$3}"
    end
    preloads = []
    rest = rest.gsub(PRELOAD) do |link|
      preloads << link.strip
      ""
    end
    kept = headers.to_h { |name, value| [ name.to_s.downcase, Array(value).join("\n") ] }
    hinted = []
    kept = kept.sort.to_h do |name, value|
      value = case name
      when *PER_REQUEST then ""
      when "set-cookie" then value.split("\n").map { |cookie| cookie.sub(/\A(#{Regexp.escape(host.cookie.to_s)})=[^;]*/) { "#{$1}=" } }.join("\n")
      when "etag" then value == %(W/"#{Digest::SHA256.hexdigest(body)[0, 32]}") ? OF_THE_BODY : value
      when "content-length" then value == body.bytesize.to_s ? OF_THE_BODY : value
      when "link"
        links = value.split(/,\s*(?=<)/)
        hinted, links = links.partition { _1.match?(/;\s*rel="?modulepreload"?/) }
        links.join(", ")
      else value
      end
      [ name, value ]
    end
    map = script_map(maps, preloads, hinted, host)
    page = { "address" => address, "as" => as, "status" => status.to_i, "headers" => kept, "body" => Catalog.digest(rest),
             "map" => Catalog.digest(JSON.generate(map))[0, 16], "unseen" => unseen(address, rest, host, map["sources"].keys) }
    [ page, map ]
  end

  # The script map of a page as it is kept: each pin with the path it is
  # served at, what else the import map holds, the paths preloaded, by a
  # link in the page or by one in a header, how such a link is written
  # apart from its path, and the file each path is served from.
  def script_map(maps, preloads, hinted, host)
    json = maps.size == 1 ? (JSON.parse(maps.first) rescue nil) : nil
    paths = preloads.map { _1[HREF, 3].to_s } + hinted.map { _1[/\A<([^>]*)>/, 1].to_s }
    map = if json.is_a?(Hash) && json["imports"].is_a?(Hash)
      { "imports" => json["imports"].transform_values(&:to_s).sort.to_h, "rest" => JSON.generate(json.except("imports").sort.to_h) }
    else
      { "imports" => {}, "rest" => maps.join("\n") }
    end
    shapes = preloads.map { |link| link.sub(HREF) { "#{$1}#{$2}#{$2}" } } + hinted.map { _1.sub(/\A<[^>]*>/, "<>") }
    map.merge("preloads" => paths, "shapes" => shapes.uniq.sort,
              "sources" => (map["imports"].values + paths).uniq.sort.to_h { [ _1, host.source(_1) ] })
  end

  # The addresses +body+ names that the host would answer and nobody
  # drew: what is neither a file the host serves nor a path none of its
  # routes takes, among the addresses in the attributes a browser
  # follows, the paths in quotes, the paths where a word starts, the
  # queries in quotes, the addresses written whole that name the host and
  # the +pinned+ paths of the script map. The text is read as it is
  # written and as a browser reads its attributes (&quot; for a quote),
  # with a slash a script wrote as \/ read as one. An address that
  # cannot be read is one of them. So is what the page asks for as it
  # runs, said in words after the addresses: a script written in it that
  # asks a server, a form that names no address, a stream it opens.
  def unseen(address, body, host, pinned = [])
    asked = pinned.filter_map { on_host(address, _1) }
    texts = [ body, CGI.unescapeHTML(body) ].uniq.map { _1.gsub("\\/", "/") }
    texts.each do |text|
      named = text.scan(ADDRESSED).map { _1.compact.first.to_s }
      named += text.scan(SEVERAL).flat_map { |found| found.compact.first.to_s.split(",").map { _1.strip.split(/\s+/).first.to_s } }
      named += text.scan(QUERIED).flatten
      asked += named.filter_map { on_host(address, CGI.unescapeHTML(_1)) }
      asked += text.scan(QUOTED).map { CGI.unescapeHTML(_1.first) }
      asked += text.scan(WORD)
      asked += text.scan(WHOLE).map { _1.first || "/" }
    end
    runs = []
    word = texts.filter_map { asking(_1) }.first
    runs << "a script that asks a server for something as it runs (#{word})" if word
    runs << "a form that names no address" if body.scan(FORMED).any? { |form| again?(form, body, address[/\A[^?#]*/], host) }
    runs << "a stream from the server" if body.match?(STREAM)
    asked.uniq.sort.reject { settled?(_1, host) } + runs
  end

  # The way +text+ asks a server for something by script, as it is
  # written there; nil when it holds none.
  def asking(text) = text[ASKS]&.sub(/\s*[(=]\z/, "")&.gsub(/\s+/, " ")

  # Whether a form sent to +action+ names no address of its own: none at
  # all, or a place in the page, so it asks for the page it stands in.
  def nowhere?(action) = action.to_s.strip.then { _1.empty? || _1.start_with?("#") }

  # Whether +form+, in the +body+ of the page at +path+, asks the host
  # for that page again with what is filled in: it names no address of
  # its own, and a route of the host takes the page's path the way the
  # form is sent (read, or written when it posts; either way where a
  # button says how for itself). Sent a way no route takes, it asks for
  # a path no route takes.
  def again?(form, body, path, host)
    return false if form.match?(CLOSES) || !nowhere?(form.match(SENT_TO)&.captures&.compact&.first)

    sent = form.match?(POSTS) ? WRITES : READS
    host.answers?(path, body.match?(BY_BUTTON) ? READS + WRITES : sent)
  rescue StandardError
    true
  end

  # Whether what the host answers at +target+ is no question: a file it
  # serves, or a path none of its routes takes, with or without what
  # ends a sentence after it.
  def settled?(target, host)
    path = target[/\A[^?#]*/]
    return false unless path.start_with?("/")

    host.serves?(path) || [ path, path.sub(/[.:!*]+\z/, "") ].uniq.none? { !_1.empty? && host.answers?(_1) }
  rescue StandardError
    false
  end

  # The path and query +value+ asks the host for when it stands in the
  # page at +address+; nil when it asks the host for nothing (another
  # site, a place in the same page, mail, data).
  def on_host(address, value)
    value = value.strip
    return if value.empty? || value.start_with?("#")

    scheme = value[/\A([a-z][a-z0-9+.-]*):/i, 1]
    return if scheme && !%w[http https ws wss].include?(scheme.downcase)

    uri = URI.join("http://#{HOST}#{address}", value)
    [ uri.path, uri.query ].compact.join("?") if LOCAL.include?(uri.host)
  rescue URI::Error
    value
  end

  # What the item +name+ asks a server for as it runs, past what its
  # pages say, each with where: the paths its probe holds that a route
  # of the host takes, short of the item's own addresses as they are
  # drawn (a probe that writes an address with what it works out as it
  # runs, a document of its own or a user, goes to a page nobody drew);
  # a way of asking by script in its probe; and one in a script of the
  # item, of an item it builds on, or of the host's that is no item's.
  def asks(name, root, host)
    found = []
    probe = File.join(root, "registry/items", name, "probe.rb")
    if File.file?(probe)
      drawn = addresses(name, root)
      text = File.read(probe).gsub("\\/", "/")
      gone = (text.scan(WORD) + text.scan(WHOLE).map { _1.first || "/" }).uniq.sort.reject { drawn.include?(_1) || settled?(_1, host) }
      found += gone.map { "its probe goes to #{_1}, which the host answers and nobody drew" }
      found << "its probe asks a server for something as it runs (#{asking(text)}), and nobody drew what it is answered" if asking(text)
    end
    built_on(name).each do |item|
      word = Dir.glob("registry/items/#{item}/files/**/*", base: root).grep(SCRIPT).sort.filter_map { asking(File.read(File.join(root, _1))) }.first or next
      found << "a script of #{item == name ? "its own" : "an item it builds on"} asks a server for something as it runs (#{word}), and nobody drew what it is answered"
    end
    word = unowned(root).filter_map { asking(File.read(File.join(root, _1))) }.first
    found << "a script of the host's that every page is handed asks a server for something as it runs (#{word}), and nobody drew what it is answered" if word
    found.uniq
  end

  # The item +name+ and the items it builds on or shows, directly or
  # through another.
  def built_on(name)
    found = [ name ]
    found.each { |item| Catalog.needs(item).each { found << _1 unless found.include?(_1) } }
    found
  end

  # The scripts the host under +root+ holds that are no item's.
  def unowned(root)
    (@unowned ||= {})[root] ||= Dir.glob("{app,vendor}/javascript/**/*", base: root).grep(SCRIPT).reject { Catalog.owners.key?(_1) }.sort
  end

  # What is kept of the pages drawn on the Poetry +stamp+ names, when it
  # is kept in the form read here.
  def side(stamp)
    (@sides ||= {}).fetch(stamp) do
      kept = File.file?(kept(stamp)) ? (JSON.parse(File.read(kept(stamp))) rescue nil) : nil
      @sides[stamp] = kept if kept.nil? || kept["form"] == FORM
    end
  end

  # What the drawings say of the items +held+, proven on the Poetry
  # +stamp+ names, now that the host runs the Poetry +now+ names.
  # +changed+ is what changed in Poetry between the two, each file with
  # how (A for one that came, D for one that went, M for one that
  # changed). Returns an Answer, or a line saying why the drawing does
  # not answer for any of them.
  def answer(stamp, held, changed, now: Catalog.poetry)
    was, is = side(stamp), side(now)
    missing = [ (stamp unless was), (now unless is) ].compact
    return "their pages are not drawn on #{missing.join(" and ")}" if missing.any?
    return "git cannot list the files the host has now" unless on_disk

    [ [ stamp, was ], [ now, is ] ].each do |at, kept|
      return "the pages drawn on #{at} were not made: #{kept["failed"]}" if kept["failed"]
      return "the pages drawn on #{at} were drawn from other files than the host has now" unless kept["from"] == on_disk

      apart = kept.dig("frame", "served").to_a.reject { "#{_1.split("/", 3)[2]}/".match?(HANDED) }
      return "Poetry at #{at} serves files from #{apart.first}, which the file rules do not read as files" if apart.any?

      own = kept.dig("frame", "stack").to_a.find { _1.end_with?(OWN) }
      return "on #{at} a request passes #{own} before the host's routes, and what that answers is not drawn" if own
    end
    return "Poetry's checkout holds other work than the pages on #{now} were drawn on" unless is["work"] == work
    %w[stack nowhere].each do |part|
      next if was.dig("frame", part) == is.dig("frame", part)

      return "the host is built of other middleware on #{stamp} than on #{now}" if part == "stack"
      return "the host answers a path none of its routes takes otherwise on #{stamp} than on #{now}"
    end

    answer = Answer.new(same: [], differs: {}, unknown: {}, every: nil)
    told = {}
    held.each do |name|
      verdict, why = compare(name, [ stamp, was ], [ now, is ]) do |before, after|
        told.fetch([ before, after ]) { told[[ before, after ]] = explained(was["maps"][before], is["maps"][after], changed) }
      end
      case verdict
      when :same then answer.same << name
      when :differs then answer.differs[name] = why
      when :every then answer.every ||= why
      else answer.unknown[name] = why
      end
    end
    answer
  end

  # A digest of the work in Poetry's checkout that is in no commit and
  # that the name of the Poetry the host runs does not tell apart: the
  # new files git does not ignore, as they are now.
  def work
    out, status = Open3.capture2("git", "-C", Catalog::POETRY_ROOT, "ls-files", "--others", "--exclude-standard", "-z", err: File::NULL)
    return "" unless status.success?

    Catalog.digest(out.split("\0").sort.map { "#{_1} #{Catalog.file_digest(File.join(Catalog::POETRY_ROOT, _1))}" }.join("\n"))[0, 16]
  end

  # Whether a browser is handed the same thing for +name+ on both sides:
  # :same, :differs with what differs, :unknown with why the drawing does
  # not answer (a page that is missing or answers an error, an address it
  # names or something it asks for as it runs that nobody drew), or
  # :every with why the script map reaches every item. The
  # block says of two script maps whether Poetry's change names every
  # difference between them.
  def compare(name, (stamp, was), (now, is))
    pages = [ [ stamp, was ], [ now, is ] ].map do |at, kept|
      page = kept["pages"][name] or return [ :unknown, "its page is not drawn on #{at}" ]
      return [ :unknown, "its page could not be drawn on #{at} (#{page["failed"]})" ] if page["failed"]
      return [ :unknown, page["asks"].first ] if page["asks"].to_a.any?
      return [ :unknown, "not every page a proof asks for is drawn on #{at}" ] unless page["drawn"].map { _1.values_at("address", "as") } == asked(name)

      page["drawn"]
    end
    pages.each_with_index do |drawn, index|
      drawn.each do |page|
        at = index.zero? ? stamp : now
        return [ :unknown, "#{page["address"]} answers #{page["status"]} on #{at}" ] unless page["status"] == 200
        first = page["unseen"].first or next
        return [ :unknown, "its page holds #{first}, and nobody drew what it is answered" ] if first.start_with?("a ")

        return [ :unknown, "names #{first}, which the host answers and nobody drew" ]
      end
    end
    pages.transpose.each do |before, after|
      header = (before["headers"].keys | after["headers"].keys).find { before["headers"][_1] != after["headers"][_1] }
      return [ :differs, "the header #{header} differs" ] if header
      return [ :differs, "the page differs" ] unless before["body"] == after["body"]
      return [ :differs, "what the session holds differs" ] unless before["session"] == after["session"]
      next if before["map"] == after["map"]

      unnamed = yield(before["map"], after["map"])
      return [ :every, unnamed ] if unnamed
    end
    [ :same ]
  end

  # What in the difference between two script maps no script of Poetry's
  # change accounts for; nil when the change names all of it. A pin whose
  # path differs must be served from one file of Poetry on both sides,
  # and that file must have changed; a pin on one side alone must be a
  # file that came or went; a pin both sides hold must be preloaded on
  # both or on neither; and what is preloaded besides, in the order it
  # is, must be the same on both.
  def explained(was, is, changed)
    return "a page's script map is not kept" unless was && is
    return "the import map differs in more than its pins" unless was["rest"] == is["rest"]
    return "the links that preload a script are written another way" unless was["shapes"] == is["shapes"]

    # What each side preloads, in its order: a pin by its names, anything else by its path. Short of the pins one side
    # alone holds, which are looked at below, the two must be one list.
    both = (was["imports"].keys & is["imports"].keys).to_set
    preloaded = [ was, is ].map do |map|
      pins = map["imports"].group_by(&:last).transform_values { |found| found.map(&:first).sort }
      map["preloads"].filter_map { |path| pins[path] ? pins[path].select { both.include?(_1) }.then { _1 unless _1.empty? } : path }
    end
    unless preloaded.first == preloaded.last
      one = ((preloaded.first - preloaded.last) + (preloaded.last - preloaded.first)).first
      return "the pin #{one.first} is preloaded on one side alone" if one.is_a?(Array)
      return "#{one} is preloaded on one side alone and is no pin" if one

      return "the scripts are preloaded in another order"
    end
    (was["imports"].keys | is["imports"].keys).sort.each do |pin|
      before, after = was["imports"][pin], is["imports"][pin]
      if before && after
        next if before == after

        from, to = was["sources"][before], is["sources"][after]
        file = from.to_s[/\Apoetry:(.+)\z/, 1]
        next if file && from == to && changed[file] == "M"

        return "the pin #{pin} changed and no script of Poetry's change is served under it"
      else
        file = (before ? was["sources"][before] : is["sources"][after]).to_s[/\Apoetry:(.+)\z/, 1]
        next if file && changed[file] == (before ? "D" : "A")

        return "the pin #{pin} #{before ? "went" : "came"} and no script of Poetry's change #{before ? "went" : "came"} with it"
      end
    end
    nil
  end

  # Whether a file of Poetry is one a browser is handed as a file, or one
  # that draws no page, which the file rules read; +loaded+ are the gems
  # the pilot host loads. The rest of what those gems hold, and of the
  # gem that gathers them, is what the drawing answers for.
  def handed?(file, loaded)
    found = file.match(%r{\Agems/([^/]+)/(.+)\z})
    return !(file == "poetry.gemspec" || file.start_with?("lib/")) unless found

    !loaded.include?(found[1]) || found[2].match?(HANDED)
  end

  # Draws what is missing of +groups+ (the items to draw, by the Poetry
  # they were proven on) and of the same items on the Poetry the host
  # runs now, +jobs+ pages at a time, and keeps it. A side kept from the
  # files the repository still holds, every one of them, is not drawn
  # again, short of the pages it lacks. One run draws at a time. Says
  # what it does through the block.
  def draw(groups, jobs:, &say)
    now = Catalog.poetry
    on_disk or raise "#{Catalog::ROOT} is no checkout git can list"
    FileUtils.mkdir_p(cache)
    alone = File.open(File.join(cache, "drawing"), File::RDWR | File::CREAT)
    raise "another run is drawing the pages of #{Catalog::ROOT}" unless alone.flock(File::LOCK_EX | File::LOCK_NB)

    sides = groups.merge(now => groups.values.flatten.uniq.sort) { |_, held, all| (held | all).sort }
    made = sides.map do |stamp, names|
      kept = side(stamp)
      fresh = kept && !kept["failed"] && kept["from"] == on_disk && (stamp != now || kept["work"] == work)
      wanted = names.reject { fresh && kept["pages"][_1] && !kept["pages"][_1]["failed"] }
      if wanted.empty?
        say.("#{stamp}: the pages of its #{names.size} items are kept as drawn from the files as they are")
        next true
      end
      draw_side(stamp, wanted, (fresh ? kept : nil), today: stamp == now, jobs: jobs, &say)
    end
    forget
    made.all?
  ensure
    alone&.close
  end

  # Draws the pages of +names+ on one Poetry and keeps them, with what of
  # +kept+ still stands. A side that cannot be made is kept as failed,
  # with why, and answers for no item.
  def draw_side(stamp, names, kept, today:, jobs:, &say)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    took = -> { (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round }
    root = File.join(cache, stamp)
    ports, out = File.join(root, "ports"), File.join(root, "out")
    files = snapshot(stamp, root, today: today)
    FileUtils.mkdir_p(out)
    Dir[File.join(out, "{frame.json,names,pages-*}")].each { File.delete(_1) }
    from = inputs(ports, files)
    untracked = today ? work : nil
    failed = lambda do |why|
      write(stamp, "form" => FORM, "poetry" => stamp, "from" => from, "failed" => why)
      say.("#{stamp}: not drawn, #{why}")
      false
    end
    environment = outside(root)
    run = lambda do |*command|
      output, status = Open3.capture2e(environment, *command, chdir: ports, unsetenv_others: true)
      [ status.success?, output ]
    end

    built, output = run.(RbConfig.ruby, "bin/rails", "tailwindcss:build")
    return failed.("the host does not build its stylesheet there (#{output.lines.last(3).join(" ").strip[0, 300]})") unless built

    say.("#{stamp}: copied and its stylesheet built in #{took.call} s")
    left = {}
    frame = nil
    6.times do
      ran, output = run.(RbConfig.ruby, "script/draw_pages.rb", "frame", File.join(out, "frame.json"))
      return failed.("the host does not start there (#{output.lines.last(3).join(" ").strip[0, 300]})") unless ran

      frame = JSON.parse(File.read(File.join(out, "frame.json")))
      break if frame["unloaded"].empty?

      # A component that does not load on this Poetry stops every page: it is left out, and the items it belongs to are not drawn.
      frame["unloaded"].each do |folder, why|
        left[folder] = why
        FileUtils.rm_rf(File.join(ports, folder))
      end
      frame = nil
    end
    return failed.("its components do not load there (#{left.values.first})") unless frame

    owners = files.filter_map { |file| (found = file.match(%r{\Aregistry/items/([^/]+)/files/(.+)\z})) && [ found[2], found[1] ] }.to_h
    out_of = left.to_h { |folder, why| [ owners.find { |file, _| file.start_with?("#{folder}/") }&.last, why ] }
    out_of = Catalog.affected(out_of.keys.compact).to_h { |name| [ name, out_of[name] || "it stands on a component that does not load there" ] }
    say.("#{stamp}: #{left.size} of the host's components do not load there, so #{out_of.size} items are not drawn") if left.any?

    drawing = names - out_of.keys
    File.write(File.join(out, "names"), drawing.join("\n"))
    jobs = [ jobs, drawing.size ].min
    pids = jobs.times.map do |slice|
      Process.spawn(environment, RbConfig.ruby, "script/draw_pages.rb", "pages", File.join(out, "names"), File.join(out, "pages-#{slice}.jsonl"),
                    slice.to_s, jobs.to_s, chdir: ports, unsetenv_others: true, %i[out err] => File.join(out, "pages-#{slice}.log"))
    end
    begin
      pids.each { Process.wait(_1) }
    ensure
      pids.each { Process.kill("TERM", _1) rescue nil }
    end

    drawn = Dir[File.join(out, "pages-*.jsonl")].flat_map { |file| File.readlines(file).filter_map { JSON.parse(_1) rescue nil } }
    return failed.("Poetry's checkout changed while its pages were drawn") if today && (Catalog.poetry(fresh: true) != stamp || work != untracked)

    still = kept && kept["frame"] == frame ? kept : { "pages" => {}, "maps" => {} }
    pages = still["pages"].slice(*Catalog.names)
    maps = still["maps"].dup
    out_of.each { |name, why| pages[name] = { "failed" => why } if names.include?(name) }
    drawn.each do |line|
      maps.merge!(line["maps"])
      pages[line["name"]] = line.slice("drawn", "failed", "asks")
    end
    used = pages.values.flat_map { |page| page.fetch("drawn", []).map { _1["map"] } }.to_set
    write(stamp, "form" => FORM, "poetry" => stamp, "from" => from, "work" => untracked, "frame" => frame, "maps" => maps.slice(*used),
                 "pages" => pages.sort.to_h)
    missed = drawing - drawn.map { _1["name"] }
    say.("#{stamp}: the pages of #{drawn.size} items drawn by #{jobs} at a time, #{took.call} s in all#{", #{missed.size} not drawn" if missed.any?}")
    missed.empty?
  end

  def write(stamp, kept)
    FileUtils.mkdir_p(File.dirname(kept(stamp)))
    File.write(kept(stamp), JSON.generate(kept))
    @sides&.delete(stamp)
  end

  # What a host started for the drawing is given: what this script was
  # started with, short of the bundle it runs in and of whatever names
  # another Poetry, another environment or another database, so the copy
  # finds the Poetry beside it.
  def outside(root)
    given = defined?(Bundler) ? Bundler.unbundled_env : ENV.to_h
    given.except("POETRY_ROOT", "BUNDLE_GEMFILE", "RAILS_ENV", "RACK_ENV", "DATABASE_URL", "PILOT_HOST", "SECRET_KEY_BASE")
         .merge("RAILS_ENV" => "development", "TZ" => "UTC", "BOOTSNAP_CACHE_DIR" => File.join(root, "bootsnap"))
  end

  # Copies the repository as it is on disk to +root+/ports, with Poetry
  # beside it as the Gemfile looks for it: the checkout itself for the
  # Poetry the host runs now, and for another its commit, written out.
  # Returns the files copied.
  def snapshot(stamp, root, today:)
    ports, poetry = File.join(root, "ports"), File.join(root, "poetry")
    files = listed or raise "#{Catalog::ROOT} is no checkout git can list"
    FileUtils.rm_rf(ports)
    FileUtils.mkdir_p(ports)
    files.group_by { _1.split("/").first }.each do |top, under|
      if under.size < 50
        under.each do |file|
          FileUtils.mkdir_p(File.dirname(File.join(ports, file)))
          FileUtils.cp(File.join(Catalog::ROOT, file), File.join(ports, file), preserve: true)
        end
      else
        system(*COPY, File.join(Catalog::ROOT, top), File.join(ports, top), exception: true)
      end
    end
    wanted = files.to_set
    Dir.glob("**/*", File::FNM_DOTMATCH, base: ports).each do |file|
      path = File.join(ports, file)
      File.delete(path) if !wanted.include?(file) && (File.symlink?(path) || File.file?(path))
    end

    commit = File.join(root, "poetry.commit")
    if today
      File.symlink?(poetry) ? File.delete(poetry) : FileUtils.rm_rf(poetry)
      FileUtils.rm_f(commit)
      File.symlink(File.realpath(Catalog::POETRY_ROOT), poetry)
    elsif !(File.directory?(poetry) && !File.symlink?(poetry) && File.file?(commit) && File.read(commit) == stamp)
      File.symlink?(poetry) ? File.delete(poetry) : FileUtils.rm_rf(poetry)
      FileUtils.mkdir_p(poetry)
      written = Open3.pipeline([ "git", "-C", Catalog::POETRY_ROOT, "archive", "--format=tar", stamp, err: File::NULL ],
                               [ "tar", "-x", "-C", poetry, err: File::NULL ])
      raise "Poetry's checkout does not hold #{stamp}" unless written.all?(&:success?)

      File.write(commit, stamp)
    end
    files
  end

  # Lets go of what is kept, and of the copies, for every Poetry but
  # +stamps+. The file a run takes its turn with stays: another run may
  # hold it.
  def prune(stamps)
    Dir[File.join(Catalog::ROOT, "tmp/drawn", "*.json")].reject { stamps.include?(File.basename(_1, ".json")) }.each { File.delete(_1) }
    Dir[File.join(cache, "*")].select { File.directory?(_1) }.reject { stamps.include?(File.basename(_1)) }.each do |root|
      poetry = File.join(root, "poetry")
      File.delete(poetry) if File.symlink?(poetry)
      FileUtils.rm_rf(root)
    end
  end
end
