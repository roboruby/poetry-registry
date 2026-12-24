# frozen_string_literal: true

# What keeps a page alone while it is drawn with no browser
# (script/draw_pages.rb), so that the same host on the same Poetry
# answers the same bytes whenever it is asked, and so that what a page
# reads besides its files is seen and said (script/drawn_reach.rb):
#
# - the clock is stopped at the moment a page is asked for, wherever
#   Ruby is asked for the time: Time.now, Time.new given no moment,
#   Date.today, DateTime.now, the wall clock asked of Process, and all
#   that is made of those;
# - what is drawn by chance comes from a seed of the page's own: the
#   bytes ids and tokens are made of (SecureRandom), a generator made
#   with no seed, the one behind rand, shuffle and sample, and the bytes
#   OpenSSL is asked for;
# - no connection is opened, no name is looked up, forward or back, no
#   datagram is sent to an address and no process is started: a process
#   has a clock, chance and a way out of its own, and one that is forked
#   takes its notes with it. Nothing listens as the host where pages are
#   drawn, so the machine's own addresses are refused as any other is,
#   where the socket is opened, and no socket is given an address to
#   wait at or made to listen, by itself or as a server is made. No
#   Ractor is made: it runs apart from the thread that draws, with
#   none of this held in it.
#
# A note is taken each time a page reads the clock, draws a number that
# is no id (rand, shuffle, sample, a generator of its own, a number
# asked of SecureRandom, bytes a watched file asks of it itself, a
# number or bytes asked of Random or OpenSSL by name, the system's own
# device) or reaches out (a connection, a lookup, a datagram, a
# process, a socket that waits, a Ractor): a page that does shows what
# it shows at that moment, on that draw and with no answer, and is not
# all of what it would show.
# The clock is read in more ways than by its name, and each is noted:
# a date or a time parsed with its year left out, which is filled in
# from the day (Date.parse, Date.strptime and the other ways Date
# reads a text that let the year be left out, the same of DateTime;
# Time's go through Time.now); and the time a file was written, which
# is no part of what the file holds and is another in every copy.
# A note taken on another thread than the one that draws, or while no
# page is drawn, belongs to no page, and is kept apart with where it was
# taken. A refusal met on a page is the page's and is kept apart
# besides, with the file that was refused and what the page was drawn
# for: whatever was refused may keep what it has then (a fallback, an
# empty answer) for every page after, and those meet no refusal.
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
# Text run through eval runs for the file that ran it, and is read as
# that file. Text run under a name somebody made up for it, in
# brackets as such names are written or as a path where no file
# stands, is read as a watched file's, for nobody can say whose it is:
# a frame whose file is not on disk is a watched file's.
#
# With no block every read is noted. What reaches out is noted whoever
# reaches. A read made while a file is being loaded is kept apart even
# as a page is drawn, and so is a refusal met then: what a file reads
# as it is loaded it may keep, for every page after and not for the one
# that loaded it. Whoever draws takes no note of the clock or of chance
# in what it does itself to make the host ready (unnoted).
#
# What is not Ruby's to stop is not stopped: a clock read below Ruby (a
# database asked for now, a date parsed in a library's own code), the
# bytes a cipher draws for itself, a text's hash, which Ruby seeds anew
# in each process, the number Ruby gives an object, which counts on
# from one page to the next, an id turned into a choice
# (hex(2).to_i(16) % 5 picks one of five, and an id is no draw here),
# a connection a library opens with no socket of Ruby's, and any call
# into C by a function's name (Fiddle, FFI), which reads the clock,
# draws by chance and reaches out with no hook in the way. Which of
# those libraries are loaded is said (below), for whoever draws to
# answer for no page then; who loaded one is not: the loaders rename
# require to wrap it, and a hook put before theirs would be called by
# them without end.
#
# Nothing is held until hold is called: a process that only loads this
# file keeps its own clock, its own chance, its connections and its
# processes.
require "date"
require "securerandom"
require "socket"
require "time"

