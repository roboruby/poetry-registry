# frozen_string_literal: true

# script/drawn_alone.rb: what keeps a page alone while it is drawn, and
# what is noted of what it reads besides its files. Plain Ruby, with no
# host to start and no connection made: every connection and every
# process a test reaches for is refused before anything is asked of the
# system.
#
#   ruby test/script/drawn_alone_test.rb
require "minitest/autorun"
require "erb"
require "net/http"
require "open3"
require "openssl"
require "pty"
require "resolv"
require "tmpdir"
require_relative "../../script/drawn_alone"

class DrawnAloneTest < Minitest::Test
  MOMENT = Time.utc(2101, 12, 31, 23, 59, 58)

  def teardown
    DrawnAlone.release
    DrawnAlone.watch
  end

  # What the block answers as a page is drawn, and the notes taken.
  def page(seed = 7, &) = DrawnAlone.page(MOMENT, seed, &)

  def test_nothing_is_held_until_a_page_is_drawn_and_nothing_after
    refute DrawnAlone.held?
    before = Time.now
    drawn, = page { [ Time.now, DrawnAlone.held? ] }
    assert_equal [ MOMENT, true ], drawn
    refute DrawnAlone.held?
    assert_operator Time.now, :>=, before
    assert_operator (Time.now - before).abs, :<, 60, "the clock runs again"
    assert_in_delta Time.now.to_f, Process.clock_gettime(Process::CLOCK_REALTIME), 60, "wherever it is asked"
    refute_equal SecureRandom.hex(16), SecureRandom.hex(16)
    refute_equal OpenSSL::Random.random_bytes(16), OpenSSL::Random.random_bytes(16)
    refute_equal Array.new(8) { rand }, page { Array.new(8) { rand } }.first, "and chance is chance again"
    apart = DrawnAlone.apart
    [ 1, 2, 3 ].shuffle
    File.mtime(__FILE__)
    assert_equal apart, DrawnAlone.apart, "and what is read with nothing held is nobody's note"
  end

  # Connects +socket+ to +to+ without waiting: a connection that is on its way is one that was let through.
  def on_its_way(socket, to)
    socket.connect_nonblock(to)
  rescue IO::WaitWritable
    nil
  end

  # Runs the block for a name no server answers for: whatever the resolver or the system says of it is its own to say.
  def unanswered
    yield
  rescue Resolv::ResolvError, Socket::ResolutionError, SystemCallError
    nil
  end

  def test_a_process_that_only_loads_the_file_keeps_its_connections
    listening = TCPServer.new("127.0.0.1", 0)
    port = listening.addr[1]
    to = Socket.sockaddr_in(port, "127.0.0.1")
    reach = lambda do
      [ -> { TCPSocket.new("127.0.0.1", port).close }, -> { Socket.tcp("127.0.0.1", port, &:close) },
        -> { Socket.new(:INET, :STREAM).tap { _1.connect(to) }.close },
        -> { UDPSocket.new.tap { _1.connect("127.0.0.1", port) }.close }, -> { UDPSocket.new.tap { _1.send("?", 0, "127.0.0.1", port) }.close },
        -> { Addrinfo.getaddrinfo("localhost", port) }, -> { Socket.getaddrinfo("localhost", port) }, -> { IPSocket.getaddress("localhost") },
        -> { Addrinfo.tcp("localhost", port) }, -> { Addrinfo.udp("localhost", port) }, -> { Addrinfo.ip("localhost") },
        -> { UDPSocket.new.tap { _1.sendmsg("?", 0, to) }.close }, -> { Socket.new(:INET, :DGRAM).tap { _1.send("?", 0, to) }.close },
        -> { Socket.new(:INET, :DGRAM).tap { _1.sendmsg("?", 0, to) }.close }, -> { Socket.getnameinfo(to) }, -> { Addrinfo.tcp("127.0.0.1", port).getnameinfo },
        -> { Socket.new(:INET, :DGRAM).tap { _1.sendmsg_nonblock("?", 0, to) }.close }, -> { Socket.new(:INET, :STREAM).tap { on_its_way(_1, to) }.close },
        -> { Socket.gethostbyaddr([ 127, 0, 0, 1 ].pack("C4")) }, -> { unanswered { Resolv::DNS.new(nameserver_port: [], search: [], ndots: 1).getaddress("lists.example") } } ]
        .map { (_1.call; :reached) rescue $!.class }
    end
    assert_equal [ :reached ] * 20, reach.call, "the machine's own address, with nothing held"
    Dir.mktmpdir do |dir|
      at = File.join(dir, "s")
      beside = UNIXServer.new(at)
      assert UNIXSocket.new(at).tap(&:close)
      assert_equal [ DrawnAlone::Refused, { "outside" => [ "the socket at #{at}" ] } ], page { UNIXSocket.new(at) rescue $!.class }
      beside.close
    end
    refused, seen = page(&reach)
    assert_equal [ DrawnAlone::Refused ] * 20, refused, "and the same while a page is drawn: nothing listens as the host there"
    assert_equal [ "127.0.0.1:#{port}", "the name localhost", "the name of 127.0.0.1:#{port}", "the name of an address", "the name lists.example" ], seen["outside"]
    assert_equal [ :reached ] * 20, reach.call, "and after"
  ensure
    listening&.close
  end

  def test_the_clock_is_stopped_wherever_ruby_is_asked_for_the_time
    drawn, seen = page do
      [ Time.now, Time.new, Time.now(in: "+09:00").utc_offset, Time.new(in: "+09:00").utc_offset, Date.today, DateTime.now.to_time.utc, Time.now.zone ]
    end
    assert_equal [ MOMENT, MOMENT, 32_400, 32_400, Date.new(2101, 12, 31), MOMENT ], drawn.first(6)
    assert_equal %w[Time.now Date.today DateTime.now], seen["clock"]
    drawn, seen = page { [ Time.new(2024, 1, 1).year, Time.at(0).utc.year, Date.new(2024, 2, 29).day, Time.utc(2030).year ] }
    assert_equal [ 2024, 1970, 29, 2030 ], drawn
    assert_empty seen, "a moment written out reads no clock"
  end

  def test_the_wall_clock_asked_of_process_is_stopped_and_the_clock_that_only_counts_is_not
    wall = Process::CLOCK_REALTIME
    drawn, seen = page { [ Process.clock_gettime(wall), Process.clock_gettime(wall, :millisecond), Process.clock_gettime(wall, :second), Process.clock_gettime(wall, :float_millisecond) ] }
    assert_equal [ MOMENT.to_f, MOMENT.to_i * 1000, MOMENT.to_i, MOMENT.to_f * 1000 ], drawn
    assert_equal({ "clock" => [ "Process.clock_gettime" ] }, seen)
    first, seen = page { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
    assert_empty seen, "how long something took is no time of day"
    assert_operator page { Process.clock_gettime(Process::CLOCK_MONOTONIC) }.first, :>, first
  end

  def test_a_date_read_from_a_text_that_leaves_its_year_out_reads_the_day
    { "Date.parse" => -> { Date.parse("3 Feb") }, "Date.strptime" => -> { Date.strptime("02-03", "%m-%d") }, "DateTime.parse" => -> { DateTime.parse("10:00") },
      "DateTime.strptime" => -> { DateTime.strptime("10", "%H") }, "Time.now" => -> { Time.parse("10:00") }, "Date.iso8601" => -> { Date.iso8601("--0203") },
      "Date.xmlschema" => -> { Date.xmlschema("--02-03") }, "Date.jisx0301" => -> { Date.jisx0301("--0203") }, "DateTime.iso8601" => -> { DateTime.iso8601("--0203") },
      "DateTime.xmlschema" => -> { DateTime.xmlschema("--02-03") }, "DateTime.jisx0301" => -> { DateTime.jisx0301("-W05-6") } }.each do |word, reading|
      assert_equal({ "clock" => [ word ] }, page(&reading).last, word)
    end
    assert_equal({ "clock" => [ "Date.parse" ] }, page { Date.parse("Monday") }.last, "a day of the week is one of this week")
    assert_equal MOMENT.getlocal.to_date, page { Time.parse("10:00") }.first.to_date, "a time is filled in from the clock as it is stopped"
    whole, seen = page do
      [ Date.parse("2024-02-03"), Date.strptime("2024-02-03", "%Y-%m-%d"), DateTime.parse("2024-02-03T10:00:00").to_date, Date.iso8601("2024-02-03"),
        Date.strptime("1706918400", "%s"), Date.strptime("2024-034", "%Y-%j"), Date.strptime("2024-W05-6", "%G-W%V-%u"), Date.xmlschema("2024-02-03"), Date.jisx0301("R06.02.03"), DateTime.iso8601("2024-02-03T10:00:00+00:00").to_date,
        DateTime.xmlschema("2024-02-03T10:00:00Z").to_date, DateTime.jisx0301("2024-02-03T10:00:00+00:00").to_date, Date.iso8601("2024-W05-6"), Date.strptime, Date.iso8601,
        (Date.parse("no date") rescue :none), (Date.iso8601("no date") rescue :none) ]
    end
    assert_equal [ Date.new(2024, 2, 3) ] * 13 + [ Date.new(-4712, 1, 1) ] * 2 + [ :none ] * 2, whole
    assert_empty seen, "a date written whole reads no clock, and neither does one that cannot be read"
  end

  def test_what_is_drawn_by_chance_comes_from_the_pages_seed
    draw = lambda do
      [ SecureRandom.hex(8), SecureRandom.uuid, SecureRandom.random_number(1000), Random.new.rand(1000), Random.new_seed, Random.urandom(4).unpack1("H*"), rand(1000),
        Kernel.rand(1000), Random.rand(1000), (1..20).to_a.shuffle, (1..20).to_a.sample(3), Random.bytes(4).unpack1("H*"),
        OpenSSL::Random.random_bytes(4).unpack1("H*"), SecureRandom.rand(1000), (1..20).to_a.shuffle(random: SecureRandom) ]
    end
    first, = page(7, &draw)
    again, = page(7, &draw)
    other, = page(8, &draw)
    assert_equal first, again, "the same seed, the same draw"
    first.zip(other).each { |one, another| refute_equal one, another }
  end

  def test_chance_that_is_no_id_is_noted_and_an_id_is_not
    assert_empty page { [ SecureRandom.hex(8), SecureRandom.uuid, SecureRandom.alphanumeric(8), SecureRandom.random_bytes(8), SecureRandom.base64(8), Random.new(3).rand ] }.last
    assert_empty page { [ [ 1, 2, 3 ].shuffle(random: Random.new(1)), [ 1, 2, 3 ].sample(random: Random.new(1)) ] }.last, "a generator the page seeds itself"
    { "rand" => -> { rand(6) }, "Random.rand" => -> { Random.rand(6) }, "Random.random_number" => -> { Random.random_number(6) }, "Random.new" => -> { Random.new },
      "Random.new_seed" => -> { Random.new_seed }, "shuffle" => -> { [ 1, 2 ].shuffle }, "shuffle!" => -> { [ 1, 2 ].shuffle! }, "sample" => -> { [ 1, 2 ].sample },
      "SecureRandom.random_number" => -> { SecureRandom.random_number(6) }, "SecureRandom.rand" => -> { SecureRandom.rand(6) },
      "Random.bytes" => -> { Random.bytes(2) }, "Random.urandom" => -> { Random.urandom(2) }, "OpenSSL::Random.random_bytes" => -> { OpenSSL::Random.random_bytes(2) },
      "/dev/urandom" => -> { File.read("/dev/urandom", 2) }, "/dev/random" => -> { File.open("/dev/random") { _1.read(2) } } }.each do |word, drawing|
      assert_equal({ "chance" => [ word ] }, page(&drawing).last, word)
    end
    assert_equal({ "chance" => [ "SecureRandom.rand" ] }, page { [ 1, 2, 3 ].shuffle(random: SecureRandom) }.last, "an order drawn from what makes ids is no id")
    assert_equal({ "chance" => [ "/dev/urandom" ] }, page { IO.binread("/dev/urandom", 2) }.last)
    assert_equal({ "chance" => [ "rand" ] }, page { Kernel.rand + Kernel.rand }.last, "a word is noted once")
    assert_empty page { File.read(__FILE__, 8) }.last, "a file read is no draw"
  end

  def test_a_page_that_reaches_for_a_connection_as_it_is_drawn_is_refused_at_the_socket_and_noted
    # An item made for the test, whose demo asks a service for what it shows as it is drawn, and shows what it has when none answers.
    demo = %(<p><%= begin; Net::HTTP.get(URI("http://tweets.example:8080/status/7")); rescue SocketError; "no tweet" end %></p>)
    drawn, seen = page { ERB.new(demo).result(binding) }
    assert_equal "<p>no tweet</p>", drawn, "both sides are answered so, whatever the service would say"
    assert_equal({ "outside" => [ "tweets.example:8080" ] }, seen)

    { "tweets.example:443" => -> { TCPSocket.new("tweets.example", 443) }, "127.0.0.1:3000" => -> { TCPSocket.new("127.0.0.1", 3000) },
      "localhost:80" => -> { Socket.tcp("localhost", 80) }, "the socket at /tmp/none.sock" => -> { UNIXSocket.new("/tmp/none.sock") },
      "10.0.0.1:53" => -> { UDPSocket.new.send("?", 0, "10.0.0.1", 53) }, "10.0.0.2:53" => -> { UDPSocket.new.connect("10.0.0.2", 53) },
      "127.0.0.1:9" => -> { Socket.new(:INET, :STREAM).connect(Socket.sockaddr_in(9, "127.0.0.1")) },
      "the name tweets.example" => -> { Addrinfo.getaddrinfo("tweets.example", 80) }, "the name feeds.example" => -> { IPSocket.getaddress("feeds.example") },
      "the name hooks.example" => -> { Socket.getaddrinfo("hooks.example", 443) },
      "127.0.0.1:11" => -> { Addrinfo.new(Socket.sockaddr_in(11, "127.0.0.1"), nil, :STREAM).connect },
      "127.0.0.1:12" => -> { UDPSocket.new.sendmsg("?", 0, Socket.sockaddr_in(12, "127.0.0.1")) },
      "127.0.0.1:13" => -> { UDPSocket.new.send("?", 0, Socket.sockaddr_in(13, "127.0.0.1")) },
      "127.0.0.1:14" => -> { Socket.new(:INET, :DGRAM).send("?", 0, Socket.sockaddr_in(14, "127.0.0.1")) },
      "127.0.0.1:15" => -> { Socket.new(:INET, :DGRAM).sendmsg("?", 0, Socket.sockaddr_in(15, "127.0.0.1")) },
      "the name of 127.0.0.1:16" => -> { Socket.getnameinfo(Socket.sockaddr_in(16, "127.0.0.1")) },
      "the name of 127.0.0.1:17" => -> { Socket.getnameinfo([ "AF_INET", 17, "127.0.0.1" ]) },
      "the name of 127.0.0.1:18" => -> { Addrinfo.tcp("127.0.0.1", 18).getnameinfo },
      "the name lists.example" => -> { Resolv::DNS.new(nameserver_port: [ [ "127.0.0.1", 9 ] ]).getaddress("lists.example") },
      "the name hosts.example" => -> { Socket.gethostbyname("hosts.example") },
      "the name of an address" => -> { Socket.gethostbyaddr([ 127, 0, 0, 1 ].pack("C4")) } }.each do |to, reaching|
      refused, seen = page { reaching.call rescue $! }
      assert_kind_of DrawnAlone::Refused, refused, to
      assert_kind_of SocketError, refused
      assert_equal "no page reaches past the host while it is drawn (#{to})", refused.message
      assert_equal({ "outside" => [ to ] }, seen)
    end
    assert_equal [ "127.0.0.1", {} ], page { IPSocket.getaddress("127.0.0.1") }, "an address written in numbers is nobody's to look up"
    assert_equal [ %w[127.0.0.1 80], {} ], page { Socket.getnameinfo(Socket.sockaddr_in(80, "127.0.0.1"), Socket::NI_NUMERICHOST | Socket::NI_NUMERICSERV) },
                 "and neither is one asked for in numbers"
  end

  def test_no_process_is_started_while_a_page_is_drawn
    Dir.mktmpdir do |dir|
      made = File.join(dir, "made")
      named = "a process, #{"touch #{made}"[0, 80]}"
      { "backticks" => -> { `touch #{made}` }, "backticks by name" => -> { Kernel.`("touch #{made}") }, "system" => -> { system("touch", made) }, "system by name" => -> { Kernel.system("touch", made) },
        "spawn" => -> { Process.wait(spawn("touch", made)) }, "spawn by name" => -> { Process.wait(Kernel.spawn("touch", made)) },
        "Process.spawn" => -> { Process.wait(Process.spawn({ "MADE" => "1" }, "touch", made)) }, "a pipe" => -> { IO.popen([ "touch", made ], &:read) },
        "a pipe to a line" => -> { IO.popen("touch #{made}", &:read) }, "Open3" => -> { Open3.capture2("touch", made) },
        "a terminal" => -> { PTY.spawn("touch", made) { |_, _, pid| Process.wait(pid) } },
        "a terminal by its other name" => -> { PTY.getpty("touch", made) { |_, _, pid| Process.wait(pid) } } }.each do |way, starting|
        refused, seen = page { starting.call rescue $! }
        assert_kind_of DrawnAlone::Refused, refused, way
        assert_equal "no page reaches past the host while it is drawn (#{named})", refused.message
        assert_equal({ "outside" => [ named ] }, seen, way)
        refute File.exist?(made), way
      end
      { "fork" => -> { Process.wait(fork { exit!(0) }) }, "Process.fork" => -> { Process.wait(Process.fork { exit!(0) }) } }.each do |way, forking|
        refused, seen = page { forking.call rescue $! }
        assert_kind_of DrawnAlone::Refused, refused, "#{way}: a copy of the host would take its notes with it"
        assert_equal({ "outside" => [ "a process, a fork of the host" ] }, seen)
      end
      # A process this one would turn into is tried in a process of its own, started while nothing is held: were it
      # let through, the one that asked would be gone.
      { "exec" => -> { exec("touch", made) }, "exec by name" => -> { Kernel.exec("touch", made) }, "Process.exec" => -> { Process.exec("touch", made) },
        "a process that leaves whoever started it" => -> { Process.daemon(true, true) } }.each do |way, turning|
        turned = fork do
          page { turning.call rescue exit!(7) }
          exit!(9)
        end
        Process.wait(turned)
        assert_equal 7, $?.exitstatus, "#{way} is refused, and the process that asked is still the one it was"
        refute File.exist?(made)
      end
      assert system("touch", made), "with nothing held a process starts as ever"
      assert File.exist?(made)
      assert_equal "out\n", `echo out`
      assert_equal "out\n", IO.popen(%w[echo out], &:read)
    end
  end

  # Ruby written for a test in files of its own: ones that are watched,
  # as the host's own are, a library that keeps a time and draws for
  # itself, and a helper that tells the time.
  def files
    Dir.mktmpdir do |dir|
      { "teller.rb" => "module Teller\n  def self.today = Date.today\nend\n",
        "library.rb" => "module Library\n  MADE = Time.now\n  PICKED = [ 1, 2, 3 ].sample\n  def self.made = Time.now\n  def self.pick = [ 1, 2, 3 ].sample\n" \
                        "  def self.telling = Teller.today\n  def self.written = File.mtime(__FILE__)\n  def self.evaluated = eval(\"Time.now\")\n" \
                        "  def self.named = eval(\"Time.now\", binding, \"(made)\")\nend\n",
        "own.rb" => "module Own\n  def self.now = Time.now\n  def self.today = Teller.today\n  def self.made = Library.made\n  def self.pick = Library.pick\n" \
                    "  def self.telling = Library.telling\n  def self.load_library(dir, name = \"library.rb\") = load(File.join(dir, name))\n" \
                    "  def self.written = File.mtime(__FILE__)\n  def self.known = File.stat(__FILE__).ctime\n  def self.open = File.open(__FILE__, &:mtime)\n" \
                    "  def self.through = Library.written\n  def self.evaluated = instance_eval(\"Time.now\")\nend\n",
        "kept.rb" => "module Kept\n  AT = Time.now\n  PICKED = [ 1, 2, 3 ].sample\nend\n",
        "fetching.rb" => "module Fetching\n  KEPT = (TCPSocket.new(\"feeds.example\", 443) rescue :none)\nend\n",
        "dialing.rb" => "module Dialing\n  KEPT = (TCPSocket.new(\"hooks.example\", 443) rescue :none)\nend\n" }.each { |name, text| File.write(File.join(dir, name), text) }
      %w[teller library own].each { load File.join(dir, "#{_1}.rb") }
      DrawnAlone.watch(through: ->(file) { file.end_with?("/teller.rb") }) { |file| file.end_with?("/own.rb", "/kept.rb", "/fetching.rb") }
      yield dir
    end
  end

  def test_the_clock_is_a_watched_files_when_it_reads_it_itself_or_through_what_tells_the_time
    files do
      assert_equal({ "clock" => [ "Time.now" ] }, page { Own.now }.last)
      assert_equal({ "clock" => [ "Date.today" ] }, page { Own.today }.last, "through a helper that tells the time")
      assert_empty page { Own.made }.last, "a library keeps a time of its own, whoever called it"
      assert_empty page { Own.telling }.last, "and asks the time for itself"
      assert_empty page { [ Time.now, Date.today, Library.made ] }.last, "what no watched file asked for"
      assert_equal MOMENT, page { Library.made }.first, "the clock is stopped for all of them all the same"
    end
  end

  def test_the_time_a_file_was_written_is_the_clock_when_a_watched_file_asks_for_it_itself
    assert_equal({ "clock" => [ "File.atime" ] }, page { File.atime(__FILE__) }.last, "with nobody watched every read is noted")
    files do
      assert_equal({ "clock" => [ "File.mtime" ] }, page { Own.written }.last)
      assert_equal({ "clock" => [ "File#ctime" ] }, page { Own.known }.last, "asked of what is known of a file")
      assert_equal({ "clock" => [ "File#mtime" ] }, page { Own.open }.last, "or of the file as it is open")
      assert_empty page { Own.through }.last, "a library asks to know whether a file changed, and keeps the answer"
      assert_empty page { [ Library.written, File.mtime(__FILE__) ] }.last
    end
  end

  def test_text_run_through_eval_reads_for_the_file_that_ran_it
    files do
      assert_equal({ "clock" => [ "Time.now" ] }, page { Own.evaluated }.last)
      assert_empty page { Library.evaluated }.last, "a library's text is the library's"
      assert_equal({ "clock" => [ "Time.now" ] }, page { Library.named }.last, "text under a name somebody made up is nobody's to pass over")
    end
  end

  def test_chance_is_a_watched_files_when_no_file_being_loaded_stands_between
    files do |dir|
      before = DrawnAlone.apart.dup
      assert_equal({ "chance" => [ "sample" ] }, page { Own.pick }.last, "what a library draws because the watched file asked")
      assert_empty page { Library.pick }.last
      assert_empty page { Own.load_library(dir) }.last, "what a library reads and draws as it is loaded is its own, whoever loaded it"
      assert_equal before, DrawnAlone.apart
    end
  end

  def test_what_a_watched_file_reads_as_it_is_loaded_is_kept_apart_from_the_page_that_loaded_it
    files do |dir|
      before = DrawnAlone.apart.size
      assert_empty page { load File.join(dir, "kept.rb") }.last, "the file may keep what it read, for every page after"
      kept = File.join(dir, "kept.rb")
      assert_equal [ [ "clock", "Time.now", kept ], [ "chance", "sample", kept ] ], DrawnAlone.apart.drop(before)
    end
  end

  def test_a_refusal_met_as_a_file_is_loaded_is_kept_apart_with_the_file_that_keeps_what_it_was_answered
    files do |dir|
      before = DrawnAlone.apart.size
      assert_empty page { load File.join(dir, "fetching.rb") }.last, "the page that loaded the file is one of all that are drawn with what it kept"
      assert_equal :none, Fetching::KEPT
      assert_empty page { Own.load_library(dir, "dialing.rb") }.last
      assert_equal [ [ "outside", "feeds.example:443", File.join(dir, "fetching.rb") ], [ "outside", "hooks.example:443", File.join(dir, "dialing.rb") ] ],
                   DrawnAlone.apart.drop(before), "a library that is refused as it is loaded keeps it for every page, whichever watched file had it loaded"
      assert_equal({ "outside" => [ "feeds.example:443" ] }, page { TCPSocket.new("feeds.example", 443) rescue nil }.last, "a page that reaches out itself says so")
    end
  end

  def test_what_is_read_outside_any_page_or_on_another_thread_is_kept_apart
    files do
      DrawnAlone.hold(MOMENT, 7)
      before = DrawnAlone.apart.size
      Own.now
      Library.made
      TCPSocket.new("feeds.example", 443) rescue nil
      seen = page do
        Thread.new { Own.today }.join
        Thread.new { TCPSocket.new("hooks.example", 443) rescue nil }.join
        Thread.new { system("true") rescue nil }.join
        :drawn
      end
      assert_equal [ :drawn, {} ], seen, "what another thread reads is not the page's"
      taken = DrawnAlone.apart.drop(before)
      assert_equal [ %w[clock Time.now], %w[outside feeds.example:443], %w[clock Date.today], %w[outside hooks.example:443], [ "outside", "a process, true" ] ],
                   taken.map { _1.first(2) }
      assert taken.first.last.end_with?("/own.rb"), "with the watched file that asked"
      assert DrawnAlone.held?, "a process held before a page is held after it"
    end
  end

  def test_what_tells_the_time_is_found_among_the_gems_wherever_the_bundle_has_them
    Dir.mktmpdir do |dir|
      dir = File.realpath(dir)
      edge = "bundler/gems/rails-0a1b2c3d4e5f/activesupport"
      write = lambda do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(dir, path)))
        File.write(File.join(dir, path), text)
        File.join(dir, path)
      end
      telling = write.("#{edge}/lib/active_support/core_ext/date/calculations.rb", "module Edge\n  def self.today = Time.now.to_date\nend\n")
      other = write.("gems/local_time-3.0.2/lib/local_time.rb", "module Other\n  def self.today = Time.now.to_date\nend\n")
      asking = write.("host/app/asking.rb", "module Asking\n  def self.today = Edge.today\n  def self.other = Other.today\nend\n")
      [ telling, other, asking ].each { load _1 }
      spec = Struct.new(:full_gem_path)
      specs = { "activesupport" => spec.new(File.join(dir, edge)), "tzinfo" => spec.new("#{dir}/gems/tzinfo-2.0.6"), "actionview" => spec.new("#{dir}/gems/actionview-8.1.3") }
      through, unfound = DrawnAlone.tellers(specs, time: "#{dir}/ruby/time.rb")
      assert_empty unfound
      [ "#{edge}/lib/active_support/time_with_zone.rb", "#{edge}/lib/active_support/values/time_zone.rb", "#{edge}/lib/active_support/duration/iso8601_parser.rb",
        "#{edge}/lib/active_support/core_ext/string/conversions.rb", "gems/tzinfo-2.0.6/lib/tzinfo/timezone.rb", "gems/actionview-8.1.3/lib/action_view/helpers/date_helper.rb",
        "gems/actionview-8.1.3/lib/action_view/helpers/tags/date_select.rb", "ruby/time.rb" ].each { assert through.(File.join(dir, _1)), _1 }
      [ "#{edge}/lib/active_support/cache.rb", "#{edge}/lib/active_support/notifications/instrumenter.rb", "bundler/gems/rails-0a1b2c3d4e5f/activerecord/lib/active_record/timestamp.rb",
        "gems/actionview-8.1.3/lib/action_view/helpers/tag_helper.rb", "gems/local_time-3.0.2/lib/local_time.rb", "gems/activesupport-8.1.3/lib/active_support/time_with_zone.rb",
        "host/app/asking.rb" ].each { refute through.(File.join(dir, _1)), _1 }
      DrawnAlone.watch(through: through) { |file| file.start_with?("#{dir}/host/") }
      assert_equal({ "clock" => [ "Time.now" ] }, page { Asking.today }.last, "the framework from a checkout tells the time as a released one does")
      assert_empty page { Asking.other }.last, "another gem that keeps a time keeps it for itself"

      assert_equal [ "tzinfo", "Ruby's library of times" ], DrawnAlone.tellers(specs.except("tzinfo"), time: nil).last, "what is not found is said"
      assert DrawnAlone.tellers.first.(Time.method(:parse).source_location.first), "Ruby's own library of times is found where it is defined"
    end
  end
end
