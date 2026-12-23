# frozen_string_literal: true

# script/drawn_alone.rb: what keeps a page alone while it is drawn, and
# what is noted of what it reads besides its files. Plain Ruby, with no
# host to start and no connection made: every connection a test reaches
# for is refused before anything is asked of the network.
#
#   ruby test/script/drawn_alone_test.rb
require "minitest/autorun"
require "erb"
require "net/http"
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
    refute_equal SecureRandom.hex(16), SecureRandom.hex(16)
    refute_equal Array.new(8) { rand }, page { Array.new(8) { rand } }.first, "and chance is chance again"
  end

  def test_a_process_that_only_loads_the_file_keeps_its_connections
    listening = TCPServer.new("127.0.0.1", 0)
    port = listening.addr[1]
    reach = lambda do
      [ -> { TCPSocket.new("127.0.0.1", port).close }, -> { Socket.tcp("127.0.0.1", port, &:close) },
        -> { Socket.new(:INET, :STREAM).tap { _1.connect(Socket.sockaddr_in(port, "127.0.0.1")) }.close },
        -> { UDPSocket.new.tap { _1.connect("127.0.0.1", port) }.close }, -> { UDPSocket.new.tap { _1.send("?", 0, "127.0.0.1", port) }.close },
        -> { Addrinfo.getaddrinfo("localhost", port) }, -> { Socket.getaddrinfo("localhost", port) }, -> { IPSocket.getaddress("localhost") },
        -> { Addrinfo.tcp("localhost", port) }, -> { Addrinfo.udp("localhost", port) }, -> { Addrinfo.ip("localhost") } ].map { (_1.call; :reached) rescue $!.class }
    end
    assert_equal [ :reached ] * 11, reach.call, "the machine's own address, with nothing held"
    Dir.mktmpdir do |dir|
      at = File.join(dir, "s")
      beside = UNIXServer.new(at)
      assert UNIXSocket.new(at).tap(&:close)
      assert_equal [ DrawnAlone::Refused, { "outside" => [ "the socket at #{at}" ] } ], page { UNIXSocket.new(at) rescue $!.class }
      beside.close
    end
    refused, seen = page(&reach)
    assert_equal [ DrawnAlone::Refused ] * 11, refused, "and the same while a page is drawn: nothing listens as the host there"
    assert_equal [ "127.0.0.1:#{port}", "the name localhost" ], seen["outside"]
    assert_equal [ :reached ] * 11, reach.call, "and after"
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

  def test_what_is_drawn_by_chance_comes_from_the_pages_seed
    draw = lambda do
      [ SecureRandom.hex(8), SecureRandom.uuid, SecureRandom.random_number(1000), Random.new.rand(1000), Random.new_seed, Random.urandom(4).unpack1("H*"), rand(1000),
        Kernel.rand(1000), Random.rand(1000), (1..20).to_a.shuffle, (1..20).to_a.sample(3) ]
    end
    first, = page(7, &draw)
    again, = page(7, &draw)
    other, = page(8, &draw)
    assert_equal first, again, "the same seed, the same draw"
    first.zip(other).each { |one, another| refute_equal one, another }
  end

  def test_chance_that_is_no_id_is_noted_and_an_id_is_not
    assert_empty page { [ SecureRandom.hex(8), SecureRandom.uuid, SecureRandom.alphanumeric(8), SecureRandom.random_number(10), Random.new(3).rand, Random.urandom(2) ] }.last
    assert_empty page { [ [ 1, 2, 3 ].shuffle(random: Random.new(1)), [ 1, 2, 3 ].sample(random: Random.new(1)) ] }.last, "a generator the page seeds itself"
    { "rand" => -> { rand(6) }, "Random.rand" => -> { Random.rand(6) }, "Random.random_number" => -> { Random.random_number(6) }, "Random.new" => -> { Random.new },
      "Random.new_seed" => -> { Random.new_seed }, "shuffle" => -> { [ 1, 2 ].shuffle }, "shuffle!" => -> { [ 1, 2 ].shuffle! }, "sample" => -> { [ 1, 2 ].sample } }.each do |word, drawing|
      assert_equal({ "chance" => [ word ] }, page(&drawing).last, word)
    end
    assert_equal({ "chance" => [ "rand" ] }, page { Kernel.rand + Kernel.rand }.last, "a word is noted once")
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
      "the name hooks.example" => -> { Socket.getaddrinfo("hooks.example", 443) } }.each do |to, reaching|
      refused, seen = page { reaching.call rescue $! }
      assert_kind_of DrawnAlone::Refused, refused, to
      assert_kind_of SocketError, refused
      assert_equal "no page reaches past the host while it is drawn (#{to})", refused.message
      assert_equal({ "outside" => [ to ] }, seen)
    end
    assert_equal [ "127.0.0.1", {} ], page { IPSocket.getaddress("127.0.0.1") }, "an address written in numbers is nobody's to look up"
  end

  # Ruby written for a test in files of its own: one that is watched,
  # as the host's own is, a library that keeps a time and draws for
  # itself, and a helper that tells the time.
  def files
    Dir.mktmpdir do |dir|
      { "teller.rb" => "module Teller\n  def self.today = Date.today\nend\n",
        "library.rb" => "module Library\n  MADE = Time.now\n  PICKED = [ 1, 2, 3 ].sample\n  def self.made = Time.now\n  def self.pick = [ 1, 2, 3 ].sample\n  def self.telling = Teller.today\nend\n",
        "own.rb" => "module Own\n  def self.now = Time.now\n  def self.today = Teller.today\n  def self.made = Library.made\n  def self.pick = Library.pick\n" \
                    "  def self.telling = Library.telling\n  def self.load_library(dir) = load(File.join(dir, \"library.rb\"))\nend\n",
        "kept.rb" => "module Kept\n  AT = Time.now\n  PICKED = [ 1, 2, 3 ].sample\nend\n" }.each { |name, text| File.write(File.join(dir, name), text) }
      %w[teller library own].each { load File.join(dir, "#{_1}.rb") }
      DrawnAlone.watch(through: ->(file) { file.end_with?("/teller.rb") }) { |file| file.end_with?("/own.rb", "/kept.rb") }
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
        :drawn
      end
      assert_equal [ :drawn, {} ], seen, "what another thread reads is not the page's"
      taken = DrawnAlone.apart.drop(before)
      assert_equal [ %w[clock Time.now], %w[outside feeds.example:443], %w[clock Date.today], %w[outside hooks.example:443] ], taken.map { _1.first(2) }
      assert taken.first.last.end_with?("/own.rb"), "with the watched file that asked"
      assert DrawnAlone.held?, "a process held before a page is held after it"
    end
  end
end
