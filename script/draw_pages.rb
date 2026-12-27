#!/usr/bin/env ruby
# frozen_string_literal: true

# Draws pages of the pilot host this file stands in, with no browser, for
# script/drawn_reach.rb to hold against the same pages on another Poetry.
# The host is loaded into this process in the environment a proof starts
# it in (development), and each page is asked of it as a browser asks
# and as a script asks that reads it with no browser, through every
# layer a request passes. So that the same host on the same
# Poetry answers the same bytes whenever it is asked, the host stands
# alone from the moment it is loaded (script/drawn_alone.rb): the clock
# stopped at one moment, what is drawn by chance drawn from one seed, no
# connection opened; and each request stands alone besides: a session of
# its own, chance seeded again from the address, one secret to sign
# with, and a database of its own whose rows are taken back afterwards.
# A process draws at one of the moments and on one of the draws a page
# is asked for (DrawnReach::TIMES) from before the host is loaded, so
# what the host reads as it starts and keeps is read then too.
#
# What a page reads besides its files is said with the page, for it is
# then more than was drawn: the database, which holds no row on either
# side; the clock and chance, where Ruby of the host's or of Poetry's
# own asks for them as the page is drawn; a connection or a process,
# which is refused. The host's own is every file of the copy it runs
# from, an item's demo with the rest, short of the scripts that draw.
# What is read so outside any page, as the host starts, as a file is
# loaded or on a thread of its own, is said for the whole host, or for
# the item whose file read it; so is a refusal met as a page is drawn,
# for the file that met it may answer every page after from what it
# kept, and a library that calls below Ruby, once the host has loaded
# one. The log keeps nothing and reads no clock, and the tables are
# made with no note taken: that is the drawing's own work.
#
# A template still says in the page which file it was drawn from, as
# the host has it do in development, with Poetry's files named from
# Poetry's root, since the two sides keep Poetry in different places.
#
#   ruby script/draw_pages.rb frame OUT
#     what every page of this host stands in, as JSON: the components that
#     do not load ("unloaded", each with why; nothing else is read while
#     there are any), the middleware a request passes ("stack"), how a
#     path none of the routes takes is answered ("nowhere"), the folders
#     of Poetry the host serves files from ("served") and what the host
#     read outside any page ("apart")
#   ruby script/draw_pages.rb pages NAMES OUT SLICE OF TIME
#     draws the items of the file NAMES, every OF-th from SLICE on, as a
#     page is asked for at the TIME-th of the moments and draws, and
#     writes OUT: a line of JSON for each, and a last one with what the
#     host read outside any page. A script map is written once, with
#     the first page that holds it
ENV["RAILS_ENV"] = "development"
ENV["TZ"] = "UTC"
mode, *given = ARGV
abort "usage: script/draw_pages.rb frame OUT | pages NAMES OUT SLICE OF TIME" unless %w[frame pages].include?(mode) && given.size == (mode == "frame" ? 1 : 5)
out = File.expand_path(mode == "frame" ? given[0] : given[1])
# Told to stop, it stops at once: the host would take the signal for a page's error and answer it as one.
%w[TERM INT HUP].each { |signal| trap(signal) { exit!(1) } }
# A database of this process's own, beside what it writes.
ENV["DATABASE_URL"] = "sqlite3:#{out}.sqlite3"

# The host's bundle first: what is loaded before it is not the bundle's to choose.
require_relative "../config/boot"
require_relative "drawn_reach"
require_relative "drawn_alone"

# When this process draws: the moment its clock is stopped at and the seed it draws by chance from.
TIME = DrawnReach::TIMES.keys.fetch(mode == "frame" ? 0 : given[4].to_i)
MOMENT = Time.utc(*DrawnReach::TIMES.fetch(TIME).first)
SEED = DrawnReach::TIMES.fetch(TIME).last
# The host's own Ruby and templates, and all of Poetry's: whose reads of the clock and of chance are a page's.
HOME = File.realpath(File.expand_path("..", __dir__))
POETRY = File.realpath(File.expand_path("../poetry", HOME))
# What a file asks the time through, found among the gems the host is bundled with, and what could not be found there.
THROUGH, UNFOUND = DrawnAlone.tellers
DrawnAlone.watch(through: THROUGH) { |file| DrawnReach.watched?(file, HOME, POETRY) }
DrawnAlone.hold(MOMENT, SEED)

