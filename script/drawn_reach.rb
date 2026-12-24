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
#   of its own, with the stylesheet built there: the commit the proof
#   was made on, written out by git, and Poetry as it is now, which is a
#   copy of its checkout taken once (what git holds of it, the new files
#   git does not ignore, the ones it ignores that a host reads,
#   Catalog.left, and the empty folders a host asks for,
#   Catalog.hollow). No page is drawn from the checkout itself, which
#   other work may change and change back while the pages are drawn; and
#   each copy is read by git before a page is drawn from it: the one of
#   today for the name and the work it gives Poetry, which must be the
#   ones the run began on, and the one of a commit for that commit and
#   nothing else, each time it is used again. A copy that holds a link
#   leading out of it is not drawn from, and neither is a checkout
#   that holds a repository of its own, of which git lists no file.
#   The copies stand outside the repository, under PORTS_DRAWN_ROOT
#   (~/Library/Caches/poetry-ports when it is not set);
# - a page is asked for with no browser (script/draw_pages.rb), in the
#   environment the proof starts the host in, with a session of its own
#   and one secret on every side, and alone (script/drawn_alone.rb): the
#   clock stopped, what is drawn by chance drawn from a seed, and every
#   way out refused where it is taken (a connection, the machine's own
#   addresses too, a lookup, a datagram, a process, a socket that
#   waits to be asked, a Ractor), so that no drawing leans on a
#   service or is counted by one. So the same host on the same Poetry
#   answers the same bytes whenever it is asked;
# - a page is asked for in four ways (WAYS): as a browser asks and as
#   the scripts ask that read a page with no browser, and as a browser
#   again at another moment (another year, month, day, weekday and hour)
#   and on another draw (another seed). Each moment and each draw has
#   processes of its own, which stand there from before the host is
#   loaded;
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
# - an item whose answers are the same on both, in each of the four
#   ways, is carried: the proof holds, and the item owes poetry:check,
#   which reads Ruby no page exercises. An item whose answers differ in
#   any of them is reached.
#
# A place the drawing does not look counts as every item, never as none.
# So the drawing answers for an item only while its pages are kept for
# both sides, each under the name of the Poetry it is read for, drawn
# from the files the repository holds now (every file git does not
# ignore, short of the screenshots: the stylesheet under every page is
# built from the class names in all of them) and on the work Poetry's
# checkout holds now, answered 200 on both, and name no address the host
# would answer that was not drawn. Pages kept from one run are carried
# into the next only beside pages drawn from the same files, in the
# same frame and on the same work.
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
# row, and what the page shows of a row is not drawn. A body the host
# sends packed is not read for what it names, and is left out too.
#
# Two moments and two draws are not every moment and every draw. So the
# drawing does not answer for an item whose page is known to show the
# clock, chance or what a service says, however alike its answers are:
#
# - a page that is another at the other moment, on either side, moves
#   with the clock. On the other draw every page is another, for the
#   token a form is sealed with is drawn by chance; so the two sides
#   must agree on each draw, and the second draw says no more than that;
# - an item whose Ruby or templates, or those of an item it builds on,
#   or those of the host's that are no item's, name the clock (CLOCKED)
#   or chance that is no id (CHANCED), or what runs below Ruby or
#   apart from it (BELOW: a call into C by a function's name, a
#   Ractor), where no clock is stopped and nothing is refused. The
#   word is enough, as it is for ASKS: a page can read the clock and
#   show nothing of it at two moments;
# - a page that reads the clock or draws by chance as it is drawn, from
#   any file of the host's (an item's demo with the rest) or of
#   Poetry's. A note is taken where Ruby is asked
#   (script/drawn_alone.rb), so a component of Poetry's that reads the
#   day holds the item that renders it, whose files name no clock. The
#   helpers a file asks the time through are found among the gems the
#   host is bundled with, wherever the bundle has them. Bytes are a
#   draw when such a file asks SecureRandom for them itself, and an id
#   when a library does, which seals a form's token with them. Of the
#   host's files only the scripts that draw are not watched (DRAWING,
#   by their paths), and no note is taken while the host loads its
#   schema as it starts; a read through any other file under script/
#   or db/ is a page's as much as one through app/. Text run under a
#   name where no file stands is taken for a watched file's, for
#   nobody can say whose it is;
# - a page that reaches for a connection or starts a process as it is
#   drawn. It is refused on both sides alike, whatever would have
#   answered, so two pages that fail the same way are not the same
#   page. And what was refused may be kept for the pages after: the
#   first page of a process meets the refusal, and the rest are
#   answered from what it left. So a refusal met by a file of the item
#   drawn, or of an item it builds on or shows, holds that file's item
#   and every item that builds on it; met by any other file (the
#   host's, Poetry's, a library's with none of those above it, another
#   item's), the drawing answers for no item on that side;
# - what a file reads so as it is loaded, or is refused then, which it
#   may keep for every page after. Read by an item's file, it holds that
#   item and every item that builds on it. Read by any other file of the
#   host's or of Poetry's, or on a thread of the host's own, or outside
#   any page, it is no one page's, and the drawing answers for no item
#   on that side.
#
# Where the drawing does not answer (for one item, or for all: a side
# that does not start, a copy of Poetry that is not the Poetry the run
# began on, other layers before the routes or one that is Poetry's own,
# a folder served that the file rules do not read, a library that tells
# the time and is not found among the host's gems, a library that
# calls into C by a function's name loaded in the host at all, whoever
# loaded it), the answer is the file rules' alone, as it is without
# any drawing. A process that does not come to its end answers for
# none of its pages, the ones it wrote no more than the rest, for what
# it read outside any page is said in its last line.
#
# What the drawing cannot see is said here, so that nobody takes it for
# seen:
#
# - a value one page keeps for the next. The pages of a process are
#   drawn by one host, one after another, and a page that shows what an
#   earlier one left behind (a memo, a counter, a cache) is drawn after
#   the pages that came before it there, and after no others;
# - an installed gem changed in place while the lock stays as it is. A
#   drawing is kept for the files of the repository and for Poetry by
#   its name; the gems of the bundle are read where they are installed,
#   and are taken to be what the lock says;
# - a kept file edited by hand. What is kept under tmp/drawn says which
#   Poetry and which files it was drawn from, and is believed;
# - what a proof's browser sends that the asking here does not: a
#   cookie from an earlier page, and a port in the name of the host. A
#   host that answers by either is not asked as that browser asks;
# - a clock or chance read below Ruby, which no hook reaches: a database
#   asked for now, a date a library parses in code of its own, the bytes
#   a cipher draws for itself, a text's hash, which Ruby seeds anew in
#   each process, the number Ruby gives an object. And a read no word
#   names, put together as the page runs, where the page does not come
#   to it while it is drawn;
# - an id turned into a choice (SecureRandom.hex(2).to_i(16) % 5). An
#   id is taken for a name nobody reads, and one that picks what a
#   page shows is a draw no note is taken of and no word gives away;
# - a call into C by a function's name (Fiddle, FFI), which reads any
#   clock and opens any connection with nothing of Ruby's in between.
#   The host is held whole once either library is loaded, and an
#   item's files are read for their names (BELOW); a library that
#   brings C of its own and reaches out there is not seen, and what
#   loads either after the pages are drawn is not either;
# - a time or a draw a library takes for itself and a page then shows.
#   The clock is a page's when a file of the host's or of Poetry's reads
#   it, itself or through the helpers that tell the time; a library
#   keeps times of its own all day, and those are taken for its own;
# - a file a page reads that is neither the repository's nor Poetry's:
#   one of the machine's own, or of a gem;
# - a connection a library opens with no socket of Ruby's;
# - the scripts that are Poetry's own and the libraries', which ask a
#   server too and are handed to every page. They are taken to ask
#   where a page says (an address in an attribute, a form, a stream's
#   element), which is read above, so one that puts an address together
#   by itself is not seen, and neither is a way of asking that ASKS
#   does not list.
require_relative "catalog"
require "cgi"
require "rbconfig"
require "uri"
require "zlib"