module DrawnAlone
  # What a page is told when it reaches out as it is drawn.
  Refused = Class.new(SocketError)
  # A file as it is loaded, by what Ruby calls where it runs.
  LOADING = /\A<top \(required\)>\z|(?:\A|[#.])(?:require|require_relative|load|autoload)\z/
  # Text run through eval, as Ruby names where it runs: by the file that ran it.
  EVALUATED = /\A\(eval at (.+):\d+\)\z/
  # The parts of a date that say which year it is in. One parsed with none of them is filled in from the day it is parsed on.
  DATED = %i[year cwyear seconds].freeze
  # The other ways a text is read as a date that let its year be left out, each by a form of its own.
  FORMS = %i[iso8601 xmlschema jisx0301].freeze
  # The wall clock, as Process is asked for it.
  WALL = [ Process::CLOCK_REALTIME, :GETTIMEOFDAY_BASED_CLOCK_REALTIME, :TIME_BASED_CLOCK_REALTIME ].freeze
  # The units Process gives a time in, as parts of a second.
  UNITS = { float_second: [ 1, :to_f ], float_millisecond: [ 1_000, :to_f ], float_microsecond: [ 1_000_000, :to_f ], second: [ 1, :to_i ],
            millisecond: [ 1_000, :to_i ], microsecond: [ 1_000_000, :to_i ], nanosecond: [ 1_000_000_000, :to_i ] }.freeze
  # Where the system gives out chance as a file.
  DEVICE = %r{\A/dev/u?random\z}
  # The libraries that call below Ruby by a function's name.
  BELOW = %w[Fiddle FFI].freeze
  # What a file asks the time through, by the gem it is of and where it
  # stands in the gem: the framework's times, dates, lengths of time and
  # zones, the library of zones, and the helpers a view shows a time
  # with. Ruby's own library of times is found where Time.parse is
  # defined.
  TELLERS = {
    "activesupport" => %r{\Alib/active_support/(?:core_ext/(?:time|date|date_time|date_and_time|numeric|integer|string)/|values/time_zone\.rb\z|
                          time_with_zone\.rb\z|duration\.rb\z|duration/)}x,
    "tzinfo" => //,
    "actionview" => %r{\Alib/action_view/helpers/(?:date_helper\.rb\z|form_options_helper\.rb\z|tags/)}
  }.freeze

  # Time.now, and Time.new given no moment.
  module Clock
    def now(**zone) = DrawnAlone.held? ? at(DrawnAlone.read("Time.now"), **zone) : super

    def new(*moment, **options) = DrawnAlone.held? && moment.empty? && options.except(:in).empty? ? now(**options) : super
  end

  # Date.today, and a date parsed with its year left out, which is filled in from the day below Ruby.
  module Day
    def today(start = Date::ITALY) = DrawnAlone.held? ? Time.at(DrawnAlone.read("Date.today")).to_date.new_start(start) : super

    def parse(*given, **options)
      DrawnAlone.dated("Date.parse") { _parse(*given.first(2), **options) }
      super
    end

    def strptime(*given)
      DrawnAlone.dated("Date.strptime") { _strptime(*given.first(2)) }
      super
    end

    FORMS.each do |form|
      define_method(form) do |*given, **options|
        DrawnAlone.dated("Date.#{form}") { public_send(:"_#{form}", *given.first(1), **options) }
        super(*given, **options)
      end
    end
  end

  module Moment
    def now(start = Date::ITALY) = DrawnAlone.held? ? Time.at(DrawnAlone.read("DateTime.now")).to_datetime.new_start(start) : super

    def parse(*given, **options)
      DrawnAlone.dated("DateTime.parse") { _parse(*given.first(2), **options) }
      super
    end

    def strptime(*given)
      DrawnAlone.dated("DateTime.strptime") { _strptime(*given.first(2)) }
      super
    end

    FORMS.each do |form|
      define_method(form) do |*given, **options|
        DrawnAlone.dated("DateTime.#{form}") { public_send(:"_#{form}", *given.first(1), **options) }
        super(*given, **options)
      end
    end
  end

  # The wall clock asked of Process, in the unit asked for. The clock that only counts is left to count.
  module Wall
    def clock_gettime(id, unit = :float_second)
      return super unless DrawnAlone.held? && WALL.include?(id) && UNITS.key?(unit)

      parts, as = UNITS.fetch(unit)
      (DrawnAlone.read("Process.clock_gettime").to_r * parts).public_send(as)
    end
  end

  # The time a file was written, read or made, asked of File by the file's path.
  module Stamped
    %i[mtime ctime atime birthtime].each do |time|
      define_method(time) do |*given|
        DrawnAlone.stamped("File.#{time}")
        super(*given)
      end
    end
  end

  # The same asked of a file that is open, or of what is known of a file.
  module StampedOpen
    %i[mtime ctime atime birthtime].each do |time|
      define_method(time) do
        DrawnAlone.stamped("File##{time}")
        super()
      end
    end
  end

  # What SecureRandom makes every value from: ids and tokens, of which no note is taken. A number asked of it by name is no id,
  # and neither are bytes a watched file asks for itself: a library asks for bytes to make an id or a token of, a page to show.
  module Bytes
    def bytes(count)
      DrawnAlone.drew_itself("SecureRandom.bytes")
      DrawnAlone.held? ? DrawnAlone.bytes(count) : super
    end

    def gen_random(count)
      DrawnAlone.drew_itself("SecureRandom.gen_random")
      DrawnAlone.held? ? DrawnAlone.bytes(count) : super
    end

    def random_bytes(*)
      DrawnAlone.drew_itself("SecureRandom.random_bytes")
      super
    end

    def random_number(...)
      DrawnAlone.drew("SecureRandom.random_number") unless DrawnAlone.formatting?
      super
    end

    def rand(...)
      DrawnAlone.drew("SecureRandom.rand") unless DrawnAlone.formatting?
      super
    end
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

    def urandom(count)
      return super unless DrawnAlone.held?

      DrawnAlone.drew("Random.urandom")
      DrawnAlone.bytes(count)
    end

    def bytes(...)
      DrawnAlone.drew("Random.bytes")
      super
    end

    def rand(...)
      DrawnAlone.drew("Random.rand")
      super
    end

    def random_number(...)
      DrawnAlone.drew("Random.random_number")
      super
    end
  end

  # The bytes OpenSSL is asked for by name. What a cipher draws for itself it draws below Ruby.
  module Ciphered
    def random_bytes(count)
      return super unless DrawnAlone.held?

      DrawnAlone.drew("OpenSSL::Random.random_bytes")
      DrawnAlone.bytes(count)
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

  # The system's own chance, opened as a file.
  module Opening
    def initialize(path = nil, *, **)
      DrawnAlone.drew(path) if path.is_a?(String) && path.match?(DEVICE)
      super
    end
  end

  # The same, read whole by its path.
  module ReadWhole
    %i[read binread readlines foreach].each do |reading|
      define_method(reading) do |path = nil, *given, **options, &block|
        DrawnAlone.drew(path) if path.is_a?(String) && path.match?(DEVICE)
        super(path, *given, **options, &block)
      end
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

  # What a socket for datagrams is sent to, named by host and port, and where it waits for what is sent to it.
  module Udp
    def connect(host = nil, port = nil, *)
      DrawnAlone.refuse("#{host}:#{port}") if DrawnAlone.held?
      super
    end

    def bind(host = nil, port = nil)
      DrawnAlone.refuse("a socket bound to #{host}:#{port}") if DrawnAlone.held?
      super
    end

    def send(message, flags = 0, host = nil, port = nil, *)
      DrawnAlone.refuse(port ? "#{host}:#{port}" : DrawnAlone.named(host)) if DrawnAlone.held? && host
      super
    end
  end

  # What a socket of any kind is sent with an address to send it to: a datagram needs no connection.
  module Sent
    def send(message, flags = 0, to = nil, *)
      DrawnAlone.refuse(DrawnAlone.named(to)) if DrawnAlone.held? && to
      super
    end

    def sendmsg(message, flags = 0, to = nil, *)
      DrawnAlone.refuse(DrawnAlone.named(to)) if DrawnAlone.held? && to
      super
    end

    def sendmsg_nonblock(message, flags = 0, to = nil, *, **)
      DrawnAlone.refuse(DrawnAlone.named(to)) if DrawnAlone.held? && to
      super
    end
  end

  # A socket of any kind, connected by its address, or given an address to wait at for whoever connects or sends to it:
  # nothing listens where pages are drawn.
  module Connected
    def connect(address, *)
      DrawnAlone.refuse(DrawnAlone.named(address)) if DrawnAlone.held?
      super
    end

    def connect_nonblock(address, *, **)
      DrawnAlone.refuse(DrawnAlone.named(address)) if DrawnAlone.held?
      super
    end

    def bind(address)
      DrawnAlone.refuse("a socket bound to #{DrawnAlone.named(address)}") if DrawnAlone.held?
      super
    end

    def listen(*)
      DrawnAlone.refuse("a socket that listens") if DrawnAlone.held?
      super
    end
  end

  # A server made by its class, which is bound and listens as it is made.
  module Served
    def initialize(*address)
      DrawnAlone.refuse("a server at #{address.join(":")}") if DrawnAlone.held?
      super
    end

    def listen(*)
      DrawnAlone.refuse("a socket that listens") if DrawnAlone.held?
      super
    end
  end

  # A connection opened, and a name looked up, forward or back, by Socket itself.
  module Opened
    def tcp(host = nil, port = nil, *, **)
      DrawnAlone.refuse("#{host}:#{port}") if DrawnAlone.held?
      super
    end

    def getaddrinfo(host = nil, *, **)
      DrawnAlone.look(host)
      super
    end

    def getnameinfo(address, flags = 0)
      DrawnAlone.look_back(address, flags)
      super
    end

    def gethostbyaddr(*)
      DrawnAlone.refuse("the name of an address") if DrawnAlone.held?
      super
    end

    def gethostbyname(host = nil)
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

  # An address asked for its name, or to connect, which is refused before a socket is made for it.
  module LookedBack
    def getnameinfo(flags = 0)
      DrawnAlone.look_back(self, flags)
      super
    end

    def connect(*, **)
      DrawnAlone.refuse(inspect_sockaddr) if DrawnAlone.held?
      super
    end
  end

  module Addressed
    def getaddress(host = nil)
      DrawnAlone.look(host)
      super
    end
  end

  # A name the resolver written in Ruby asks a name server for.
  module Resolved
    def fetch_resource(name, *)
      DrawnAlone.refuse("the name #{name}") if DrawnAlone.held?
      super
    end
  end

  # A process started by a function anything can call: a command in backticks, system, exec, spawn.
  module Started
    private

    def `(command)
      DrawnAlone.start(command)
      super
    end

    def system(*command, **)
      DrawnAlone.start(*command)
      super
    end

    def exec(*command, **)
      DrawnAlone.start(*command)
      super
    end

    def spawn(*command, **)
      DrawnAlone.start(*command)
      super
    end
  end

  # The same asked of Kernel by name.
  module StartedByName
    def `(command)
      DrawnAlone.start(command)
      super
    end

    def system(*command, **)
      DrawnAlone.start(*command)
      super
    end

    def exec(*command, **)
      DrawnAlone.start(*command)
      super
    end

    def spawn(*command, **)
      DrawnAlone.start(*command)
      super
    end
  end

  # The same asked of Process, which every library that starts one comes to, and a process this one turns into.
  module Spawned
    def spawn(*command, **)
      DrawnAlone.start(*command)
      super
    end

    def exec(*command, **)
      DrawnAlone.start(*command)
      super
    end

    def daemon(*)
      DrawnAlone.start("this process, apart from whoever started it")
      super
    end
  end

  # A process that is the other end of a pipe.
  module Piped
    def popen(*command, **)
      DrawnAlone.start(*command)
      super
    end
  end

  # A process started with a terminal of its own.
  module Terminal
    def spawn(*command)
      DrawnAlone.start(*command)
      super
    end

    def getpty(*command)
      DrawnAlone.start(*command)
      super
    end
  end

  # Where Ruby forks, whoever asked: a copy of this process would take its notes with it, and say nothing here.
  module Forked
    def _fork
      DrawnAlone.start("a fork of the host")
      super
    end
  end

  # A Ractor runs apart from the thread that draws, and none of what is held here is held in it.
  module RanApart
    def new(*, **)
      DrawnAlone.refuse("a Ractor") if DrawnAlone.held?
      super
    end
  end

  class << self
    # The moment the clock is stopped at; nil while it runs.
    attr_reader :moment

    def held? = !@moment.nil?

    # Stops the clock at +moment+, seeds chance from +seed+ and refuses every way out, from here on.
    def hold(moment, seed)
      install
      later
      @apart ||= []
      @generator = Random.new(seed)
      was = Kernel.srand(seed)
      @ran_on ||= was
      @moment = moment
    end

    # Lets the clock run again, chance be chance, connections be made and processes start.
    def release
      Kernel.srand(@ran_on) if @ran_on
      @moment = @generator = @notes = @thread = @ran_on = nil
    end

    # Runs the block as one page is drawn, at +moment+ and on +seed+,
    # and answers what it answered with the notes taken meanwhile on the
    # thread that draws: what read the clock ("clock"), what drew a
    # number that is no id ("chance") and what the page reached out for
    # ("outside"). A process that was not held before is not after.
    # +of+ says what the page is drawn for, to whoever reads the notes
    # kept apart: a refusal met on a page is kept there with it.
    def page(moment, seed, of = nil)
      was = held?
      hold(moment, seed)
      @notes, @thread, @of = {}, Thread.current, of
      [ yield, @notes ]
    ensure
      @notes = @thread = @of = nil
      release unless was
    end

    # The notes that are no page's: taken on another thread than the one
    # that draws, while no page was drawn, or as a file was loaded. Each
    # is its kind, its word and the file that asked: the nearest that is
    # watched, or the nearest of all where none is. A refusal met on a
    # page is the page's, and is kept here besides ("refused", with what
    # the page was drawn for after the file): whatever was refused may
    # keep what it has then for every page after, which meets no refusal
    # and takes no note.
    def apart = @apart.to_a.dup

    # Runs the block with no note taken on this thread of the clock or of
    # chance: for what whoever draws does itself to make the host ready,
    # which is no page's and which no file keeps. What reaches out there
    # is refused and noted all the same.
    def unnoted
      was, Thread.current[:drawn_alone_unnoted] = Thread.current[:drawn_alone_unnoted], true
      yield
    ensure
      Thread.current[:drawn_alone_unnoted] = was
    end

    # The libraries that call below Ruby by a function's name, where
    # they are loaded: what is called through one reads the clock, draws
    # by chance and reaches out with no hook in the way.
    def below = BELOW.select { Object.const_defined?(_1) }

    # Says whose reads of the clock and of chance are noted: the block
    # is given a file's path and says whether it is one to watch, and
    # +through+ says of a path whether it is a helper that tells the
    # time, which a watched file reads the clock through.
    def watch(through: ->(_) { false }, &own)
      @own, @through = own, through
      @watched = {}
      @tells = {}
    end

    # What tells the time among the gems a host is bundled with
    # (+specs+, by name): [what says of a path whether it is a file one
    # asks the time through, the libraries that could not be found].
    # Each gem is found where the bundle has it, whatever its folder is
    # called, so one that comes from a checkout is known as one that was
    # installed is. A library that is not found tells the time unseen:
    # whoever draws must then answer for no page.
    def tellers(specs = Gem.loaded_specs, time: Time.method(:parse).source_location&.first)
      found = TELLERS.filter_map do |gem, files|
        root = specs[gem]&.full_gem_path or next
        [ [ root, (File.realpath(root) rescue root) ].uniq.map { File.join(_1, "") }, files ]
      end
      through = lambda do |path|
        path == time || found.any? { |roots, files| roots.any? { path.start_with?(_1) && path.delete_prefix(_1).match?(files) } }
      end
      [ through, TELLERS.keys.reject { specs[_1] } + (time ? [] : [ "Ruby's library of times" ]) ]
    end

    def bytes(count) = @generator.bytes(count)

    def seed = @generator.rand(2**64)

    # The moment, for +word+, which reads the clock.
    def read(word)
      note("clock", word)
      @moment
    end

    # Notes that +word+ read the day, when the parts the block finds in
    # what is parsed leave the year out. What cannot be parsed reads
    # nothing, and says so itself where it is parsed.
    def dated(word)
      return unless held?

      parts = yield
      note("clock", word) if parts.is_a?(Hash) && !parts.empty? && (parts.keys & DATED).empty?
    rescue ArgumentError, TypeError
      nil
    end

    # Notes that +word+ read the time a file was written. It is the
    # clock's as any other read is: a watched file's when the file asks
    # itself. The libraries ask all day, to know whether a file changed,
    # and keep it to themselves.
    def stamped(word)
      note("clock", word) if held?
    end

    def drew(word)
      note("chance", word) if held?
    end

    # Notes that +word+ drew bytes, when the file that asked for them is
    # a watched one itself. With nobody said to watch, when whoever asked
    # is not the library that makes ids of them. Bytes asked for from
    # this file are the ones random_bytes passes down, which were noted
    # where they were asked for.
    def drew_itself(word)
      return unless held?

      asked = caller_locations(2)
      return if asked.first.path == __FILE__

      path = asked.lazy.filter_map { file_of(_1) }.first
      note("chance", word) if @own ? path && watched?(path) : !path.to_s.end_with?("/random/formatter.rb")
    end

    # Whether SecureRandom is asked by its own library, which makes an id of what it draws.
    def formatting? = caller_locations(2, 1).first&.path.to_s.end_with?("/random/formatter.rb")

    def refuse(to)
      note("outside", to)
      raise Refused, "no page reaches past the host while it is drawn (#{to})"
    end

    # Refuses to start the process +command+ names.
    def start(*command)
      refuse("a process, #{command.flatten.grep(String).join(" ").strip[0, 80]}") if held?
    end

    # Refuses to look +host+ up, unless it is an address written in numbers, which nobody is asked for.
    def look(host)
      refuse("the name #{host}") if held? && host && !host.to_s.match?(/\A(?:\d{1,3}(?:\.\d{1,3}){3}|[\h.]*:[\h:.%\w]*|)\z/)
    end

    # Refuses to ask whose +address+ is, unless the answer asked for is the address in numbers.
    def look_back(address, flags)
      return unless held? && (flags.to_i & Socket::NI_NUMERICHOST).zero?

      refuse("the name of #{address.is_a?(Array) ? address.values_at(2, 1).join(":") : named(address)}")
    end

    # An address a socket is connected to, as a person reads it.
    def named(address)
      (address.is_a?(Addrinfo) ? address : Addrinfo.new(address)).inspect_sockaddr
    rescue StandardError
      "an address that cannot be read"
    end

    private

    def note(kind, word)
      return if kind != "outside" && Thread.current[:drawn_alone_unnoted]

      ran = caller_locations(2).reject { _1.path == __FILE__ && !_1.label.to_s.end_with?("page") }
      ran = ran.take_while { _1.path != __FILE__ }
      loading = ran.index { _1.label.to_s.match?(LOADING) } if @own
      by = kind == "outside" ? reached_by(ran, loading) : asked_by(kind, ran) if @own
      return unless by || kind == "outside" || @own.nil?

      by ||= ran.filter_map { file_of(_1) }.first.to_s
      if @notes && Thread.current == @thread && !loading
        (@notes[kind] ||= []).then { _1 << word unless _1.include?(word) }
        keep([ "refused", word, by, @of ]) if kind == "outside"
      else
        keep([ kind, word, by ])
      end
    end

    def keep(taken)
      @apart << taken unless @apart.include?(taken)
    end

    # The watched file that reached out, going out from where it did.
    # While a file is being loaded that is the file itself or what it
    # called, and no file further out: the file being loaded is the one
    # that keeps what it was answered, whoever had it loaded.
    def reached_by(ran, loading)
      ran = ran.first(loading + 1) if loading
      ran.filter_map { file_of(_1) }.find { watched?(_1) }
    end

    # The file a frame runs for: its own; for text run through eval,
    # the file that ran it; and for text run or compiled under a name
    # somebody made up, that name. nil for text under no name, and for
    # the script a process was started with or any other file named
    # from the folder the process stands in, which are passed over for
    # who ran them. What Ruby runs of its own goes by the path of
    # whoever called it, and is read as that file.
    def file_of(frame)
      path = frame.path.to_s
      path = path[EVALUATED, 1] || path
      path unless path.empty? || path == $PROGRAM_NAME || (!path.start_with?("/", "(") && on_disk?(path))
    end

    # A name in brackets, as made-up names are written, and any name
    # that is no file on disk is one somebody made up for a text: it is
    # read as a watched file's, for nobody can say whose the text is.
    def watched?(path) = @own && @watched.fetch(path) { @watched[path] = path.start_with?("(") || !on_disk?(path) || @own.(path) }

    # Whether a file stands under the name +path+. It is remembered for
    # a whole path alone: a name read from the folder the process
    # stands in is another file once the process stands elsewhere.
    def on_disk?(path)
      return File.exist?(path) unless path.start_with?("/")

      (@on_disk ||= {}).fetch(path) { @on_disk[path] = File.exist?(path) }
    end

    # The watched file that asked for what was read, going out from the
    # read through +ran+, which ends where the page starts: for the
    # clock, the nearest file that does not tell the time, when it is
    # watched; for chance, the nearest watched file, when no file being
    # loaded comes before it.
    def asked_by(kind, ran)
      ran.each do |frame|
        path = file_of(frame) or next
        return path if watched?(path)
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
      Process.singleton_class.prepend(Wall)
      File.singleton_class.prepend(Stamped)
      File.prepend(StampedOpen)
      File::Stat.prepend(StampedOpen)
      SecureRandom.singleton_class.prepend(Bytes)
      Random.singleton_class.prepend(Generators)
      Kernel.singleton_class.prepend(Drawn)
      Kernel.prepend(Function)
      Array.prepend(Picked)
      File.prepend(Opening)
      IO.singleton_class.prepend(ReadWhole)
      TCPSocket.prepend(Tcp)
      UNIXSocket.prepend(Unix) if defined?(UNIXSocket)
      UDPSocket.prepend(Udp)
      BasicSocket.prepend(Sent)
      Socket.prepend(Connected)
      TCPServer.prepend(Served)
      UNIXServer.prepend(Served) if defined?(UNIXServer)
      Ractor.singleton_class.prepend(RanApart) if defined?(Ractor)
      Socket.singleton_class.prepend(Opened)
      Addrinfo.singleton_class.prepend(Looked)
      Addrinfo.prepend(LookedBack)
      IPSocket.singleton_class.prepend(Addressed)
      Kernel.prepend(Started)
      Kernel.singleton_class.prepend(StartedByName)
      Process.singleton_class.prepend(Spawned)
      Process.singleton_class.prepend(Forked)
      IO.singleton_class.prepend(Piped)
    end

    # What can only be held once it is loaded, which a host may do at any
    # time: OpenSSL's bytes, the resolver written in Ruby and a process
    # started with a terminal. Looked for again each time a page is drawn.
    def later
      @later ||= {}
      { "OpenSSL::Random" => Ciphered, "Resolv::DNS" => Resolved, "PTY" => Terminal }.each do |name, hook|
        next if @later[name] || !Object.const_defined?(name)

        @later[name] = true
        held = Object.const_get(name)
        hook == Resolved ? held.prepend(hook) : held.singleton_class.prepend(hook)
      end
    end
  end
end