# A log that keeps nothing, and so reads no clock to date a line with.
require "active_support"
require "active_support/logger"
class Mute < ActiveSupport::Logger
  def add(*) = true
end

# No file changes under a host while its pages are drawn, so it is spared looking through all of them for one that did before
# each request.
class Still
  def initialize(*) = nil

  def updated? = false

  def execute = nil

  def execute_if_updated = false
end

require_relative "../config/application"
Rails.application.config.secret_key_base = DrawnReach::SECRET
Rails.application.config.logger = Mute.new(IO::NULL)
Rails.application.config.file_watcher = Still
Rails.application.initialize!
Rails.application.reload_routes_unless_loaded if Rails.application.respond_to?(:reload_routes_unless_loaded)

# What the drawing asks of the host, and what the host says of a path.
module Draw
  POETRY = ::POETRY
  HOME = ::HOME
  VERBS = %w[GET HEAD POST PUT PATCH DELETE OPTIONS].freeze
  # An asset's path as the host serves it: its name with a stamp of its content.
  STAMPED = /-([0-9a-zA-Z]{7,128})\.(?!digested)(?:[^.]|\.map)+\z/
  # What every request is sent with, whoever asks.
  ASKED = { "HTTP_HOST" => DrawnReach::HOST, "REMOTE_ADDR" => "127.0.0.1" }.freeze
  # What the database is asked that reads no row and writes none: how its tables are made, and where the request's own
  # changes begin and are taken back.
  APART = %w[SCHEMA TRANSACTION].freeze

  module_function

  # A template's name in the page that drew it, with Poetry's files named from Poetry's root.
  module Named
    def short_identifier = super.sub("#{Draw::POETRY}/", "poetry/")
  end

  # The same for a component drawn in Ruby, whose file is named around what it draws.
  module NamedAround
    def render_in(...)
      drawn = super
      file = self.class.identifier.to_s
      first, last = "<!-- BEGIN #{file} -->", "<!-- END #{file} -->"
      return drawn unless file.start_with?("#{Draw::POETRY}/") && drawn.is_a?(String) && drawn.start_with?(first) && drawn.end_with?(last)

      short = file.sub("#{Draw::POETRY}/", "poetry/")
      "<!-- BEGIN #{short} -->".html_safe + drawn[first.size...-last.size] + "<!-- END #{short} -->".html_safe
    end
  end

  # Asks the host for +address+ as +who+ would (a browser, when nobody is named), alone: at this process's moment, seeded from
  # its seed and the address, with what the database gains taken back. Answers the status, the headers, the body, a digest of
  # what the session holds afterwards, how many times the database was asked for its rows or given one, and the notes taken
  # of what the page read of the clock, drew by chance or reached for outside as it was drawn. +of+ is the item the page is
  # drawn for, which a refusal met on it is kept with.
  def ask(address, verb = "GET", who = DrawnReach::ASKERS.keys.first, of = nil)
    seed = Digest::SHA256.hexdigest("#{SEED} #{verb} #{address}")[0, 15].to_i(16)
    request = Rack::MockRequest.env_for("http://#{DrawnReach::HOST}#{address}", ASKED.merge(DrawnReach::ASKERS.fetch(who)).merge(method: verb))
    answer = nil
    read = 0
    counting = ->(*, query) { read += 1 unless APART.include?(query[:name]) }
    _, seen = DrawnAlone.page(MOMENT, seed, of) do
      ActiveSupport::Notifications.subscribed(counting, "sql.active_record") do
        ActiveRecord::Base.transaction(requires_new: true) do
          status, headers, body = Rails.application.call(request)
          text = +""
          body.each { text << _1 }
          body.close if body.respond_to?(:close)
          held = request["rack.session"].respond_to?(:to_hash) ? request["rack.session"].to_hash : {}
          answer = [ status, headers.to_h, text.force_encoding(Encoding::UTF_8), Catalog.digest(JSON.generate(held.sort_by { _1.first.to_s }))[0, 16] ]
          raise ActiveRecord::Rollback
        end
      end
    end
    answer << read << seen
  end

  # What the host read that is no one page's (DrawnReach.apart): [the lines that say why the pages drawn here do not answer
  # for it, what the items' own files read as they were loaded].
  def apart = DrawnReach.apart(DrawnAlone.apart, HOME, POETRY, UNFOUND, DrawnAlone.below)

  # The name of the cookie that holds the session, whose value is sealed another way every time.
  def cookie = Rails.application.config.session_options[:key].to_s

  # Whether the host serves +path+ as a file: an asset, or a file under public/ as the host looks for it.
  def serves?(path)
    return true if path.start_with?("#{Rails.application.config.assets.prefix}/")

    [ path, "#{path}.html", "#{path}/index.html" ].any? { File.file?(File.join(Rails.public_path, _1)) }
  end

  # Whether a route of the host takes +path+, by any verb or by one of +verbs+; a route that hands its paths on to another
  # app takes all of them.
  def answers?(path, verbs = VERBS)
    (@answers ||= {}).fetch([ path, verbs ]) do |asked|
      @answers[asked] = verbs.any? do |verb|
        request = ActionDispatch::Request.new(Rack::MockRequest.env_for("http://#{DrawnReach::HOST}#{path}", method: verb))
        found = false
        Rails.application.routes.router.recognize(request) { found = true }
        found
      end
    end
  end

  # Whether a layer a request passes is Poetry's own: its class is defined in Poetry, or it is given a folder of Poetry's.
  def own?(layer)
    defined_in = (Object.const_source_location(layer.name.to_s) || []).first.to_s
    given = layer.args.flatten.select { _1.is_a?(String) || _1.is_a?(Pathname) }.map(&:to_s)
    ([ defined_in ] + given).any? { |place| place.start_with?("#{POETRY}/") || (File.exist?(place) && File.realpath(place).start_with?("#{POETRY}/")) }
  rescue StandardError
    true
  end

  # The file the asset at +path+ is served from, named from the place it stands in: Poetry, the host, or a gem.
  def source(path)
    return unless path.start_with?("#{Rails.application.config.assets.prefix}/")

    logical = path.delete_prefix("#{Rails.application.config.assets.prefix}/")
    stamp = logical[STAMPED, 1]
    asset = Rails.application.assets.load_path.find(stamp ? logical.sub("-#{stamp}", "") : logical)
    return unless asset && (stamp.nil? || asset.digest == stamp)

    file = File.realpath(asset.path)
    return "poetry:#{file.delete_prefix("#{POETRY}/")}" if file.start_with?("#{POETRY}/")
    return "host:#{file.delete_prefix("#{HOME}/")}" if file.start_with?("#{HOME}/")

    gem = Gem.loaded_specs.values.find { file.start_with?("#{_1.full_gem_path}/") }
    gem ? "gem:#{gem.full_name}/#{file.delete_prefix("#{gem.full_gem_path}/")}" : "file:#{file}"
  end

  # The host's components that do not load, each folder with why.
  def unloaded
    Dir.glob("app/components/**/component.rb", base: HOME).sort.filter_map do |file|
      file.delete_prefix("app/components/").delete_suffix(".rb").camelize.constantize
      nil
    rescue StandardError, ScriptError => error
      [ File.dirname(file), "#{error.class}: #{error.message.lines.first.to_s.strip[0, 200]}" ]
    end
  end

  # What every page stands in. The answer to a path no route takes is the page the host shows whoever develops it: it
  # names the folders the host and Poetry stand in and the number Ruby gave the error, which are cut from it.
  def frame
    nowhere = %w[GET POST].map do |verb|
      status, headers, body, = ask("/drawn/nowhere", verb)
      cut = body.gsub(HOME, "").gsub(POETRY, "").gsub(/(data-exception-object-id=")\d+/) { $1 }
      whole = DrawnReach.read("/drawn/nowhere", status, headers, body, Draw).first
      whole.merge(DrawnReach.read("/drawn/nowhere", status, headers, cut, Draw).first.slice("body")).except("unseen")
    end
    served = Rails.application.config.assets.paths.map { File.realpath(_1) rescue _1.to_s }.select { _1.start_with?("#{POETRY}/") }
    { "unloaded" => [], "stack" => Rails.application.middleware.map { "#{_1.name}#{DrawnReach::OWN if own?(_1)}" }, "nowhere" => nowhere,
      "served" => served.map { _1.delete_prefix("#{POETRY}/") }.uniq.sort, "apart" => apart.first }
  end
end

ActionView::Template.prepend(Draw::Named)
# A component's template is named by the library that draws components, in a line of its own.
begin
  require "view_component/template"
  ViewComponent::Template::DataWithSource.prepend(Draw::Named)
  ViewComponent::Base.prepend(Draw::NamedAround)
rescue LoadError, NameError
  nil
end
ActiveRecord::Schema.verbose = false
# The tables are the drawing's to make, and the library that makes them draws by chance as it does: no note is taken of it.
DrawnAlone.unnoted { load File.join(Draw::HOME, "db/schema.rb") }
at_exit { Dir["#{out}.sqlite3*"].each { File.delete(_1) } }

if mode == "frame"
  unloaded = Draw.unloaded
  File.write(out, JSON.generate(unloaded.any? ? { "unloaded" => unloaded } : Draw.frame))
  exit
end

names = File.read(given[0]).split("\n")
slice, of = given[2].to_i, given[3].to_i
started_by = Process.ppid
# The script maps written so far: most pages hold the same one, and an item with
# controllers of its own, or built on one that has them, holds another (ItemScripts).
told = Set.new
File.open(out, "w") do |lines|
  lines.sync = true
  names.each_slice(of) do |group|
    name = group[slice] or next
    # Whoever started this is gone: nobody is left to read what it draws.
    exit!(1) unless Process.ppid == started_by

    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    line = { "name" => name, "maps" => {} }
    begin
      rows = 0
      seen = {}
      line["drawn"] = DrawnReach.asked(name).select { |_, _, time| time == TIME }.map do |address, who, time|
        status, headers, body, session, read, noted = Draw.ask(address, "GET", who, name)
        rows += read
        noted.each { |kind, words| seen[kind] = seen.fetch(kind, []) | words }
        page, map = DrawnReach.read(address, status, headers, body, Draw, as: who, at: time)
        line["maps"][page["map"]] = map if told.add?(page["map"])
        page.merge("session" => session)
      end
      # What the item's files say is the same whenever they are read: it is read once, where a page is first asked for.
      line["asks"] = (TIME.nil? ? DrawnReach.asks(name, Draw::HOME, Draw) : []) + DrawnReach.noted(seen)
      line["asks"] << "its page reads the database, which holds no row where the pages are drawn" if rows.positive?
    rescue StandardError, ScriptError => error
      # The maps it had come to stay with it: no later page writes them again.
      line = { "name" => name, "maps" => line["maps"], "failed" => "#{error.class}: #{error.message.lines.first.to_s.strip[0, 200]}" }
    end
    lines.puts JSON.generate(line.merge("seconds" => (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round(2)))
  end
  # The last line: what the host read that is no one page's, which also says that every page of this process was asked for.
  apart, loaded = Draw.apart
  lines.puts JSON.generate("apart" => apart, "loaded" => loaded)
end
