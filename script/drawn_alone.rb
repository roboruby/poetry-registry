# frozen_string_literal: true

# What keeps a page alone while it is drawn with no browser
# (script/draw_pages.rb), so that the same host on the same Poetry
# answers the same bytes whenever it is asked, and so that what a page
# reads besides its files is seen and said (script/drawn_reach.rb):
#
# - the clock is stopped at the moment a page is asked for, wherever
#   Ruby is asked for the time: Time.now, Time.new given no moment,
#   Date.today, DateTime.now, and all that is made of those;
# - what is drawn by chance comes from a seed of the page's own: the
#   bytes ids and tokens are made of (SecureRandom), a generator made
#   with no seed, and the one behind rand, shuffle and sample;
# - no connection is opened and no name is looked up. Nothing listens
#   as the host where pages are drawn, so the machine's own addresses
#   are refused as any other is, where the socket is opened.
#
# A note is taken each time a page reads the clock, draws a number that
# is no id (rand, shuffle, sample, a generator of its own) or reaches
# for a connection: a page that does shows what it shows at that moment,
# on that draw and with no answer, and is not all of what it would show.
# A note taken on another thread than the one that draws, or while no
# page is drawn, belongs to no page, and is kept apart with where it was
# taken.
#
# Whose reads of the clock and of chance are noted is said with watch,
# given a block that knows a file to watch (the host's own, Poetry's)
# and what tells the time (the helpers a file asks the time through).
# Going out from a read to where the page starts:
#
# - the clock is a watched file's when that file reads it itself, or
#   through what tells the time and nothing else. A library keeps times
#   of its own all day (when a loader was made, when a query began),
#   whoever called it, and those are no page's;
# - chance is a watched file's when the file is met before any file
#   that is only being loaded: what a library draws because the host's
#   Ruby asked is the page's, what it draws as it is loaded is not.
#
# With no block every read is noted. A connection is noted whoever
# reaches for it. A read made while a file is being loaded is kept
# apart even as a page is drawn: what a file reads as it is loaded it
# may keep, for every page after and not for the one that loaded it.
#
# What is not Ruby's to stop is not stopped: a clock read below Ruby
# (Process.clock_gettime, a date parsed with parts left out, which is
# filled in from the day), the bytes a cipher draws for itself, a
# connection a library opens with no socket of Ruby's, a process a page
# starts.
#
# Nothing is held until hold is called: a process that only loads this
# file keeps its own clock, its own chance and its connections.
require "date"
require "securerandom"
require "socket"