module DrawnReach
  module_function

  # The form the drawings are kept in: one kept in another is not read.
  FORM = "6"
  # What every page is asked for with, on every side.
  HOST = "localhost"
  SECRET = "one secret for the pages drawn to be compared, the same on every side".unpack1("H*")
  # When a page is asked for: the moment its clock is stopped at, and the
  # seed what it draws by chance comes from. A page is asked for at a
  # first moment, at another well apart from it (another year, month,
  # day of the month and of the week, hour, minute and second: the last
  # day of a year, two seconds before midnight), and at the first again
  # on another seed. Both moments are later than any file is written, so
  # no file is newer than the clock.
  TIMES = { nil => [ [ 2100, 6, 15, 12, 0, 0 ], 2_141 ], "at another moment" => [ [ 2101, 12, 31, 23, 59, 58 ], 2_141 ],
            "on another draw" => [ [ 2100, 6, 15, 12, 0, 0 ], 1_412 ] }.freeze
  LATER, REDRAWN = TIMES.keys.last(2)
  # Who asks for a page in a proof, each with the headers it sends: the
  # browser (a headless Chrome as a proof starts one, version 159 when
  # this was read, on a first visit, so with no cookie), and the scripts
  # that read a page with no browser to save it and to see that the host
  # is up (script/export_demos, script/axe_registry).
  ASKERS = {
    "a browser" => { "HTTP_ACCEPT" => "text/html,application/xhtml+xml,application/xml;q=0.9,image/jxl,image/avif,image/webp,image/apng,*/*;q=0.8," \
                                      "application/signed-exchange;v=b3;q=0.7",
                     "HTTP_USER_AGENT" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) " \
                                          "HeadlessChrome/159.0.0.0 Safari/537.36",
                     "HTTP_ACCEPT_ENCODING" => "gzip, deflate, br, zstd", "HTTP_ACCEPT_LANGUAGE" => "en-US,en;q=0.9", "HTTP_CONNECTION" => "keep-alive",
                     "HTTP_UPGRADE_INSECURE_REQUESTS" => "1", "HTTP_SEC_FETCH_SITE" => "none", "HTTP_SEC_FETCH_MODE" => "navigate",
                     "HTTP_SEC_FETCH_USER" => "?1", "HTTP_SEC_FETCH_DEST" => "document", "HTTP_SEC_CH_UA_MOBILE" => "?0", "HTTP_SEC_CH_UA_PLATFORM" => %("macOS"),
                     "HTTP_SEC_CH_UA" => '"Google Chrome";v="159", "Not/A)Brand";v="8", "Chromium";v="159"' },
    "a script" => { "HTTP_ACCEPT" => "*/*", "HTTP_USER_AGENT" => "Ruby", "HTTP_ACCEPT_ENCODING" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3" }
  }.freeze
  # The ways a page is asked for in a drawing: by each of those who ask
  # at the first moment, and by a browser at another moment and on
  # another draw.
  WAYS = (ASKERS.keys.map { [ _1, nil ] } + [ LATER, REDRAWN ].map { [ ASKERS.keys.first, _1 ] }).freeze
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
  # A file that runs Ruby as a page is drawn: Ruby, and a template of any kind that holds it.
  RUBY = /\.(?:rb|ruby|erb|builder|jbuilder|haml|slim)\z/
  # How Ruby asks for the time, wherever it is written: the clock by
  # name, on Time, on a date or on a zone, called with a dot or with
  # two colons; a text read as a time or a date, which is filled in
  # from the day where it leaves a part out (parse, strptime, a date's
  # iso8601, xmlschema and jisx0301, to_time, to_date, to_datetime,
  # in_time_zone: the word is enough, whether or not the text at hand
  # is whole); a length of time counted from now;
  # the helpers that say how long ago and the ones that offer a date
  # to pick, which start at today; a date asked whether it is today or
  # past; the clock below Ruby; and the time a file was written.
  CLOCKED = /\b(?:Time|DateTime|Date)(?:(?:\.|::)zone)?(?:\.|::)(?:now|current|today|yesterday|tomorrow|parse|strptime)\b|
             \b(?:DateTime|Date)(?:\.|::)(?:iso8601|xmlschema|jisx0301)\b|\bTime(?:\.|::)new\b(?!\s*\(\s*[^\s)])|
             (?:\.|::)(?:now|today|ago|from_now|to_time|to_date|to_datetime|in_time_zone|mtime|ctime|atime|birthtime)\b(?!\?)|
             \.(?:since|until)\b(?!\s*\()|\.(?:today|past|future|yesterday|tomorrow)\?|
             \b(?:time_ago_in_words|distance_of_time_in_words_to_now|clock_gettime|strptime)\b|
             \b(?:date|time|datetime)_select\b|\bselect_(?:date|time|datetime|year|month|day|hour|minute|second)\b|
             \btime_zone_(?:select|options_for_select)\b/x
  # How Ruby draws by chance what is no id: a number, an order, one of
  # several, a generator, bytes asked for by name, the system's own
  # device, and SecureRandom wherever it is not asked for an id.
  CHANCED = %r{(?<![\w.:@$])rand\b|(?:\.|::)(?:rand|random_number|random_bytes)\b|\.(?:shuffle|sample)\b|\bRandom(?=\.|::)|\bsrand\b|
               \bSecureRandom\b(?!(?:\.|::)(?:hex|uuid|uuid_v[47]|urlsafe_base64|base64|base58|base36|alphanumeric)\b)|/dev/u?random\b}x
  # What runs below Ruby or apart from it, by its name: a library that
  # calls into C by a function's name, asked for or used, and a Ractor.
  # A word in a sentence is none: the name is followed as Ruby follows a
  # name, or is what a file asks for.
  BELOW = %r{\b(?:Fiddle|FFI|Ractor)(?:\.|::)\w+|\b(?:include|extend|prepend)\s+(?:Fiddle|FFI)\b|\brequire\s*\(?\s*["'](?:fiddle|ffi)(?:/[\w/]+)?["']}
  # The scripts that draw, of the host's own files: what they read of
  # the clock or of chance is the drawing's, and no page's.
  DRAWING = %w[script/draw_pages.rb script/drawn_reach.rb script/drawn_alone.rb script/catalog.rb].freeze
  # The folders of a gem whose files a browser is handed as files, and
  # the generators, which write a host and draw no page: the file rules
  # read these. The rest of a gem the host loads acts on a proof through
  # what the server sends, which is drawn.
  HANDED = %r{\A(?:#{Catalog::SERVED.join("|")})/|\Alib/generators/}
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

  # The pages a drawing asks the host for, for an item: each of its
  # addresses, in each of the ways a page is asked for (who asks, and
  # when).
  def asked(name, root = Catalog::ROOT) = addresses(name, root).flat_map { |address| WAYS.map { |who, time| [ address, who, time ] } }

  # Reads one answer of the host into what is kept of it. +host+ says of
  # a path whether the host serves it as a file (serves?), whether a
  # route of the host takes it, by any verb or by one of those given
  # (answers?), which file an asset is served
  # from (source), and the name of the cookie that holds the session
  # (cookie). +as+ is who asked, and +at+ when, past the first time.
  # Returns what is kept of the page and its script map.
  def read(address, status, headers, body, host, as: ASKERS.keys.first, at: nil)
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
    page = { "address" => address, "as" => as, "when" => at, "status" => status.to_i, "headers" => kept, "body" => Catalog.digest(rest),
             "map" => Catalog.digest(JSON.generate(map))[0, 16], "unseen" => unseen(address, rest, host, map["sources"].keys) }
    # A body sent packed is not the text that was read for what it names.
    packed = kept["content-encoding"].to_s
    page["unseen"] << "a body that is sent packed (#{packed}) and is not read for what it asks" unless packed.empty? || packed == "identity"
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
      whose = item == name ? "its own" : "an item it builds on"
      word = Dir.glob("registry/items/#{item}/files/**/*", base: root).grep(SCRIPT).sort.filter_map { asking(File.read(File.join(root, _1))) }.first
      found << "a script of #{whose} asks a server for something as it runs (#{word}), and nobody drew what it is answered" if word
      found.concat(timed(written(item, root), "a file of #{whose}"))
    end
    word = unowned(root).filter_map { asking(File.read(File.join(root, _1))) }.first
    found << "a script of the host's that every page is handed asks a server for something as it runs (#{word}), and nobody drew what it is answered" if word
    found.concat(timed(shared(root), "a file of the host's that every page is drawn with"))
    found.uniq
  end

  # Why a page drawn with +text+, the Ruby and the templates of
  # +whose+, is not all of what it would show: the text names the clock,
  # or draws by chance what is no id. A page is drawn at two moments and
  # on two seeds of all there are, so what it would show at another is
  # not known, whether or not the two that were drawn differ. Or the
  # text names what runs below Ruby or apart from it (BELOW), where no
  # clock is stopped and nothing is refused.
  def timed(text, whose)
    found = [ [ CLOCKED, "names the clock", "at every moment" ], [ CHANCED, "draws by chance", "on every draw" ] ].filter_map do |words, does, short_of|
      word = text[words]&.sub(/\A(?:\.|::)/, "") or next
      "#{whose} #{does} (#{word}), and nobody drew its page #{short_of}"
    end
    word = text[BELOW]
    found << "#{whose} names what runs below Ruby or apart from it (#{word}), where the drawing stops no clock and refuses nothing" if word
    found
  end

  # The Ruby and the templates an item draws its pages with, as one
  # text: the files it writes in a host that run Ruby, its demo and the
  # page it shares. Its probe runs beside the browser, and draws none.
  def written(item, root)
    (@written ||= {})[[ root, item ]] ||= begin
      files = Dir.glob("registry/items/#{item}/files/**/*", base: root).grep(RUBY) + Dir.glob("registry/items/#{item}/{demo,together}.html.erb", base: root)
      files.sort.map { File.read(File.join(root, _1)).scrub }.join("\n")
    end
  end

  # The Ruby and the templates of the host under +root+ that are no
  # item's, as one text: its controllers, its helpers, its layouts, and
  # what it is set up with.
  def shared(root)
    (@shared ||= {})[root] ||= Dir.glob("{app,lib,config}/**/*", base: root).grep(RUBY).reject { Catalog.owners.key?(_1) }.sort
                                  .select { File.file?(File.join(root, _1)) }.map { File.read(File.join(root, _1)).scrub }.join("\n")
  end

  # How a line says that a page, or a file a page is drawn with, reached out.
  OUTSIDE = " asks an outside service "

  # What a page did as it was drawn that makes it more than was drawn,
  # from the notes taken then (script/drawn_alone.rb), each as a line
  # that says why the drawing does not answer for it: it reached for a
  # connection, which is refused where pages are drawn, so that both
  # sides fail alike whatever the service would answer; it read the
  # clock; or it drew by chance what is no id.
  def noted(seen)
    found = seen.fetch("outside", []).map { "its page asks an outside service as it is drawn (#{_1}), which is refused there, and nobody drew what it is answered" }
    word = seen.fetch("clock", []).first
    found << "its page reads the clock as it is drawn (#{word}), and nobody drew it at every moment" if word
    word = seen.fetch("chance", []).first
    found << "its page draws by chance as it is drawn (#{word}), and nobody drew it on every draw" if word
    found
  end

  # What an item's file read as it was loaded, or was refused as a page
  # was drawn, from the notes taken then, as lines that say why the
  # drawing does not answer for a page drawn with it: the file may keep
  # what it read, or what it has when it is refused, for every page
  # after.
  def kept_by(seen, whose)
    found = [ [ "clock", "reads the clock", "at every moment" ], [ "chance", "draws by chance", "on every draw" ] ].filter_map do |kind, does, short_of|
      word = seen.fetch(kind, []).first or next
      "a file of #{whose} #{does} as it is loaded (#{word}), and nobody drew its page #{short_of}"
    end
    [ [ "outside", "it is loaded" ], [ "refused", "a page is drawn" ] ].each do |kind, as|
      word = seen.fetch(kind, []).first or next
      found << "a file of #{whose} asks an outside service as #{as} (#{word}), which is refused there, and nobody drew its page with what it is answered"
    end
    found
  end

  # Whether +file+ is one whose reads of the clock and of chance are a
  # page's, for a host that stands in +home+ beside the Poetry in
  # +poetry+: any file of Poetry's, and any file of the host's, an
  # item's demo and the page it shares among them, short of the
  # scripts that draw (DRAWING), by their paths. What the drawing does
  # itself as the host starts (its tables, made from db/schema.rb by a
  # library that draws by chance as it does) takes no note where it is
  # done (script/draw_pages.rb), and a page that reads through the
  # same file is noted as through any other.
  def watched?(file, home, poetry)
    file.start_with?("#{poetry}/") || (file.start_with?("#{home}/") && !DRAWING.include?(file.delete_prefix("#{home}/")))
  end

  # What a host read that is no one page's, from the notes it kept
  # apart (script/drawn_alone.rb: each its kind, its word and the file
  # that asked), for a host that stands in +home+ beside the Poetry in
  # +poetry+: [the lines that say why the pages drawn there do not
  # answer for it, what the items' own files read as they were
  # loaded]. A read made by an item's own file (one it writes into the
  # host, its demo, the page it shares) is the item's, and is given by
  # item, each with the words read by kind: it holds the item and all
  # that build on it, whichever page loaded the file. Any other is a
  # line: the clock or chance, read by Ruby of the host's or of
  # Poetry's own as the host started, as a file was loaded or on a
  # thread of its own, of which no page says what the host keeps; a
  # connection or a process reached for so. +unfound+ are the
  # libraries that tell the time and were not found among the host's
  # gems: a clock read through one of them is seen by nobody, which is
  # a line too. So is each of +below+, the libraries the host has
  # loaded that call below Ruby, whoever loaded them.
  #
  # A refusal met as a page was drawn ("refused", with the item the
  # page was drawn for) is the page's own note already, and is read
  # here for what the refused file keeps: the page that met it shows
  # what a refusal leaves (a fallback, nothing), and so does every
  # page after that the file answers from what it kept, with no
  # refusal and no note. Met by a file of the item drawn, or of one it
  # builds on or shows, it is that file's item's, as a read at load
  # is. Met by any other file (the host's own, Poetry's, a library's,
  # an item's the page does not build on), it is a line: nobody can
  # say which pages are answered from what was kept.
  def apart(notes, home, poetry, unfound = [], below = [])
    lines = unfound.map { "what tells the time is not found among the host's gems (#{_1}), and a clock read through it is seen by nobody" }
    lines.concat(below.map { "the host has loaded what calls below Ruby (#{_1}), where the drawing stops no clock and refuses nothing" })
    loaded = {}
    notes.each do |kind, word, file, drawn|
      by = file.to_s.sub("#{poetry}/", "poetry/").delete_prefix("#{home}/")
      owner = Catalog.owners[by] || by[%r{\Aregistry/items/([^/]+)/}, 1]
      owner = nil if kind == "refused" && !(drawn && built_on(drawn).include?(owner))
      next (loaded[owner] ||= {})[kind] = loaded.dig(owner, kind).to_a | [ word ] if owner

      lines << case kind
      when "outside" then "the host asks an outside service outside any page (#{word}, from #{by}), which is refused where pages are drawn"
      when "refused" then "#{by} asks an outside service as a page is drawn (#{word}), which is refused there, and no page says what the host keeps of it"
      when "clock" then "#{by} reads the clock as it is loaded or outside any page (#{word}), and no page says what the host keeps of it"
      else "#{by} draws by chance as it is loaded or outside any page (#{word}), and no page says what the host keeps of it"
      end
    end
    [ lines.uniq.sort, loaded ]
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
  # is kept in the form read here and says itself that it is of that
  # Poetry: a file under another's name is not read for it.
  def side(stamp)
    (@sides ||= {}).fetch(stamp) do
      kept = File.file?(kept(stamp)) ? (JSON.parse(File.read(kept(stamp))) rescue nil) : nil
      @sides[stamp] = (kept if kept.is_a?(Hash) && kept["form"] == FORM && kept["poetry"] == stamp)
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

      # What the host read outside any page, as it started or on a thread of its own, is no one page's to answer for.
      apart = (kept.dig("frame", "apart").to_a + kept["apart"].to_a).first
      return "on #{at} #{apart}" if apart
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

  # A digest of the work Poetry's checkout holds that is in no commit
  # (Catalog.work), as it is now. +tree+ is a copy of the checkout to
  # read instead. Where git cannot list the work, a digest no other
  # reading gives: a listing that failed is no work to agree with.
  def work(tree = nil)
    held = Catalog.work(tree) or return "unlisted-#{SecureRandom.hex(8)}"
    Catalog.digest(held.map { _1.join(" ") }.join("\n"))[0, 16]
  end

  # Whether the copy of Poetry at +poetry+ holds the commit +stamp+ and
  # nothing else, as git reads it there: through an index made of the
  # commit for the copy alone, every file against the commit, with
  # whatever else a host would read of the copy.
  def committed?(stamp, poetry)
    Catalog.poetry_git(poetry).("read-tree", stamp).last.success? && Catalog.work(poetry, since: stamp) == []
  end

  # The links among +files+ of the copy at +poetry+ that lead out of
  # it, or nowhere: what stands there is not the copy's, and may be
  # another thing by the time a page is drawn.
  def led_out(poetry, files)
    home = "#{File.realpath(poetry)}/"
    files.select { File.symlink?(File.join(poetry, _1)) }.reject do |link|
      File.realpath(File.join(poetry, link)).start_with?(home)
    rescue SystemCallError
      false
    end
  end

  # Whether a browser is handed the same thing for +name+ on both sides:
  # :same, :differs with what differs, :unknown with why the drawing does
  # not answer (a page that is missing or answers an error, an address it
  # names or something it asks for or reads as it runs that nobody drew,
  # a page that is another at another moment), or :every with why the
  # script map reaches every item. The two sides are held against each
  # other in every way a page is asked for: by whoever asks, at both
  # moments and on both draws. The block says of two script maps whether
  # Poetry's change names every difference between them.
  def compare(name, (stamp, was), (now, is))
    pages = [ [ stamp, was ], [ now, is ] ].map do |at, kept|
      page = kept["pages"][name] or return [ :unknown, "its page is not drawn on #{at}" ]
      return [ :unknown, "its page could not be drawn on #{at} (#{page["failed"]})" ] if page["failed"]
      # Of the reasons a page gives, the one that was seen as it was drawn comes before what its files only name.
      return [ :unknown, page["asks"].find { _1.include?(OUTSIDE) } || page["asks"].first ] if page["asks"].to_a.any?
      return [ :unknown, "not every page a proof asks for is drawn on #{at}" ] unless page["drawn"].map { _1.values_at("address", "as", "when") } == asked(name)

      page["drawn"]
    end
    pages.each_with_index do |drawn, index|
      at = index.zero? ? stamp : now
      drawn.each do |page|
        return [ :unknown, "#{page["address"]} answers #{page["status"]} on #{at}" ] unless page["status"] == 200
        first = page["unseen"].first or next
        return [ :unknown, "its page holds #{first}, and nobody drew what it is answered" ] if first.start_with?("a ")

        return [ :unknown, "names #{first}, which the host answers and nobody drew" ]
      end
      # A page that is another at another moment moves with the clock: two moments do not say what it is at a third.
      drawn.select { _1["when"] == LATER }.each do |later|
        first = drawn.find { _1.values_at("address", "as", "when") == [ later["address"], later["as"], nil ] }
        moved = differing(first, later) || ("its script map differs" unless first["map"] == later["map"])
        return [ :unknown, "its page moves with the clock on #{at} (#{moved} at another moment)" ] if moved
      end
    end
    pages.transpose.each do |before, after|
      differs = differing(before, after)
      return [ :differs, differs ] if differs
      next if before["map"] == after["map"]

      unnamed = yield(before["map"], after["map"])
      return [ :every, unnamed ] if unnamed
    end
    [ :same ]
  end

  # What differs between two answers to one page, the script map aside;
  # nil when a browser is handed the same.
  def differing(before, after)
    header = (before["headers"].keys | after["headers"].keys).find { before["headers"][_1] != after["headers"][_1] }
    return "the header #{header} differs" if header
    return "the page differs" unless before["body"] == after["body"]

    "what the session holds differs" unless before["session"] == after["session"]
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

  # Whether the pages of the item +name+ are among those +kept+ of a side.
  def drawn?(kept, name) = kept["pages"].key?(name) && !kept["pages"][name]["failed"]

  # Draws what is missing of +groups+ (the items to draw, by the Poetry
  # they were proven on) and of the same items on the Poetry the host
  # runs now, +jobs+ processes at a time, and keeps it. A side kept from
  # the files the repository still holds, every one of them, with every
  # page asked for, is not drawn again. One run draws at a time. Says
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
      if fresh && names.all? { drawn?(kept, _1) }
        say.("#{stamp}: the pages of its #{names.size} items are kept as drawn from the files as they are")
        next true
      end
      draw_side(stamp, names, kept, today: stamp == now, jobs: jobs, &say)
    end
    forget
    made.all?
  ensure
    alone&.close
  end

  # Draws the pages of +names+ on one Poetry and keeps them. The pages
  # are drawn from a copy taken here, of the repository and of Poetry,
  # and from nothing else, whatever either turns into meanwhile. What is
  # +kept+ of that Poetry's pages stands, and is not drawn again, only
  # when it was drawn from the very files just copied: the same files of
  # the repository, the same frame, the same work of Poetry's checkout.
  # A side that cannot be made is kept as failed, with why, and answers
  # for no item.
  def draw_side(stamp, names, kept, today:, jobs:, &say)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    took = -> { (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round }
    root = File.join(cache, stamp)
    ports, out = File.join(root, "ports"), File.join(root, "out")
    files = copied(ports)
    from = inputs(ports, files)
    failed = lambda do |why|
      write(stamp, "form" => FORM, "poetry" => stamp, "from" => from, "failed" => why)
      say.("#{stamp}: not drawn, #{why}")
      false
    end
    untracked = today ? work : nil
    why = today ? beside(stamp, untracked, root) : written_out(stamp, root)
    return failed.(why) if why

    FileUtils.rm_rf(out)
    FileUtils.mkdir_p(out)
    built, output = run(root, RbConfig.ruby, "bin/rails", "tailwindcss:build")
    return failed.("the host does not build its stylesheet there (#{output.lines.last(3).join(" ").strip[0, 300]})") unless built

    say.("#{stamp}: copied and its stylesheet built in #{took.call} s")
    left = {}
    frame = nil
    6.times do
      ran, output = run(root, RbConfig.ruby, "script/draw_pages.rb", "frame", File.join(out, "frame.json"))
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

    stands = kept && !kept["failed"] && kept["from"] == from && kept["frame"] == frame && (!today || kept["work"] == untracked)
    still = stands ? kept : { "pages" => {}, "maps" => {} }
    pages = still["pages"].slice(*Catalog.names)
    maps = still["maps"].dup
    out_of.each { |name, why| pages[name] = { "failed" => why } if names.include?(name) }
    drawing = names.reject { out_of.key?(_1) || drawn?(still, _1) }
    lines = drawn_in(root, drawing, jobs)
    lines.select { _1["name"] }.group_by { _1["name"] }.each do |name, parts|
      parts.each { maps.merge!(_1["maps"].to_h) }
      gone = parts.filter_map { _1["failed"] }.first
      order = asked(name, ports)
      answers = parts.flat_map { _1["drawn"].to_a }.sort_by { order.index(_1.values_at("address", "as", "when")) || order.size }
      pages[name] = gone ? { "failed" => gone } : { "drawn" => answers, "asks" => parts.flat_map { _1["asks"].to_a }.uniq }
    end
    # What an item's file read as it was loaded holds the item and all that build on it, whichever page loaded it.
    lines.flat_map { _1["loaded"].to_a }.each do |owner, seen|
      pages.each do |name, page|
        page["asks"] |= kept_by(seen, owner == name ? "its own" : "an item it builds on") if page["asks"] && built_on(name).include?(owner)
      end
    end
    used = pages.values.flat_map { |page| page.fetch("drawn", []).map { _1["map"] } }.to_set
    write(stamp, "form" => FORM, "poetry" => stamp, "from" => from, "work" => untracked, "frame" => frame,
                 "apart" => (still["apart"].to_a | lines.flat_map { _1["apart"].to_a }).sort, "maps" => maps.slice(*used), "pages" => pages.sort.to_h)
    # The lines the processes wrote are read now, and kept so far as they are kept at all: only what they said besides stays.
    Dir[File.join(out, "pages-*.jsonl")].each { File.delete(_1) }
    stopped = lines.select { _1["stopped"] }.map { _1["name"] }.uniq
    say.("#{stamp}: the pages of #{drawing.size - stopped.size} items drawn by #{jobs} at a time, #{took.call} s in all" \
         "#{", #{stopped.size} not drawn, for the host stopped" if stopped.any?}")
    stopped.empty?
  end

  # Runs +command+ in the copy of the repository under +root+, as a host
  # started for the drawing: [whether it succeeded, what it said].
  def run(root, *command)
    output, status = Open3.capture2e(outside(root), *command, chdir: File.join(root, "ports"), unsetenv_others: true)
    [ status.success?, output ]
  end

  # Has the copy of the repository under +root+ draw the pages of
  # +names+, and returns the lines it wrote (script/draw_pages.rb): each
  # moment and each draw a page is asked for at is drawn by processes of
  # its own, which stand at that moment and on that draw from before the
  # host is loaded, +jobs+ of them at a time. A process that does not
  # come to its end (its last line written, and nothing gone wrong as
  # it left) answers for none of its pages, the ones it wrote no more
  # than the rest: what it read outside any page is said in its last
  # line alone. Each of its items is given a line saying so.
  def drawn_in(root, names, jobs)
    return [] if names.empty?

    ports, out = File.join(root, "ports"), File.join(root, "out")
    File.write(File.join(out, "names"), names.join("\n"))
    slices = [ jobs, names.size ].min
    units = TIMES.keys.each_index.to_a.product(slices.times.to_a)
    waiting = units.dup
    running = {}
    ended = {}
    begin
      until waiting.empty? && running.empty?
        while running.size < jobs && (unit = waiting.shift)
          written = File.join(out, "pages-#{unit.join("-")}")
          pid = Process.spawn(outside(root), RbConfig.ruby, "script/draw_pages.rb", "pages", File.join(out, "names"), "#{written}.jsonl",
                              unit.last.to_s, slices.to_s, unit.first.to_s, chdir: ports, unsetenv_others: true, %i[out err] => "#{written}.log")
          running[pid] = unit
        end
        gone = running.delete(Process.wait)
        ended[gone] = $?.success?
      end
    ensure
      running.each_key { Process.kill("TERM", _1) rescue nil }
    end
    units.flat_map do |time, slice|
      written = File.join(out, "pages-#{time}-#{slice}")
      lines = File.file?("#{written}.jsonl") ? File.readlines("#{written}.jsonl").filter_map { JSON.parse(_1) rescue nil } : []
      next lines if ended[[ time, slice ]] && lines.last&.key?("apart")

      said = File.file?("#{written}.log") ? File.readlines("#{written}.log").last(3).join(" ").strip[0, 300] : ""
      asked_for = [ "its pages were drawn", TIMES.keys[time] ].compact.join(" ")
      names.each_slice(slices).filter_map { _1[slice] }.map { { "name" => _1, "failed" => "the host stopped while #{asked_for} (#{said})", "stopped" => true } }
    end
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

  # Copies the repository as it is on disk to +ports+: the files git
  # holds and the new ones it does not ignore. Returns the files copied.
  def copied(ports)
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
    files
  end

  # Writes the commit +stamp+ names out of Poetry's checkout to
  # +root+/poetry, beside the copy of the repository as its Gemfile
  # looks for it, unless it stands there already: a copy kept from an
  # earlier run says which commit it is of, and is used again only when
  # git reads it as that commit and nothing else (committed?), for a
  # file changed there by hand would be drawn as the commit's. nil, or
  # why it cannot: a commit that cannot be written out, or one git does
  # not read back as itself, as when it holds a link that leads out of
  # it.
  def written_out(stamp, root)
    poetry, commit = File.join(root, "poetry"), File.join(root, "poetry.commit")
    kept = File.directory?(poetry) && !File.symlink?(poetry) && File.file?(commit) && File.read(commit) == stamp
    return if kept && committed?(stamp, poetry)

    File.symlink?(poetry) ? File.delete(poetry) : FileUtils.rm_rf(poetry)
    FileUtils.rm_f(commit)
    FileUtils.mkdir_p(poetry)
    written = Open3.pipeline([ "git", "-C", Catalog::POETRY_ROOT, "archive", "--format=tar", stamp, err: File::NULL ],
                             [ "tar", "-x", "-C", poetry, err: File::NULL ])
    return "Poetry's checkout does not hold #{stamp}" unless written.all?(&:success?)
    return "Poetry as #{stamp} is written out is not what git reads as that commit" unless committed?(stamp, poetry)

    File.write(commit, stamp)
    nil
  end

  # Copies Poetry's checkout as it is to +root+/poetry, for the Poetry
  # the host runs now: the files git holds as they are on disk, the new
  # ones it does not ignore, the ones it ignores that a host reads
  # (Catalog.left), and the empty folders a host asks for
  # (Catalog.hollow). The checkout itself is never drawn from: it may
  # turn into something else, and back, while the pages are drawn. So
  # that the copy is known to be of one state, and of which, it is read
  # itself for the name it gives Poetry and for the work it holds: nil
  # when those are +stamp+ and +held+, as the checkout was read when the
  # run began; else why the pages cannot be drawn there. A link is
  # copied as a link, so one that leads out of the checkout would have
  # the pages drawn from what stands there at that moment: the pages
  # are not drawn then. Nor are they while the checkout holds a
  # repository of its own, whose files git does not list to copy.
  def beside(stamp, held, root)
    poetry = File.join(root, "poetry")
    File.symlink?(poetry) ? File.delete(poetry) : FileUtils.rm_rf(poetry)
    FileUtils.rm_f(File.join(root, "poetry.commit"))
    FileUtils.mkdir_p(poetry)
    git = Catalog.poetry_git
    listed, status = git.("ls-files", "-co", "--exclude-standard", "-z")
    index = git.("rev-parse", "--git-path", "index").first.strip
    return "Poetry at #{Catalog::POETRY_ROOT} is no checkout git can list" unless status.success? && !index.empty?

    own = Catalog.work.to_a.find { _2 == "repository" }&.first
    return "Poetry's checkout holds a repository of its own (#{own}), of which git lists no file, and no copy made from git's list holds what stands there" if own

    ignored = Catalog.left or return "git cannot list the files Poetry's checkout holds"
    in_checkout = ->(file) { File.join(Catalog::POETRY_ROOT, file) }
    files = (listed.split("\0") | ignored).select { File.file?(in_checkout.(_1)) || File.symlink?(in_checkout.(_1)) }.sort
    File.write("#{poetry}.files", files.join("\0"))
    FileUtils.cp(File.expand_path(index, Catalog::POETRY_ROOT), "#{poetry}.index")
    copied = Open3.pipeline([ { "COPYFILE_DISABLE" => "1" }, "tar", "-c", "-f", "-", "--null", "-T", "#{poetry}.files", chdir: Catalog::POETRY_ROOT, err: File::NULL ],
                            [ "tar", "-x", "-f", "-", "-C", poetry, err: File::NULL ])
    return "Poetry's checkout changed while it was copied" unless copied.all?(&:success?)

    Catalog.hollow.each { FileUtils.mkdir_p(File.join(poetry, _1)) }
    named = Catalog.poetry_of(poetry)
    return "Poetry's checkout is not the #{stamp} the run began on: as it was copied it is #{named || "no checkout"}" unless named == stamp
    return "Poetry's checkout holds other work than when the run began" unless work(poetry) == held

    out = led_out(poetry, files).first
    out && "Poetry's checkout holds a link that leads out of it (#{out}), and the pages would be drawn from what stands there, which is no copy"
  rescue SystemCallError => error
    "Poetry's checkout changed while it was copied (#{error.class})"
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