module DrawnAlone
  # What a page is told when it opens a connection as it is drawn.
  Refused = Class.new(SocketError)
  # A file as it is loaded, by what Ruby calls where it runs.
  LOADING = /\A<top \(required\)>\z|(?:\A|[#.])(?:require|require_relative|load|autoload)\z/

  # Time.now, and Time.new given no moment.
  module Clock
    def now(**zone) = DrawnAlone.held? ? at(DrawnAlone.read("Time.now"), **zone) : super

    def new(*moment, **options) = DrawnAlone.held? && moment.empty? && options.except(:in).empty? ? now(**options) : super
  end

  module Day
    def today(start = Date::ITALY) = DrawnAlone.held? ? Time.at(DrawnAlone.read("Date.today")).to_date.new_start(start) : super
  end

  module Moment
    def now(start = Date::ITALY) = DrawnAlone.held? ? Time.at(DrawnAlone.read("DateTime.now")).to_datetime.new_start(start) : super
  end

  # What SecureRandom makes every value from: ids and tokens, of which no note is taken.
  module Bytes
    def bytes(count) = DrawnAlone.held? ? DrawnAlone.bytes(count) : super

    def gen_random(count) = DrawnAlone.held? ? DrawnAlone.bytes(count) : super
  end

  # A generator made with no seed, the seed and the bytes the system would give, and the generator behind rand asked by name.
  module Generators
    def new(*seed)
      return super unless DrawnAlone.held? && seed.empty?

      DrawnAlone.drew("Random.new")
      super(DrawnAlone.seed)
    end

    def new_seed
      return super unless DrawnAlone.held?

      DrawnAlone.drew("Random.new_seed")
      DrawnAlone.seed
    end

    def urandom(count) = DrawnAlone.held? ? DrawnAlone.bytes(count) : super

    def rand(...)
      DrawnAlone.drew("Random.rand")
      super
    end

    def random_number(...)
      DrawnAlone.drew("Random.random_number")
      super
    end
  end

  # rand, called on Kernel.
  module Drawn
    def rand(...)
      DrawnAlone.drew("rand")
      super
    end
  end

  # rand, called as a function.
  module Function
    private

    def rand(...)
      DrawnAlone.drew("rand")
      super
    end
  end

  # shuffle and sample, which draw from the generator behind rand unless they are given another.
  module Picked
    def shuffle(*, **given)
      DrawnAlone.drew("shuffle") unless given.key?(:random)
      super
    end

    def shuffle!(*, **given)
      DrawnAlone.drew("shuffle!") unless given.key?(:random)
      super
    end

    def sample(*, **given)
      DrawnAlone.drew("sample") unless given.key?(:random)
      super
    end
  end

  # A connection by TCP, as it is made.
  module Tcp
    def initialize(host = nil, port = nil, *, **)
      DrawnAlone.refuse("#{host}:#{port}") if DrawnAlone.held?
      super
    end
  end

  # A connection to a socket that is a file.
  module Unix
    def initialize(path = nil, *)
      DrawnAlone.refuse("the socket at #{path}") if DrawnAlone.held?
      super
    end
  end

  # What a socket for datagrams is sent to.
  module Udp
    def connect(host = nil, port = nil, *)
      DrawnAlone.refuse("#{host}:#{port}") if DrawnAlone.held?
      super
    end

    def send(message, flags = 0, host = nil, port = nil, *)
      DrawnAlone.refuse("#{host}:#{port}") if DrawnAlone.held? && host
      super
    end
  end

  # A socket of any kind, connected by its address.
  module Connected
    def connect(address, *)
      DrawnAlone.refuse(DrawnAlone.named(address)) if DrawnAlone.held?
      super
    end

    def connect_nonblock(address, *, **)
      DrawnAlone.refuse(DrawnAlone.named(address)) if DrawnAlone.held?
      super
    end
  end

  # A connection opened, and a name looked up, by Socket itself.
  module Opened
    def tcp(host = nil, port = nil, *, **)
      DrawnAlone.refuse("#{host}:#{port}") if DrawnAlone.held?
      super
    end

    def getaddrinfo(host = nil, *, **)
      DrawnAlone.look(host)
      super
    end
  end

  # A name looked up for its addresses.
  module Looked
    def getaddrinfo(host = nil, *, **)
      DrawnAlone.look(host)
      super
    end

    def tcp(host = nil, *)
      DrawnAlone.look(host)
      super
    end

    def udp(host = nil, *)
      DrawnAlone.look(host)
      super
    end

    def ip(host = nil)
      DrawnAlone.look(host)
      super
    end
  end

  module Addressed
    def getaddress(host = nil)
      DrawnAlone.look(host)
      super
    end
  end

  class << self
    # The moment the clock is stopped at; nil while it runs.
    attr_reader :moment

    def held? = !@moment.nil?

    # Stops the clock at +moment+, seeds chance from +seed+ and refuses every connection, from here on.
    def hold(moment, seed)
      install
      @apart ||= []
      @generator = Random.new(seed)
      was = Kernel.srand(seed)
      @ran_on ||= was
      @moment = moment
    end

    # Lets the clock run again, chance be chance and connections be made.
    def release
      Kernel.srand(@ran_on) if @ran_on
      @moment = @generator = @notes = @thread = @ran_on = nil
    end

    # Runs the block as one page is drawn, at +moment+ and on +seed+,
    # and answers what it answered with the notes taken meanwhile on the
    # thread that draws: what read the clock ("clock"), what drew a
    # number that is no id ("chance") and where a connection was opened
    # to ("outside"). A process that was not held before is not after.
    def page(moment, seed)
      was = held?
      hold(moment, seed)
      @notes, @thread = {}, Thread.current
      [ yield, @notes ]
    ensure
      @notes = @thread = nil
      release unless was
    end

    # The notes that are no page's: taken on another thread than the one
    # that draws, or while no page was drawn. Each is its kind, its word
    # and the file that asked: the nearest that is watched, or the
    # nearest of all where none is.
    def apart = @apart.to_a.dup

    # Says whose reads of the clock and of chance are noted: the block
    # is given a file's path and says whether it is one to watch, and
    # +through+ says of a path whether it is a helper that tells the
    # time, which a watched file reads the clock through.
    def watch(through: ->(_) { false }, &own)
      @own, @through = own, through
      @watched = {}
      @tells = {}
    end

    def bytes(count) = @generator.bytes(count)

    def seed = @generator.rand(2**64)

    # The moment, for +word+, which reads the clock.
    def read(word)
      note("clock", word)
      @moment
    end

    def drew(word)
      note("chance", word) if held?
    end

    def refuse(to)
      note("outside", to)
      raise Refused, "no page reaches past the host while it is drawn (#{to})"
    end

    # Refuses to look +host+ up, unless it is an address written in numbers, which nobody is asked for.
    def look(host)
      refuse("the name #{host}") if held? && host && !host.to_s.match?(/\A(?:\d{1,3}(?:\.\d{1,3}){3}|[\h.]*:[\h:.%\w]*|)\z/)
    end

    # An address a socket is connected to, as a person reads it.
    def named(address)
      (address.is_a?(Addrinfo) ? address : Addrinfo.new(address)).inspect_sockaddr
    rescue StandardError
      "an address that cannot be read"
    end

    private

    def note(kind, word)
      ran = caller_locations(2).reject { _1.path == __FILE__ && !_1.label.to_s.end_with?("page") }
      ran = ran.take_while { _1.path != __FILE__ }
      by = asked_by(kind, ran) if @own
      return unless by || kind == "outside" || @own.nil?

      loaded = @own && kind != "outside" && ran.any? { _1.label.to_s.match?(LOADING) }
      if @notes && Thread.current == @thread && !loaded
        (@notes[kind] ||= []).then { _1 << word unless _1.include?(word) }
      else
        taken = [ kind, word, by || ran.first&.path.to_s ]
        @apart << taken unless @apart.include?(taken)
      end
    end

    # The watched file that asked for what was read, going out from the
    # read through +ran+, which ends where the page starts: for the
    # clock, the nearest file that does not tell the time, when it is
    # watched; for chance, the nearest watched file, when no file being
    # loaded comes before it.
    def asked_by(kind, ran)
      ran.each do |frame|
        path = frame.path.to_s
        return path if @watched.fetch(path) { @watched[path] = @own.(path) }
        return if kind == "clock" ? !@tells.fetch(path) { @tells[path] = @through.(path) } : frame.label.to_s.match?(LOADING)
      end
      nil
    end

    def install
      return if @installed

      @installed = true
      Time.singleton_class.prepend(Clock)
      Date.singleton_class.prepend(Day)
      DateTime.singleton_class.prepend(Moment)
      SecureRandom.singleton_class.prepend(Bytes)
      Random.singleton_class.prepend(Generators)
      Kernel.singleton_class.prepend(Drawn)
      Kernel.prepend(Function)
      Array.prepend(Picked)
      TCPSocket.prepend(Tcp)
      UNIXSocket.prepend(Unix) if defined?(UNIXSocket)
      UDPSocket.prepend(Udp)
      Socket.prepend(Connected)
      Socket.singleton_class.prepend(Opened)
      Addrinfo.singleton_class.prepend(Looked)
      IPSocket.singleton_class.prepend(Addressed)
    end
  end
end
