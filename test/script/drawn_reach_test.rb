# frozen_string_literal: true

# script/drawn_reach.rb: what a change in Poetry reaches, read from the
# pages as the pilot host draws them on both. Plain Ruby, with no host to
# start: a test makes Poetry's checkout with git, and the pilot host with
# its items, says what each side answers for every page, has that read
# and kept as a drawing is (DrawnReach.read), and asks for the answer the
# way script/prove asks (PoetryReach.reached). So a rule is held where it
# decides: a test that carries an item fails when the rule that must
# hold it again is taken out, and the other way round.
#
#   ruby test/script/drawn_reach_test.rb
require "minitest/autorun"
require "securerandom"
require_relative "made_host"
require_relative "../../script/poetry_reach"
require_relative "../../script/drawn_alone"

class DrawnReachTest < Minitest::Test
  include MadeHost

  CORE = "gems/poetry-core"
  MOTION = "gems/poetry-motion"
  # What every component stands on: a change to it reaches every item by the file rules.
  BASE = "#{CORE}/app/components/poetry/core/component.rb".freeze
  SCRIPTS = "#{MOTION}/app/javascript/poetry".freeze
  ENGINE = "#{SCRIPTS}/motion-kernel/engine.js".freeze
  PINS = <<~RUBY
    motion = File.expand_path("../app/javascript/poetry/motion", __dir__)
    pin "@poetry/motion", to: "poetry/motion/index.js"
    Dir.glob("*_controller.js", base: motion).each { |file| pin "@poetry/motion/\#{file.delete_suffix(".js")}", to: "poetry/motion/\#{file}" }
    pin "@poetry/motion/engine", to: "poetry/motion-kernel/engine.js", preload: false
  RUBY
  WAS = {
    BASE => "module Poetry\n  module Core\n    class Component\n      def call = tag.div\n    end\n  end\nend\n",
    "#{MOTION}/config/importmap.rb" => PINS,
    "#{SCRIPTS}/motion/index.js" => %(import DockController from "@poetry/motion/dock_controller"\nimport TiltController from "@poetry/motion/tilt_controller"\n),
    ENGINE => "export const animate = () => {}\n",
    "#{SCRIPTS}/motion/dock_controller.js" => %(import { animate } from "@poetry/motion/engine"\nexport default class extends Controller { connect() { animate() } }\n),
    "#{SCRIPTS}/motion/tilt_controller.js" => "export default class extends Controller {}\n"
  }.freeze
  # The base as it is now: what the file rules cannot follow to any one item.
  IS = { BASE => WAS[BASE].sub("tag.div", "tag.section") }.freeze
  ITEMS = { "docked" => %(<div data-controller="poetry--motion--dock"></div>\n), "plain" => "<p>Plain.</p>\n",
            "tilted" => %(<div data-controller="poetry--motion--tilt"></div>\n) }.freeze
  # The script map every page of the made host carries, and the pins it preloads.
  MAP = { "application" => "/assets/application-11111111.js", "@poetry/motion" => "/assets/poetry/motion/index-22222222.js",
          "@poetry/motion/dock_controller" => "/assets/poetry/motion/dock_controller-33333333.js",
          "@poetry/motion/tilt_controller" => "/assets/poetry/motion/tilt_controller-44444444.js",
          "@poetry/motion/engine" => "/assets/poetry/motion-kernel/engine-55555555.js" }.freeze
  PRELOADED = [ "application", "@poetry/motion" ].freeze
  ENGINE_NOW = { "@poetry/motion/engine" => "/assets/poetry/motion-kernel/engine-66666666.js" }.freeze
  # What every page of a side stands in.
  FRAME = { "unloaded" => [], "stack" => %w[ActionDispatch::Static Rack::Runtime ActionDispatch::Cookies],
            "nowhere" => [ { "address" => "/drawn/nowhere", "status" => 404, "headers" => { "content-type" => "text/html" }, "body" => "0a" } ],
            "served" => [ "#{MOTION}/app/javascript" ] }.freeze

  # The pilot host as the drawing asks it of a path: it serves its assets
  # and its icon, routes the list of items, each item's pages, its
  # health, its cable and what Poetry's engine takes, all to be read,
  # takes what is posted to one item's page, and serves a script of
  # Poetry's from the gem that holds it.
  class Host
    def cookie = "_host_session"

    def serves?(path) = path.start_with?("/assets/") || %w[/icon.png /poetry/mark.svg].include?(path)

    def answers?(path, verbs = %w[GET POST])
      read = %w[/ /up /cable].include?(path) || path.match?(%r{\A/items/[a-z0-9-]+(?:/together)?\z}) || path.start_with?("/poetry/")
      (verbs.include?("GET") && read) || (verbs.include?("POST") && path == "/items/tilted")
    end

    def source(path)
      file = path.delete_prefix("/assets/").sub(/-\h{8}(?=\.\w+\z)/, "")
      file.start_with?("poetry/") ? "poetry:#{MOTION}/app/javascript/#{file}" : "host:app/javascript/#{file}"
    end
  end

  # A page as the pilot host answers it: its layout around +demo+, with a
  # script map of +pins+ that preloads +preloaded+. The headers made for
  # the one request are other ones every time it is asked.
  def page(demo, pins: MAP, preloaded: PRELOADED, headers: {}, status: 200, head: "")
    links = preloaded.map { %(<link rel="modulepreload" href="#{pins.fetch(_1)}">\n) }.join
    body = <<~HTML
      <!DOCTYPE html>
      <html>
        <head>
          <link rel="icon" href="/icon.png" type="image/png">
          <link rel="stylesheet" href="/assets/tailwind-0a1b2c3d.css" data-turbo-track="reload" />
          <script type="importmap" data-turbo-track="reload">#{JSON.generate("imports" => pins)}</script>
      #{links}<script type="module">import "application"</script>#{head}
        </head>
        <body><main><div id="demo">#{demo}</div></main></body>
      </html>
    HTML
    asked = { "content-type" => "text/html; charset=utf-8", "link" => "</assets/tailwind-0a1b2c3d.css>; rel=preload; as=style; nopush",
              "etag" => %(W/"#{Digest::SHA256.hexdigest(body)[0, 32]}"), "x-request-id" => SecureRandom.uuid, "x-runtime" => rand.to_s,
              "server-timing" => "start_processing.action_controller;dur=#{rand}",
              "set-cookie" => "_host_session=#{SecureRandom.hex(24)}; path=/; httponly; samesite=lax" }
    [ status, asked.merge(headers), body ]
  end

  # Makes Poetry's checkout as it +was+, commits it and changes it to what
  # it +is+ (committed too, unless told otherwise), makes the pilot host
  # with its +items+, and yields the commit the items were proven on with
  # both standing. What a test draws is copied beside them, never where
  # the drawings of a real host are.
  def moved(was = WAS, is = IS, items: ITEMS, host: {}, committed: true)
    Dir.mktmpdir do |dir|
      poetry, root = File.join(dir, "poetry"), File.join(dir, "host")
      copies, ENV["PORTS_DRAWN_ROOT"] = ENV["PORTS_DRAWN_ROOT"], File.join(dir, "drawn")
      git = lambda do |at, *command|
        system("git", "-C", at, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command,
               out: File::NULL, exception: true)
      end
      write(poetry, was)
      git.(poetry, "init", "--quiet")
      git.(poetry, "add", "--all")
      git.(poetry, "commit", "--quiet", "--message", "As it was")
      base = Open3.capture2("git", "-C", poetry, "rev-parse", "HEAD").first.strip[0, 12]
      is.each { |path, text| text ? write(poetry, path => text) : File.delete(File.join(poetry, path)) }
      if committed
        git.(poetry, "add", "--all")
        git.(poetry, "commit", "--quiet", "--message", "As it is")
      end
      host(root, files: host, items: items)
      git.(root, "init", "--quiet")
      standing(root, poetry: poetry) do
        Catalog.instance_variable_set(:@host_facts, { "helpers" => {}, "classes" => {} })
        yield base
      end
    ensure
      ENV["PORTS_DRAWN_ROOT"] = copies
    end
  end

  # Keeps what the pilot host answers for each item on the Poetry +stamp+
  # names, as a drawing keeps it: the block gives the answer to whoever
  # asks for an item's page, at the moment and on the draw it is asked
  # for (nil the first time), or a line saying why the page could not be
  # drawn, or nil for a page nobody drew. +noted+ is what each item's
  # page read as it was drawn, by item (DrawnReach.noted).
  def keep(stamp, frame: {}, failed: nil, noted: {}, apart: [])
    from = DrawnReach.inputs(Catalog::ROOT, DrawnReach.listed)
    maps = {}
    pages = Catalog.names.filter_map do |name|
      drawn = DrawnReach.asked(name).map do |address, who, time|
        answer = yield(name, who, time) or break
        break answer if answer.is_a?(String)

        page, map = DrawnReach.read(address, *answer, Host.new, as: who, at: time)
        maps[page["map"]] = map
        page.merge("session" => "0a")
      end or next
      next [ name, { "failed" => drawn } ] if drawn.is_a?(String)

      [ name, { "drawn" => drawn, "asks" => DrawnReach.asks(name, Catalog::ROOT, Host.new) + DrawnReach.noted(noted.fetch(name, {})) } ]
    end
    kept = { "form" => DrawnReach::FORM, "poetry" => stamp, "from" => from, "work" => (DrawnReach.work if stamp == Catalog.poetry),
             "frame" => FRAME.merge(frame), "apart" => apart, "maps" => maps, "pages" => pages.to_h }
    DrawnReach.write(stamp, failed ? kept.merge("failed" => failed) : kept)
  end

  # Keeps both sides: the block gives each page's answer on the Poetry the
  # items were proven on (:was) and on the one the host runs now (:is),
  # to whoever asks, at the moment and on the draw it is asked for.
  def keep_both(base, was: {}, is: {})
    keep(base, **was) { |name, who, time| yield(name, :was, who, time) }
    keep(Catalog.poetry, **is) { |name, who, time| yield(name, :is, who, time) }
  end

  # Changes what is kept of the pages drawn on the Poetry +stamp+ names.
  def rekeep(stamp)
    kept = JSON.parse(File.read(DrawnReach.kept(stamp)))
    yield kept
    File.write(DrawnReach.kept(stamp), JSON.generate(kept))
  end

  # What script/prove reads for a record that proved every item on +base+:
  # [the items reached, what is said of them, the items that owe the check alone].
  def reached(base)
    [ DrawnReach, PoetryReach ].each(&:forget)
    names, said, checking = PoetryReach.reached(Catalog.names.to_h { [ _1, { "poetry" => base } ] })
    [ names, said.join("\n"), checking ]
  end

  def demo(name) = ITEMS.fetch(name)

  # The lines a host writes for the pages it is asked to draw
  # (script/draw_pages.rb), as DrawnReach.drawn_in returns them: for each
  # moment and draw a page is asked for at, a line for each item of
  # +names+ with the answers the block gives, and a last line with what
  # the host read that is no one page's. A script map is written once
  # by each process, with the first page that holds it.
  def lines(names, loaded: {}, apart: [])
    DrawnReach::TIMES.keys.flat_map do |time|
      told = Set.new
      drawn = names.map do |name|
        maps = {}
        answers = DrawnReach.asked(name).select { |_, _, at| at == time }.map do |address, who, at|
          page, map = DrawnReach.read(address, *yield(name, who, at), Host.new, as: who, at: at)
          maps[page["map"]] = map if told.add?(page["map"])
          page.merge("session" => "0a")
        end
        { "name" => name, "maps" => maps, "drawn" => answers, "asks" => [] }
      end
      drawn << { "apart" => apart, "loaded" => loaded }
    end
  end

  # Runs the block with no host for DrawnReach to start: the stylesheet
  # builds, every page stands in FRAME, and the pages drawn are the lines
  # +drawn+ gives for the root of the copies and the names asked for.
  # The copies themselves are made as they always are.
  def with_no_host(drawn)
    run, drawn_in = DrawnReach.method(:run), DrawnReach.method(:drawn_in)
    DrawnReach.define_singleton_method(:run) do |_root, *command|
      File.write(command.last, JSON.generate(FRAME)) if command.include?("frame")
      [ true, "" ]
    end
    DrawnReach.define_singleton_method(:drawn_in) { |root, names, _jobs| drawn.(root, names) }
    yield
  ensure
    DrawnReach.define_singleton_method(:run, run)
    DrawnReach.define_singleton_method(:drawn_in, drawn_in)
  end

  def test_with_no_page_drawn_the_file_rules_answer_alone
    moved do |base|
      names, said, checking = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_empty checking
      assert_includes said, "their pages are not drawn on #{base} and #{Catalog.poetry}: script/prove --draw draws them"
    end
  end

  def test_an_item_whose_pages_are_the_same_on_both_is_carried_and_owes_the_check
    moved do |base|
      keep_both(base) { |name| page(demo(name)) }
      names, said, checking = reached(base)
      assert_empty names
      assert_equal %w[docked plain tilted], checking, "a carried item owes poetry:check, never nothing"
      assert_includes said, "3 are handed to a browser the same and owe poetry:check alone, 0 are held"
    end
  end

  def test_one_byte_of_a_body_holds_the_item_again
    moved do |base|
      keep_both(base) { |name, side| page(name == "plain" && side == :is ? "<p>Plain!</p>\n" : demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[plain], names
      assert_equal %w[docked tilted], checking
      assert_includes said, "the page differs: plain"
    end
  end

  def test_one_header_holds_the_item_again
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), headers: name == "tilted" && side == :is ? { "x-frame-options" => "DENY" } : {}) }
      names, said, = reached(base)
      assert_equal %w[tilted], names
      assert_includes said, "the header x-frame-options differs: tilted"
    end
    moved do |base|
      sheet = "</assets/tailwind-9f8e7d6c.css>; rel=preload; as=style; nopush"
      keep_both(base) { |name, side| page(demo(name), headers: side == :is ? { "link" => sheet } : {}) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names, "the stylesheet's stamp in the header that preloads it"
      assert_includes said, "the header link differs"
    end
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), headers: name == "docked" && side == :was ? { "set-cookie" => "seen=1; path=/\n_host_session=0a; path=/" } : {}) }
      assert_equal %w[docked], reached(base).first, "a cookie that came or went"
    end
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), headers: { "set-cookie" => "theme=#{name == "docked" && side == :is ? "dark" : "light"}; path=/\n_host_session=#{SecureRandom.hex(8)}; path=/" }) }
      assert_equal %w[docked], reached(base).first, "what a cookie holds, short of the one the session is sealed in"
    end
    moved do |base|
      keep_both(base) { |name| page(demo(name)) }
      rekeep(base) { _1["pages"]["tilted"]["drawn"].last["session"] = "0b" }
      names, said, = reached(base)
      assert_equal %w[tilted], names
      assert_includes said, "what the session holds differs: tilted"
    end
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), headers: name == "docked" && side == :was ? { "etag" => %(W/"0a") } : {}) }
      assert_equal %w[docked], reached(base).first, "a tag that is not made from the body"
    end
  end

  def test_a_difference_in_the_script_map_is_a_script_the_change_names
    moved(WAS, IS.merge(ENGINE => "export const animate = () => { requestAnimationFrame(animate) }\n")) do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP) }
      names, said, checking = reached(base)
      assert_equal %w[docked], names, "the script is the file rules' to read: the dock imports the engine"
      assert_equal %w[plain tilted], checking
      assert_includes said, "a file a browser is handed as a file reaches it (1 scripts (engine.js)): docked"
    end
  end

  def test_a_pin_that_changed_with_no_script_of_the_change_under_it_reaches_every_item
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP) }
      names, said, checking = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_empty checking
      assert_includes said, "the pin @poetry/motion/engine changed and no script of Poetry's change is served under it"
    end
    moved do |base|
      now = MAP.merge("application" => "/assets/application-99999999.js")
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? now : MAP) }
      assert_equal %w[docked plain tilted], reached(base).first, "a script of the host's own"
    end
  end

  def test_a_pin_that_came_or_went_is_a_script_that_came_or_went
    spring = "#{SCRIPTS}/motion/spring_controller.js"
    with = MAP.merge("@poetry/motion/spring_controller" => "/assets/poetry/motion/spring_controller-77777777.js")
    moved(WAS, IS.merge(spring => "export default class extends Controller {}\n")) do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? with : MAP) }
      names, _, checking = reached(base)
      assert_empty names, "the script is the file rules' to read: a controller nothing attaches reaches no page"
      assert_equal %w[docked plain tilted], checking
    end
    moved(WAS.merge(spring => "export default class extends Controller {}\n"), IS.merge(spring => nil)) do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :was ? with : MAP) }
      assert_equal %w[docked plain tilted], reached(base).last
    end
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? with : MAP) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the pin @poetry/motion/spring_controller came and no script of Poetry's change came with it"
    end
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :was ? with : MAP) }
      assert_includes reached(base)[1], "the pin @poetry/motion/spring_controller went and no script of Poetry's change went with it"
    end
  end

  def test_a_pin_under_another_name_or_a_preload_alone_reaches_every_item
    moved(WAS, IS.merge(ENGINE => "export const animate = () => { requestAnimationFrame(animate) }\n")) do |base|
      renamed = MAP.except("@poetry/motion/engine").merge("@poetry/motion/kernel" => ENGINE_NOW.values.first)
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? renamed : MAP) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the pin @poetry/motion/engine went and no script of Poetry's change went with it"
    end
    moved do |base|
      keep_both(base) { |name, side| page(demo(name), preloaded: side == :is ? PRELOADED + [ "@poetry/motion/engine" ] : PRELOADED) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the pin @poetry/motion/engine is preloaded on one side alone"
    end
    changed = IS.merge(ENGINE => "export const animate = () => { requestAnimationFrame(animate) }\n")
    away = %(\n<link rel="modulepreload" href="https://cdn.example.com/chart.js">)
    moved(WAS, changed) do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP, head: away) }
      assert_equal %w[docked], reached(base).first, "a script from elsewhere that both sides preload alike is no difference"
    end
    moved(WAS, changed) do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP, head: side == :is ? away : "") }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "https://cdn.example.com/chart.js is preloaded on one side alone and is no pin"
    end
    moved(WAS, changed) do |base|
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP, preloaded: side == :is ? PRELOADED.reverse : PRELOADED) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the scripts are preloaded in another order"
    end
    moved(WAS, changed) do |base|
      keep_both(base) do |name, side|
        status, headers, body = page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP)
        [ status, headers.except("etag"), side == :is ? body.gsub(%(<link rel="modulepreload"), %(<link rel="modulepreload" crossorigin)) : body ]
      end
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the links that preload a script are written another way"
    end
  end

  def test_a_pin_must_be_served_from_one_file_of_poetry_that_the_change_names
    map = lambda do |imports, sources|
      { "imports" => imports, "rest" => "{}", "preloads" => [], "shapes" => [], "sources" => imports.values.zip(sources).to_h }
    end
    was = map.({ "engine" => "/assets/engine-1.js" }, [ "poetry:#{ENGINE}" ])
    is = map.({ "engine" => "/assets/engine-2.js" }, [ "poetry:#{ENGINE}" ])
    built = map.({ "engine" => "/assets/engine-2.js" }, [ "poetry:#{MOTION}/dist/javascript/poetry/motion-kernel/engine.js" ])
    unnamed = "the pin engine changed and no script of Poetry's change is served under it"
    assert_nil DrawnReach.explained(was, is, { ENGINE => "M" })
    assert_nil DrawnReach.explained(was, was, {})
    assert_equal unnamed, DrawnReach.explained(was, is, {})
    assert_equal unnamed, DrawnReach.explained(was, is, { ENGINE => "A" }), "a script that came is no script that changed"
    assert_equal unnamed, DrawnReach.explained(was, built, { ENGINE => "M" }), "the pin is served from another file now"
    assert_equal unnamed, DrawnReach.explained(map.({ "engine" => "/assets/engine-1.js" }, [ nil ]), map.({ "engine" => "/assets/engine-2.js" }, [ nil ]), { ENGINE => "M" })
    host = map.({ "engine" => "/assets/engine-1.js" }, [ "host:#{ENGINE}" ])
    assert_equal unnamed, DrawnReach.explained(host, map.({ "engine" => "/assets/engine-2.js" }, [ "host:#{ENGINE}" ]), { ENGINE => "M" }), "a script of the host's at a path Poetry has too"
    none = map.({}, [])
    assert_nil DrawnReach.explained(none, was, { ENGINE => "A" })
    assert_nil DrawnReach.explained(was, none, { ENGINE => "D" })
    assert_equal "the pin engine came and no script of Poetry's change came with it", DrawnReach.explained(none, was, { ENGINE => "M" })
    assert_equal "the pin engine went and no script of Poetry's change went with it", DrawnReach.explained(was, none, { ENGINE => "A" })
    assert_equal "a page's script map is not kept", DrawnReach.explained(nil, was, {})
  end

  def test_a_side_kept_from_the_files_as_they_are_with_every_page_is_not_drawn_again
    moved do |base|
      asked = []
      drawing = DrawnReach.method(:draw_side)
      DrawnReach.define_singleton_method(:draw_side) { |stamp, names, kept, today:, jobs:, &_| asked << [ stamp, names, !kept.nil?, today ] }
      draw = lambda do
        asked.clear
        DrawnReach.forget
        said = []
        DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { said << _1 }
        [ asked.dup, said ]
      end
      now = Catalog.poetry
      assert_equal [ [ base, %w[docked plain tilted], false, false ], [ now, %w[docked plain tilted], false, true ] ], draw.call.first

      keep_both(base) { |name| page(demo(name)) }
      wanted, said = draw.call
      assert_empty wanted
      assert_equal [ "#{base}: the pages of its 3 items are kept as drawn from the files as they are",
                     "#{now}: the pages of its 3 items are kept as drawn from the files as they are" ], said

      keep_both(base) { |name, side| name == "tilted" && side == :was ? "NameError: uninitialized constant Tilt" : page(demo(name)) unless name == "plain" && side == :is }
      assert_equal [ [ base, %w[docked plain tilted], true, false ], [ now, %w[docked plain tilted], true, true ] ], draw.call.first,
                   "a page that is missing or could not be drawn: the side is made again, and says itself what of the kept pages stands"

      keep_both(base) { |name| page(demo(name)) }
      keep(base, failed: "the host does not start there") { |name| page(demo(name)) }
      assert_equal [ [ base, %w[docked plain tilted], true, false ] ], draw.call.first, "a side that could not be made is made again"

      keep_both(base) { |name| page(demo(name)) }
      File.write(File.join(Catalog::ITEMS, "plain", "demo.html.erb"), "<p>Plainer.</p>\n")
      assert_equal [ [ base, %w[docked plain tilted], true, false ], [ now, %w[docked plain tilted], true, true ] ], draw.call.first,
                   "one file changed: every page stands in what is made of all of them"
    ensure
      DrawnReach.define_singleton_method(:draw_side, drawing) if drawing
    end
  end

  def test_what_is_kept_stands_only_beside_the_pages_drawn_from_the_same_files
    moved do |base|
      now = Catalog.poetry
      asked = []
      anew = "<p>Drawn anew.</p>\n"
      drawn = lambda do |root, names|
        asked << [ File.basename(root), names ]
        lines(names) { page(anew) }.reverse
      end
      body = ->(stamp, name) { JSON.parse(File.read(DrawnReach.kept(stamp))).dig("pages", name, "drawn", 0, "body") }
      with_no_host(drawn) do
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 2) { nil })
        assert_equal [ [ base, %w[docked plain tilted] ], [ now, %w[docked plain tilted] ] ], asked
        [ base, now ].each do |stamp|
          kept = DrawnReach.side(stamp)
          assert_equal [ stamp, DrawnReach.on_disk, nil ], kept.values_at("poetry", "from", "failed")
          assert_equal DrawnReach.asked("plain"), kept["pages"]["plain"]["drawn"].map { _1.values_at("address", "as", "when") },
                       "what each process drew of a page, in the order the page is asked for"
        end
        assert_equal %w[docked plain tilted], reached(base).last

        was = body.(base, "docked")
        keep_both(base) { |name, side| name == "tilted" && side == :was ? "NameError: uninitialized constant Tilt" : page(demo(name)) unless name == "plain" && side == :is }
        refute_equal was, body.(base, "docked")
        was = body.(base, "docked")
        asked.clear
        DrawnReach.forget
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 2) { nil })
        assert_equal [ [ base, %w[tilted] ], [ now, %w[plain] ] ], asked, "the page that is missing and the one that could not be drawn, and no other"
        assert_equal was, body.(base, "docked"), "what was kept from the same files stands"

        # A side that could not be made, and one that stands in another frame: nothing kept of them stands.
        keep(base, failed: "the host does not start there") { |name| page(demo(name)) }
        asked.clear
        DrawnReach.forget
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 2) { nil })
        assert_equal [ [ base, %w[docked plain tilted] ] ], asked
        keep(base, frame: { "stack" => %w[Rack::Runtime] }) { |name| page(demo(name)) unless name == "tilted" }
        asked.clear
        DrawnReach.forget
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 2) { nil })
        assert_equal [ [ base, %w[docked plain tilted] ] ], asked, "the pages kept were drawn through other layers than the host has in the copy"

        # The files change after the run read them and before it copies them: the copy is what the pages are drawn from.
        keep_both(base) { |name| page(demo(name)) unless name == "tilted" }
        asked.clear
        DrawnReach.forget
        copied = DrawnReach.method(:copied)
        DrawnReach.define_singleton_method(:copied) do |ports|
          File.write(File.join(Catalog::ITEMS, "plain", "demo.html.erb"), "<p>Changed as the run began.</p>\n")
          copied.(ports)
        end
        begin
          assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 2) { nil })
        ensure
          DrawnReach.define_singleton_method(:copied, copied)
        end
        assert_equal [ [ base, %w[docked plain tilted] ], [ now, %w[docked plain tilted] ] ], asked, "nothing kept from the files as they were is carried"
        [ base, now ].each do |stamp|
          assert_equal DrawnReach.on_disk, DrawnReach.side(stamp)["from"], "the side is kept for the files it was drawn from"
          assert_equal DrawnReach.read("/items/docked", *page(anew), Host.new).first["body"], body.(stamp, "docked"), "and holds the pages drawn from them"
        end
        assert_equal %w[docked plain tilted], reached(base).last
      end
    end
  end

  def test_a_process_that_stops_and_what_an_items_file_reads_as_it_is_loaded
    items = ITEMS.merge("above" => { "demo.html.erb" => "<p>Above.</p>\n", "item.yml" => { "registryDependencies" => %w[plain] } })
    moved(items: items) do |base|
      now = Catalog.poetry
      later = DrawnReach::LATER
      drawn = lambda do |root, names|
        kept_by_plain = { "clock" => [ "Time.now" ], "outside" => [ "feeds.example:443" ] }
        written = lines(names, loaded: { "plain" => kept_by_plain }) { |name| page(items[name].is_a?(String) ? items[name] : "<p>Above.</p>\n") }
        next written unless File.basename(root) == now

        written.reject { _1["name"] == "tilted" && _1["drawn"].any? { |page| page["when"] == later } } +
          [ { "name" => "tilted", "failed" => "the host stopped while its pages were drawn at another moment (boom)", "stopped" => true } ]
      end
      said = []
      with_no_host(drawn) { refute(DrawnReach.draw({ base => %w[above docked plain tilted] }, jobs: 2) { said << _1 }, "a run that left a page undrawn says so") }
      assert_includes said.last, "the pages of 3 items drawn by 2 at a time"
      assert_includes said.last, "1 not drawn, for the host stopped"
      kept = DrawnReach.side(now)
      assert_equal({ "failed" => "the host stopped while its pages were drawn at another moment (boom)" }, kept["pages"]["tilted"])
      assert_equal [ "a file of its own reads the clock as it is loaded (Time.now), and nobody drew its page at every moment",
                     "a file of its own asks an outside service as it is loaded (feeds.example:443), which is refused there, and nobody drew its page with what it is answered" ],
                   kept["pages"]["plain"]["asks"]
      assert_equal [ "a file of an item it builds on reads the clock as it is loaded (Time.now), and nobody drew its page at every moment",
                     "a file of an item it builds on asks an outside service as it is loaded (feeds.example:443), which is refused there, and nobody drew its page with what it is answered" ],
                   kept["pages"]["above"]["asks"]
      assert_empty kept["pages"]["docked"]["asks"]
      names, said, checking = reached(base)
      assert_equal %w[above plain tilted], names
      assert_equal %w[docked], checking
      assert_includes said, "its page could not be drawn on #{now} (the host stopped while its pages were drawn at another moment (boom)): tilted"
    end
  end

  def test_the_processes_that_draw_are_started_for_each_moment_and_draw_and_one_that_does_not_end_cleanly_answers_for_no_page
    runner = <<~'RUBY'
      names = File.read(ARGV[1]).split("\n")
      slice, of, time = ARGV[3].to_i, ARGV[4].to_i, ARGV[5].to_i
      File.open(ARGV[2], "w") do |out|
        names.each_slice(of) do |group|
          name = group[slice] or next
          warn "boom" or exit!(1) if name == "d" && time == 1
      exit!(0) if name == "f" && time.zero?
          out.puts %({"name":"#{name}","time":#{time}})
          out.flush
        end
        out.puts %({"apart":[],"loaded":{}})
      end
      warn "left badly" or exit!(3) if slice == 1 && time == 2
    RUBY
    Dir.mktmpdir do |root|
      write(root, "ports/script/draw_pages.rb" => runner)
      FileUtils.mkdir_p(File.join(root, "out"))
      assert_empty DrawnReach.drawn_in(root, [], 2)
      written = DrawnReach.drawn_in(root, %w[a b c d e f g], 3)
      drawn = written.select { _1["time"] }.map { _1.values_at("name", "time") }
      stopped = written.select { _1["stopped"] }
      assert_equal %w[a b c d e f g].product([ 0, 1, 2 ]).sort - [ [ "c", 0 ], [ "f", 0 ], [ "a", 1 ], [ "d", 1 ], [ "g", 1 ], [ "b", 2 ], [ "e", 2 ] ], drawn.sort,
                   "every item at every moment and draw, once, short of all a process drew that did not come to its end"
      assert_equal %w[c f a d g b e], stopped.map { _1["name"] }, "the items it had written, the one it stopped at and the ones it had not come to"
      assert_equal [ "the host stopped while its pages were drawn ()", "the host stopped while its pages were drawn at another moment (boom)",
                     "the host stopped while its pages were drawn on another draw (left badly)" ],
                   stopped.map { _1["failed"] }.uniq, "one that left with no error before its last line, and one that wrote its last line and left with an error"
      assert_equal 6, written.count { _1.key?("apart") }, "a process that came to its end says so, and what it read apart is read with its pages or not at all"
    end
  end

  def test_the_side_of_the_poetry_the_host_runs_is_drawn_again_when_its_work_changed_and_one_run_draws_at_a_time
    notes = "#{CORE}/lib/poetry/core/notes.rb"
    moved(WAS, IS.merge(notes => "NOTES = 1\n"), committed: false) do |base|
      Dir.mktmpdir do |cache|
        ENV["PORTS_DRAWN_ROOT"] = cache
        asked = []
        drawing = DrawnReach.method(:draw_side)
        DrawnReach.define_singleton_method(:draw_side) { |stamp, names, kept, today:, jobs:, &_| asked << [ stamp, names, !kept.nil?, today ] }
        keep_both(base) { |name| page(demo(name)) }
        DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil }
        assert_empty asked
        File.write(File.join(Catalog::POETRY_ROOT, notes), "NOTES = 2\n")
        DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil }
        assert_equal [ [ Catalog.poetry, %w[docked plain tilted], true, true ] ], asked, "the commit the items were proven on holds no such work"

        File.open(File.join(DrawnReach.cache, "drawing"), File::RDWR | File::CREAT) do |held|
          assert held.flock(File::LOCK_EX | File::LOCK_NB)
          error = assert_raises(RuntimeError) { DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil } }
          assert_match(/\Aanother run is drawing the pages of /, error.message)
        end
      ensure
        ENV.delete("PORTS_DRAWN_ROOT")
        DrawnReach.define_singleton_method(:draw_side, drawing) if drawing
      end
    end
  end

  def test_each_side_is_a_copy_of_the_files_on_disk_beside_a_poetry_of_its_own
    built = (1..60).to_h { [ "public/r/item-#{_1}.json", "{}\n" ] }
    moved(host: { ".gitignore" => "/tmp/\n/log/\n/public/assets\n", "tmp/proof/items.json" => "{}\n", "log/development.log" => "started\n",
                  "public/assets/tailwind-0a1b2c3d.css" => "p { color: red }\n", "public/assets/.manifest.json" => "{}\n",
                  "app/views/layouts/application.html.erb" => "<html><%= yield %></html>\n" }.merge(built)) do |base|
      write(Catalog::ROOT, "registry/items/plain/demo.html.erb" => "<p>Not committed.</p>\n", "app/models/note.rb" => "class Note; end\n")
      Dir.mktmpdir do |cache|
        was = File.join(cache, "was")
        files = DrawnReach.copied(File.join(was, "ports"))
        assert_equal DrawnReach.listed, files
        assert_includes files, "app/models/note.rb", "a new file git does not ignore is on disk, and drawn with"
        assert_equal "<p>Not committed.</p>\n", File.read(File.join(was, "ports/registry/items/plain/demo.html.erb"))
        refute File.exist?(File.join(was, "ports/tmp")), "what git ignores is no part of what a page is drawn from"
        refute File.exist?(File.join(was, "ports/log/development.log"))
        assert File.file?(File.join(was, "ports/public/r/item-60.json"))
        assert_empty Dir.glob("public/assets/**/*", File::FNM_DOTMATCH, base: File.join(was, "ports")).select { File.file?(File.join(was, "ports", _1)) },
                     "in a folder copied whole too"
        assert_equal DrawnReach.inputs(Catalog::ROOT, files), DrawnReach.inputs(File.join(was, "ports"), files)

        assert_nil DrawnReach.written_out(base, was)
        assert_equal WAS[BASE], File.read(File.join(was, "poetry", BASE)), "Poetry as the commit holds it, whatever the checkout holds now"
        refute File.symlink?(File.join(was, "poetry"))
        assert_equal "Poetry's checkout does not hold 0a1b2c3d4e5f", DrawnReach.written_out("0a1b2c3d4e5f", File.join(cache, "none"))

        # What stands there already is taken only when it says it is that commit written out, and git reads it as that commit.
        FileUtils.mkdir_p(File.join(was, "poetry/kept"))
        assert_nil DrawnReach.written_out(base, was)
        assert File.directory?(File.join(was, "poetry/kept")), "a commit written out is not written out again"
        # Changed by hand since: it says the commit, git reads another thing, and it is written out again.
        write(File.join(was, "poetry"), BASE => IS[BASE])
        assert_nil DrawnReach.written_out(base, was)
        assert_equal WAS[BASE], File.read(File.join(was, "poetry", BASE)), "a file of the copy changed by hand is not drawn as the commit's"
        refute File.exist?(File.join(was, "poetry/kept"))
        write(File.join(was, "poetry"), "written.txt" => "once\n")
        assert_nil DrawnReach.written_out(base, was)
        refute File.exist?(File.join(was, "poetry/written.txt")), "nor a file put there"
        File.delete(File.join(was, "poetry", ENGINE))
        assert_nil DrawnReach.written_out(base, was)
        assert File.file?(File.join(was, "poetry", ENGINE)), "nor a copy a file was taken from"
        write(File.join(was, "poetry"), "written.txt" => "once\n")
        # A copy of the checkout left there, when this Poetry was the one the host ran: it holds the work the checkout held.
        File.delete(File.join(was, "poetry.commit"))
        write(File.join(was, "poetry"), BASE => IS[BASE], NOTES => "NOTES = 1\n")
        assert_nil DrawnReach.written_out(base, was)
        assert_equal WAS[BASE], File.read(File.join(was, "poetry", BASE))
        refute File.exist?(File.join(was, "poetry", NOTES)), "the commit holds no work"
        refute File.exist?(File.join(was, "poetry/written.txt"))
        # Another commit's name on what is this commit written out: the name is put right, for it is what a person reads.
        File.write(File.join(was, "poetry.commit"), "0a1b2c3d4e5f")
        assert_nil DrawnReach.written_out(base, was)
        assert_equal base, File.read(File.join(was, "poetry.commit"))
        # Another commit written out there.
        File.write(File.join(was, "poetry.commit"), "0a1b2c3d4e5f")
        write(File.join(was, "poetry"), BASE => IS[BASE])
        assert_nil DrawnReach.written_out(base, was)
        assert_equal WAS[BASE], File.read(File.join(was, "poetry", BASE))
        assert_equal base, File.read(File.join(was, "poetry.commit"))
        # A link to the checkout itself, which holds whatever it holds now.
        FileUtils.rm_rf(File.join(was, "poetry"))
        File.symlink(File.realpath(Catalog::POETRY_ROOT), File.join(was, "poetry"))
        assert_nil DrawnReach.written_out(base, was)
        refute File.symlink?(File.join(was, "poetry"))
        assert_equal WAS[BASE], File.read(File.join(was, "poetry", BASE))
        assert_equal IS[BASE], File.read(File.join(Catalog::POETRY_ROOT, BASE)), "and the checkout is left as it is"
        # A link to a folder that holds the commit and nothing else today: what stands behind a link may be another thing tomorrow.
        FileUtils.mv(File.join(was, "poetry"), File.join(cache, "elsewhere"))
        File.symlink(File.join(cache, "elsewhere"), File.join(was, "poetry"))
        assert_nil DrawnReach.written_out(base, was)
        refute File.symlink?(File.join(was, "poetry")), "a link is no commit written out, whatever it leads to"
        assert_equal WAS[BASE], File.read(File.join(cache, "elsewhere", BASE)), "and what it led to is left as it is"
      end
    end
  end

  NOTES = "#{CORE}/lib/poetry/core/notes.rb".freeze
  BUILT = "#{MOTION}/dist/javascript/poetry/motion/index.js".freeze
  # Poetry's checkout with work of every kind: a file git holds changed and not committed, a new file, a file git ignores
  # where a host reads (what a build leaves) and one it ignores where no host reads.
  WORK = IS.merge(NOTES => "NOTES = 1\n", BUILT => "export { built }\n", "#{MOTION}/node_modules/kept/index.js" => "kept\n").freeze

  def test_the_poetry_the_host_runs_is_drawn_from_a_copy_of_its_checkout_that_is_read_for_its_name
    moved(WAS.merge(".gitignore" => "dist/\nnode_modules/\n", "#{MOTION}/poetry-motion.gemspec" => gemspec("poetry-motion")), WORK, committed: false) do |base|
      now, work = Catalog.poetry, DrawnReach.work
      assert_match(/\A#{base}\+\h{8}\z/, now)
      in_checkout = ->(path) { File.join(Catalog::POETRY_ROOT, path) }
      Dir.mktmpdir do |root|
        copy = File.join(root, "poetry")
        assert_nil DrawnReach.beside(now, work, root)
        refute File.symlink?(copy), "a copy, and never the checkout itself"
        assert_equal IS[BASE], File.read(File.join(copy, BASE)), "a file git holds, as it is on disk"
        assert_equal "NOTES = 1\n", File.read(File.join(copy, NOTES)), "a new file"
        assert_equal "export { built }\n", File.read(File.join(copy, BUILT)), "a file git ignores that a host reads"
        refute File.exist?(File.join(copy, MOTION, "node_modules")), "a file git ignores that no host reads"
        assert_equal [ now, work ], [ Catalog.poetry_of(copy), DrawnReach.work(copy) ], "the copy is read for the name it gives Poetry"
        seen = [ now, work, Catalog.poetry(fresh: true), DrawnReach.work ]
        assert_equal seen.first(2), seen.last(2), "and reading it leaves the checkout as it was"

        File.write(in_checkout.(BASE), WAS[BASE])
        assert_equal IS[BASE], File.read(File.join(copy, BASE)), "the checkout turns into something else: the copy stays"
        assert_equal work, DrawnReach.work(copy), "and so does the work read in it"
        refute_equal work, DrawnReach.work
        assert_match(/\APoetry's checkout is not the #{Regexp.escape(now)} the run began on: as it was copied it is #{base}\+\h{8}\z/,
                     DrawnReach.beside(now, work, root), "a copy taken meanwhile is of another Poetry, and is not drawn from")
        File.write(in_checkout.(BASE), IS[BASE])
        assert_nil DrawnReach.beside(now, work, root), "and back: it is that Poetry again"

        File.write(in_checkout.(NOTES), "NOTES = 2\n")
        assert_match(/is not the #{Regexp.escape(now)} the run began on/, DrawnReach.beside(now, work, root), "a new file changed again is another Poetry")
        File.write(in_checkout.(NOTES), "NOTES = 1\n")
        assert_equal "Poetry's checkout holds other work than when the run began", DrawnReach.beside(now, "0a1b2c3d4e5f6a7b", root),
                     "and the work the copy holds is read beside the name"
        File.write(in_checkout.(BUILT), "export { built, again }\n")
        assert_match(/is not the #{Regexp.escape(now)} the run began on/, DrawnReach.beside(now, work, root), "a file git ignores that a host reads")
        File.write(in_checkout.(BUILT), "export { built }\n")

        # Where git cannot list what the checkout holds, nothing is copied on a guess, and the work agrees with no work.
        ignored, listing = Catalog.method(:left), Catalog.method(:work)
        begin
          Catalog.define_singleton_method(:left) { |*| nil }
          assert_equal "git cannot list the files Poetry's checkout holds", DrawnReach.beside(now, work, root)
          Catalog.define_singleton_method(:work) { |*, **| nil }
          unlisted = [ DrawnReach.work, DrawnReach.work, DrawnReach.work(copy) ]
          assert_equal 3, unlisted.uniq.size, "work nobody could list is the same as no work, itself read again included"
          refute_includes unlisted, work
        ensure
          Catalog.define_singleton_method(:left, ignored)
          Catalog.define_singleton_method(:work, listing)
        end
        assert_nil DrawnReach.beside(now, work, root)

        empty = "#{MOTION}/dist/javascript/poetry/empty"
        FileUtils.mkdir_p(in_checkout.(empty))
        hollow = Catalog.poetry(fresh: true)
        refute_equal now, hollow, "an empty folder where a host asks for one is work"
        assert_nil DrawnReach.beside(hollow, DrawnReach.work, root), "and stands in the copy, which git holds nothing of"
        assert File.directory?(File.join(copy, empty))
        FileUtils.rm_rf(in_checkout.(empty))

        system("git", "-C", Catalog::POETRY_ROOT, "add", BASE, exception: true)
        assert_equal now, Catalog.poetry(fresh: true), "what is staged is the same files on disk"
        assert_nil DrawnReach.beside(now, work, root), "and is read from the copy as from the checkout"
        File.delete(in_checkout.(ENGINE))
        gone = Catalog.poetry(fresh: true)
        refute_equal now, gone
        assert_nil DrawnReach.beside(gone, DrawnReach.work, root), "a file that is gone is gone from the copy"
        refute File.exist?(File.join(copy, ENGINE))
      end
    end
    moved do |base|
      Dir.mktmpdir do |root|
        assert_match(/\A\h{12}\z/, Catalog.poetry)
        assert_nil DrawnReach.beside(Catalog.poetry, DrawnReach.work, root), "a checkout with nothing but what is committed"
        assert_equal IS[BASE], File.read(File.join(root, "poetry", BASE))
        refute_equal base, Catalog.poetry
      end
    end
  end

  def test_no_page_is_drawn_from_a_checkout_that_holds_a_repository_of_its_own
    moved(WAS, IS, committed: false) do |base|
      Dir.mktmpdir do |root|
        extra = File.join(Catalog::POETRY_ROOT, CORE, "app/components/poetry/core/extra")
        write(extra, "sized.rb" => "SIZE = :md\n")
        [ %w[init --quiet], %w[add --all], %w[-c user.name=A -c user.email=a@example.com -c commit.gpgsign=false commit --quiet --message Made] ].each do |command|
          system("git", "-C", extra, *command, out: File::NULL, exception: true)
        end
        now = Catalog.poetry(fresh: true)
        refused = "Poetry's checkout holds a repository of its own (#{CORE}/app/components/poetry/core/extra/), of which git lists no file, " \
                  "and no copy made from git's list holds what stands there"
        assert_equal refused, DrawnReach.beside(now, DrawnReach.work, root)
        said = []
        with_no_host(->(_, names) { lines(names) { |name| page(demo(name)) } }) { refute(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { said << _1 }) }
        assert_equal "#{now}: not drawn, #{refused}", said.last
        assert_equal %w[docked plain tilted], reached(base).first, "the side answers for no item"
        # A commit that holds such a repository as a module names its folder and none of its files, and is not written out to be drawn either.
        git = ->(*command) { system("git", "-C", Catalog::POETRY_ROOT, "-c", "user.name=A test", "-c", "user.email=test@example.com", *command, out: File::NULL, err: File::NULL, exception: true) }
        git.("add", "--all")
        git.("commit", "--quiet", "--message", "A module")
        held = Catalog.poetry(fresh: true)[0, 12]
        assert_equal "Poetry as #{held} is written out is not what git reads as that commit", DrawnReach.written_out(held, File.join(root, "was"))
        refute File.exist?(File.join(root, "was/poetry.commit")), "and nothing says the copy is that commit"
        assert_match(/\APoetry's checkout holds a repository of its own/, DrawnReach.beside(Catalog.poetry(fresh: true), DrawnReach.work, root), "the checkout holds it still")
        git.("rm", "--quiet", "--cached", "#{CORE}/app/components/poetry/core/extra")
        FileUtils.rm_rf(extra)
        assert_nil DrawnReach.beside(Catalog.poetry(fresh: true), DrawnReach.work, root)
      end
    end
  end

  def test_a_link_that_leads_out_of_poetry_is_not_drawn_through
    moved(WAS, IS, committed: false) do |base|
      Dir.mktmpdir do |root|
        outside = File.join(root, "outside")
        write(outside, "notes.rb" => "NOTES = 1\n")
        link = File.join(Catalog::POETRY_ROOT, NOTES)
        FileUtils.mkdir_p(File.dirname(link))
        File.symlink(File.join(outside, "notes.rb"), link)
        now = Catalog.poetry(fresh: true)
        assert_equal "Poetry's checkout holds a link that leads out of it (#{NOTES}), and the pages would be drawn from what stands there, which is no copy",
                     DrawnReach.beside(now, DrawnReach.work, root), "the copy holds the link, and what it leads to may be another thing by the time a page is drawn"
        said = []
        with_no_host(->(_, names) { lines(names) { |name| page(demo(name)) } }) { refute(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { said << _1 }) }
        assert_match(/\A#{Regexp.escape(now)}: not drawn, Poetry's checkout holds a link that leads out of it/, said.last)
        assert_equal %w[docked plain tilted], reached(base).first, "the side answers for no item"

        File.delete(link)
        File.symlink(File.join(outside, "gone.rb"), link)
        nowhere = Catalog.poetry(fresh: true)
        refute_equal now, nowhere
        assert_equal "Poetry's checkout holds a link that leads out of it (#{NOTES}), and the pages would be drawn from what stands there, which is no copy",
                     DrawnReach.beside(nowhere, DrawnReach.work, root), "a link that leads nowhere leads out of the copy as well"

        File.delete(link)
        File.symlink("../../../app/components/poetry/core/component.rb", link)
        inside = Catalog.poetry(fresh: true)
        assert_nil DrawnReach.beside(inside, DrawnReach.work, root), "a link to a file of the checkout leads to the copy of it"
        assert_equal IS[BASE], File.read(File.join(root, "poetry", NOTES))

        # A commit that holds such a link is not written out to be drawn either.
        File.delete(link)
        File.symlink(File.join(outside, "notes.rb"), link)
        git = ->(*command) { system("git", "-C", Catalog::POETRY_ROOT, "-c", "user.name=A test", "-c", "user.email=test@example.com", *command, out: File::NULL, exception: true) }
        git.("add", "--all")
        git.("commit", "--quiet", "--message", "A link")
        linked = Catalog.poetry(fresh: true)[0, 12]
        assert_equal "Poetry as #{linked} is written out is not what git reads as that commit", DrawnReach.written_out(linked, File.join(root, "was"))
        refute File.exist?(File.join(root, "was/poetry.commit")), "and nothing says the copy is that commit"
      end
    end
  end

  def test_a_checkout_that_changes_and_changes_back_while_the_pages_are_drawn_changes_no_page
    moved(WAS, IS, committed: false) do |base|
      now = Catalog.poetry
      seen = {}
      drawn = lambda do |root, names|
        if File.basename(root) == now
          copy = File.join(root, "poetry")
          File.write(File.join(Catalog::POETRY_ROOT, BASE), WAS[BASE])
          seen = { linked: File.symlink?(copy), drawn_with: File.read(File.join(copy, BASE)) }
          File.write(File.join(Catalog::POETRY_ROOT, BASE), IS[BASE])
        end
        lines(names) { |name| page(demo(name)) }
      end
      with_no_host(drawn) { assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil }) }
      assert_equal({ linked: false, drawn_with: IS[BASE] }, seen, "the work put away as the pages were drawn was drawn with all the same")
      assert_equal %w[docked plain tilted], reached(base).last

      # The checkout is another by the time it is copied: the side is not made, and says why.
      File.delete(DrawnReach.kept(now))
      DrawnReach.forget
      File.write(File.join(Catalog::POETRY_ROOT, BASE), IS[BASE].sub("tag.section", "tag.article"))
      said = []
      with_no_host(drawn) { refute(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { said << _1 }) }
      assert_match(/\A#{Regexp.escape(now)}: not drawn, Poetry's checkout is not the #{Regexp.escape(now)} the run began on/, said.last)
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the pages drawn on #{now} were not made: Poetry's checkout is not the #{now} the run began on"
    end
  end

  def test_what_is_kept_for_a_poetry_no_item_is_proven_on_is_let_go
    moved do |base|
      Dir.mktmpdir do |cache|
        ENV["PORTS_DRAWN_ROOT"] = cache
        keep_both(base) { |name| page(demo(name)) }
        gone = "0a1b2c3d4e5f"
        [ base, gone ].each { assert_nil DrawnReach.written_out(base, File.join(DrawnReach.cache, _1)) }
        # A copy made before Poetry's checkout was copied for the Poetry the host runs links to the checkout.
        FileUtils.mkdir_p(File.join(DrawnReach.cache, "linked"))
        File.symlink(File.realpath(Catalog::POETRY_ROOT), File.join(DrawnReach.cache, "linked", "poetry"))
        DrawnReach.write(gone, "form" => DrawnReach::FORM)
        File.write(File.join(DrawnReach.cache, "drawing"), "")
        assert DrawnReach.cache.start_with?("#{cache}/"), "the copies stand where PORTS_DRAWN_ROOT says"
        DrawnReach.prune([ base, Catalog.poetry ].to_set)
        assert_equal [ base, Catalog.poetry ].sort, Dir[File.join(Catalog::ROOT, "tmp/drawn/*.json")].map { File.basename(_1, ".json") }.sort
        assert_equal [ base, "drawing" ].sort, Dir.children(DrawnReach.cache).sort, "the file a run takes its turn with stays"
        assert File.file?(File.join(Catalog::POETRY_ROOT, BASE)), "letting go of a copy that links to Poetry's checkout leaves the checkout"
      ensure
        ENV.delete("PORTS_DRAWN_ROOT")
      end
    end
    moved do |base|
      scoped = JSON.generate("imports" => MAP, "scopes" => { "/assets/" => { "kernel" => "/assets/kernel.js" } })
      keep_both(base) do |name, side|
        status, headers, body = page(demo(name))
        [ status, headers.except("etag"), side == :is ? body.sub(JSON.generate("imports" => MAP), scoped) : body ]
      end
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the import map differs in more than its pins"
    end
  end

  def test_a_page_nobody_drew_is_left_to_the_file_rules
    moved do |base|
      keep_both(base) { |name, side| page(demo(name)) unless name == "tilted" && side == :was }
      names, said, checking = reached(base)
      assert_equal %w[tilted], names
      assert_equal %w[docked plain], checking
      assert_includes said, "its page is not drawn on #{base}: tilted"
      assert_includes said, "script/prove --draw draws the pages that are missing"
    end
    moved do |base|
      keep_both(base) { |name, side| name == "docked" && side == :is ? "NameError: uninitialized constant Dock" : page(demo(name)) }
      names, said, = reached(base)
      assert_equal %w[docked], names
      assert_includes said, "its page could not be drawn on #{Catalog.poetry} (NameError: uninitialized constant Dock): docked"
    end
    moved do |base|
      keep_both(base) { |name| page(demo(name)) }
      [ base, Catalog.poetry ].each { |stamp| rekeep(stamp) { _1["pages"]["plain"]["drawn"].pop } }
      names, said, = reached(base)
      assert_equal %w[plain], names, "the page as a script asks for it, which neither side drew"
      assert_includes said, "not every page a proof asks for is drawn on #{base}: plain"
    end
  end

  def test_a_page_is_held_as_each_of_those_who_ask_for_it_is_answered
    moved do |base|
      keep_both(base) { |name, side, who| page(name == "plain" && side == :is && who == "a script" ? "<p>Plain, to a script.</p>\n" : demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[plain], names
      assert_equal %w[docked tilted], checking
      assert_includes said, "the page differs: plain"
    end
    assert_equal [ [ "/items/plain", "a browser", nil ], [ "/items/plain", "a script", nil ], [ "/items/plain", "a browser", "at another moment" ],
                   [ "/items/plain", "a browser", "on another draw" ] ], moved { break DrawnReach.asked("plain") }
  end

  def test_a_page_that_is_another_at_another_moment_moves_with_the_clock_and_is_left_to_the_file_rules
    later = DrawnReach::LATER
    moved do |base|
      keep_both(base) { |name, _, _, time| page(name == "plain" && time == later ? "<p>Plain, on the last day of a year.</p>\n" : demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[plain], names, "the same on both sides at each moment, and another at the other: two moments do not say what a third shows"
      assert_equal %w[docked tilted], checking
      assert_includes said, "its page moves with the clock on #{base} (the page differs at another moment): plain"
    end
    moved do |base|
      dated = ->(time) { { "set-cookie" => "seen=1; expires=#{time == later ? "Sat, 31 Dec 2101 23:59:58 GMT" : "Tue, 15 Jun 2100 12:00:00 GMT"}" } }
      keep_both(base) { |name, side, _, time| page(demo(name), headers: name == "docked" && side == :is ? dated.(time) : {}) }
      names, said, = reached(base)
      assert_equal %w[docked], names
      assert_includes said, "its page moves with the clock on #{Catalog.poetry} (the header set-cookie differs at another moment): docked"
    end
    moved do |base|
      keep_both(base) { |name, _, _, time| page(demo(name), pins: name == "plain" && time == later ? MAP.merge(ENGINE_NOW) : MAP) }
      names, said, = reached(base)
      assert_equal %w[plain], names
      assert_includes said, "its page moves with the clock on #{base} (its script map differs at another moment): plain"
    end
    # Poetry's change reads the end of the month in a way that fails in December alone: the same page on both where it is first asked for.
    moved do |base|
      keep_both(base) { |name, side, _, time| name == "tilted" && side == :is && time == later ? page("<h1>ArgumentError</h1>", status: 500) : page(demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[tilted], names
      assert_equal %w[docked plain], checking
      assert_includes said, "/items/tilted answers 500 on #{Catalog.poetry}: tilted"
    end
    moved(WAS.merge(CHECKED), CHECKED_NOW) do |base|
      keep_both(base) { |name, _, _, time| page(name == "plain" && time == later ? "<p>Plain, later.</p>\n" : demo(name)) }
      names, _, checking = reached(base)
      assert_empty names, "the file rules hold it to the check alone, and that is their answer as it is"
      assert_equal %w[docked plain tilted], checking
    end
  end

  def test_a_page_is_held_on_both_draws_of_what_it_draws_by_chance
    redrawn = DrawnReach::REDRAWN
    moved do |base|
      token = ->(time) { %(<meta name="csrf-token" content="#{time == redrawn ? "9f8e7d" : "1a2b3c"}">) }
      keep_both(base) { |name, _, _, time| page(demo(name), head: token.(time)) }
      assert_equal %w[docked plain tilted], reached(base).last, "an id drawn another way on another draw, the same way on both sides, holds no item"

      keep_both(base) { |name, side, _, time| page(name == "plain" && side == :is && time == redrawn ? "<p>Plain, dealt another way.</p>\n" : demo(name), head: token.(time)) }
      names, said, checking = reached(base)
      assert_equal %w[plain], names
      assert_equal %w[docked tilted], checking
      assert_includes said, "the page differs: plain"
    end
  end

  # Items whose own Ruby and templates name the clock or chance, items that build on one or show one, and one that
  # names neither: a moment it writes itself, an id, and a probe, which draws no page.
  TIMED = {
    "clocked" => { "demo.html.erb" => "<p>Clocked.</p>\n", "files/app/components/community/clocked/component.rb" => "class Clocked\n  def year = Time.current.year\nend\n" },
    "counted" => { "demo.html.erb" => "<p><%= 3.days.ago.to_date %></p>\n" },
    "met" => { "demo.html.erb" => "<p>Met.</p>\n", "together.html.erb" => "<p><%= Date.today %></p>\n" },
    "above" => { "demo.html.erb" => "<p>Above.</p>\n", "item.yml" => { "registryDependencies" => %w[clocked] } },
    "dealt" => { "demo.html.erb" => "<p><%= %w[a b].sample %></p>\n" },
    "rolled" => { "demo.html.erb" => "<p>Rolled.</p>\n", "files/app/components/community/rolled/component.rb" => "class Rolled\n  def side = rand(6)\nend\n" },
    "shown" => { "demo.html.erb" => "<p>Shown.</p>\n", "item.yml" => { "demoDependencies" => %w[rolled] } },
    "dated" => { "demo.html.erb" => %(<p><%= Time.utc(2024, 1, 1).year %> <%= Time.new(2024, 1, 1).year %> <%= SecureRandom.hex(4) %> <%= Date.new(2024, 1, 1) %></p>\n),
                 "files/app/components/community/dated/component.rb" => "class Dated\n  def operand = @operand\n\n  def brand = :brand\nend\n",
                 "probe.rb" => "# Waits until Time.now is a second on, then picks one by rand.\n" }
  }.freeze

  def test_an_item_whose_ruby_or_templates_name_the_clock_or_chance_is_left_to_the_file_rules
    moved(items: TIMED) do |base|
      keep_both(base) { |name| page("<p>#{name}</p>\n") }
      names, said, checking = reached(base)
      assert_equal %w[above clocked counted dealt met rolled shown], names
      assert_equal %w[dated], checking, "a moment written out, an id and a probe name neither"
      [ "a file of its own names the clock (Time.current), and nobody drew its page at every moment: clocked",
        "a file of its own names the clock (ago), and nobody drew its page at every moment: counted",
        "a file of its own names the clock (Date.today), and nobody drew its page at every moment: met",
        "a file of an item it builds on names the clock (Time.current), and nobody drew its page at every moment: above",
        "a file of its own draws by chance (sample), and nobody drew its page on every draw: dealt",
        "a file of its own draws by chance (rand), and nobody drew its page on every draw: rolled",
        "a file of an item it builds on draws by chance (rand), and nobody drew its page on every draw: shown" ].each { assert_includes said, _1 }
    end
    { "Time.now" => "Time.now", "DateTime.now" => "DateTime.now", "Time.new" => "Time.new", "Time.new()" => "Time.new", "Time.zone.now" => "Time.zone.now",
      "Time.zone.today" => "Time.zone.today", "Date.current" => "Date.current", "Date.yesterday" => "Date.yesterday", "2.hours.from_now" => "from_now",
      "1.week.since" => "since", "time_ago_in_words(at)" => "time_ago_in_words", "at.today?" => "today?", "due.past?" => "past?",
      "Process.clock_gettime(Process::CLOCK_REALTIME)" => "clock_gettime", "Time.zone.parse(at)" => "Time.zone.parse", "Time.parse(at)" => "Time.parse",
      "Date.parse(at)" => "Date.parse", "Date.iso8601(at)" => "Date.iso8601", "DateTime::xmlschema(at)" => "DateTime::xmlschema", "Date.jisx0301(at)" => "Date.jisx0301", "DateTime.strptime(at, form)" => "DateTime.strptime", "Time.strptime(at, form)" => "Time.strptime", "strptime(at)" => "strptime",
      "at.to_time" => "to_time", "at.to_date" => "to_date", "at.to_datetime" => "to_datetime", "at.in_time_zone" => "in_time_zone", "Time::now" => "Time::now",
      "Date::today" => "Date::today", "Time.yesterday" => "Time.yesterday", "zone.now" => "now", "zone.today" => "today", "Zone::now" => "now",
      "form.date_select(:on)" => "date_select", "datetime_select(:event, :at)" => "datetime_select", "select_year(at)" => "select_year",
      "select_date" => "select_date", "time_zone_select(:user, :zone)" => "time_zone_select", "File.mtime(file)" => "mtime", "file.birthtime" => "birthtime" }.each do |written, word|
      assert_equal [ "its own names the clock (#{word}), and nobody drew its page at every moment" ], DrawnReach.timed("<%= #{written} %>", "its own"), written
    end
    { "rand" => "rand", "rand(6)" => "rand", "Kernel.rand" => "rand", "list.shuffle" => "shuffle", "list.shuffle!" => "shuffle", "list.sample(2)" => "sample",
      "Random.new" => "Random", "Random::DEFAULT" => "Random", "srand(1)" => "srand", "SecureRandom.random_number(6)" => "SecureRandom",
      "SecureRandom.rand" => "SecureRandom", "SecureRandom.random_bytes(8)" => "SecureRandom", "SecureRandom::bytes(8)" => "SecureRandom",
      "list.shuffle(random: SecureRandom)" => "shuffle", "pick(SecureRandom)" => "SecureRandom", "OpenSSL::Random.random_bytes(8)" => "Random",
      "Random.bytes(8)" => "Random", %(File.read("/dev/urandom", 8)) => "/dev/urandom", "source.random_number(6)" => "random_number",
      "source::random_bytes(6)" => "random_bytes" }.each do |written, word|
      assert_equal [ "its own draws by chance (#{word}), and nobody drew its page on every draw" ], DrawnReach.timed("<%= #{written} %>", "its own"), written
    end
    [ "Time.utc(2024, 1, 1)", "Time.new(2024, 1, 1)", "Time.at(0)", "Date.new(2024, 1, 1)", "at.since(start)", "SecureRandom.uuid", "@operand", "brand", "a sample of it",
      "Time.zone.name", "list.until(3)", "strand.size", "SecureRandom.hex(8)", "SecureRandom.uuid_v7", "SecureRandom.alphanumeric(4)", "SecureRandom::urlsafe_base64",
      "at.strftime(form)", "at.to_s", "at.iso8601", "Time.iso8601(at)", "day.xmlschema", "selected_date", "list.now_playing", "today", "nowhere", "at.to_dates", "randomize(list)", "dev/random" ].each do |written|
      assert_empty DrawnReach.timed("<%= #{written} %>", "its own"), written
    end
    { "Fiddle::Function.new(open, [], Fiddle::TYPE_INT)" => "Fiddle::Function", "Fiddle.dlopen(nil)" => "Fiddle.dlopen", "FFI::Library" => "FFI::Library",
      "extend FFI::Library" => "extend FFI", "include Fiddle" => "include Fiddle", "extend  FFI" => "extend  FFI", %(require "fiddle") => %(require "fiddle"),
      "require 'ffi'" => "require 'ffi'", "require(\"fiddle/import\")" => "require(\"fiddle/import\"", %(require "ffi/tools") => %(require "ffi/tools"), "Ractor.new { 1 }" => "Ractor.new",
      "Ractor::Port.new" => "Ractor::Port" }.each do |written, word|
      assert_equal [ "its own names what runs below Ruby or apart from it (#{word}), where the drawing stops no clock and refuses nothing" ],
                   DrawnReach.timed("<%= #{written} %>", "its own"), written
    end
    [ "Ficus Lyrata (Fiddle Leaf Fig)", "an FFI of its own", "a Ractor", "Fiddler.new", "buffer.fiddle", %(require "ffiddle"), %(require "ffi_yajl"), "NotFiddle::Function",
      "include Fiddler", "extend FFITools" ].each do |written|
      assert_empty DrawnReach.timed("<p>#{written}</p>", "its own"), written
    end
    moved(host: { "app/helpers/application_helper.rb" => "module ApplicationHelper\n  def year = Date.current.year\nend\n" }) do |base|
      keep_both(base) { |name| page(demo(name)) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names, "what every page is drawn with"
      assert_includes said, "a file of the host's that every page is drawn with names the clock (Date.current), and nobody drew its page at every moment"
    end
    moved(host: { "config/initializers/started.rb" => "STARTED = Time.now\n" }) do |base|
      keep_both(base) { |name| page(demo(name)) }
      assert_equal %w[docked plain tilted], reached(base).first, "what the host is set up with"
    end
  end

  def test_what_a_page_reads_as_it_is_drawn_is_left_to_the_file_rules_though_both_sides_answer_alike
    moved do |base|
      keep_both(base, was: { noted: { "plain" => { "clock" => %w[Date.today Time.now] } } },
                      is: { noted: { "docked" => { "chance" => %w[sample] }, "tilted" => { "outside" => %w[tweets.example:443] } } }) { |name| page(demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_empty checking
      assert_includes said, "its page reads the clock as it is drawn (Date.today), and nobody drew it at every moment: plain"
      assert_includes said, "its page draws by chance as it is drawn (sample), and nobody drew it on every draw: docked"
      assert_includes said, "its page asks an outside service as it is drawn (tweets.example:443), which is refused there, and nobody drew what it is answered: tilted"
    end
    assert_empty DrawnReach.noted({})
  end

  def test_a_read_is_a_pages_whichever_file_of_the_host_or_of_poetry_asked_for_it
    Dir.mktmpdir do |dir|
      home, poetry = File.join(File.realpath(dir), "ports"), File.join(File.realpath(dir), "poetry")
      %w[registry/items/made/demo.html.erb registry/items/made/together.html.erb app/views/pilot/show.html.erb app/components/community/made/component.rb
         config/initializers/made.rb lib/made.rb vendor/made/made.rb db/schema.rb db/seeds.rb script/naming.rb script/prove script/made/draw_pages.rb
         draw_pages.rb].each { assert DrawnReach.watched?(File.join(home, _1), home, poetry), _1 }
      assert DrawnReach.watched?(File.join(poetry, "gems/poetry-ui/app/components/poetry/ui/calendar/component.rb"), home, poetry)
      assert DrawnReach.watched?(File.join(poetry, "script/draw_pages.rb"), home, poetry), "a file of Poetry's under the name of a script that draws"
      [ *DrawnReach::DRAWING.map { File.join(home, _1) }, File.join(dir, "gems/activesupport-8.1.3/lib/active_support.rb"),
        "#{home}-beside/app/made.rb", "#{poetry}-beside/lib/made.rb" ].each { refute DrawnReach.watched?(_1, home, poetry), _1 }
      # The scripts that draw are the one that is started and what it loads of the scripts beside it, and what those load.
      scripts = File.expand_path("../../script", __dir__)
      loaded = [ "draw_pages.rb" ]
      loaded.each { |file| File.read(File.join(scripts, file)).scan(/^\s*require_relative "(\w+)"/) { |(name)| loaded << "#{name}.rb" unless loaded.include?("#{name}.rb") } }
      assert_equal loaded.map { "script/#{_1}" }.sort, DrawnReach::DRAWING.sort, "no other file of the host's is left unwatched"

      # An item's demo as the host compiles it, under the name of its file, and a library, read as a page is drawn.
      demo = Module.new
      demo.module_eval("def self.year = Time.now.year\ndef self.side = rand(6)\n", File.join(home, "registry/items/made/demo.html.erb"), 1)
      library = Module.new
      write(dir, "gems/made-1.0/lib/made.rb" => "")
      library.module_eval("def self.year = Time.now.year\n", File.join(dir, "gems/made-1.0/lib/made.rb"), 1)
      DrawnAlone.watch { |file| DrawnReach.watched?(file, home, poetry) }
      seen = ->(&drawing) { DrawnAlone.page(Time.utc(2100, 6, 15), 7, &drawing).last }
      assert_equal({ "clock" => [ "Time.now" ] }, seen.() { demo.year }, "the demo's own read of the clock")
      assert_equal({ "chance" => [ "rand" ] }, seen.() { demo.side })
      assert_empty seen.() { library.year }
      # A file of the host's that is no page's own, under script/ or db/, read through as a page is drawn.
      write(home, "script/helper.rb" => "module ScriptHelper\n  def self.year = Time.now.year\nend\n", "db/seeds_helper.rb" => "module DbHelper\n  def self.side = rand(6)\nend\n")
      %w[script/helper.rb db/seeds_helper.rb].each { load File.join(home, _1) }
      assert_equal({ "clock" => [ "Time.now" ] }, seen.() { ScriptHelper.year })
      assert_equal({ "chance" => [ "rand" ] }, seen.() { DbHelper.side })
    end
  ensure
    DrawnAlone.release
    DrawnAlone.watch
  end

  def test_what_is_read_as_a_file_is_loaded_is_its_items_and_any_other_read_apart_is_the_whole_hosts
    made = { "demo.html.erb" => "<p>Made.</p>\n", "files/app/helpers/made_helper.rb" => "module MadeHelper\nend\n" }
    moved(items: ITEMS.merge("made" => made)) do
      home, poetry = "/drawn/ports", "/drawn/poetry"
      notes = [ [ "clock", "Time.now", "#{home}/app/helpers/made_helper.rb" ], [ "outside", "feeds.example:443", "#{home}/app/helpers/made_helper.rb" ],
                [ "chance", "rand", "#{home}/registry/items/plain/demo.html.erb" ], [ "outside", "hooks.example:443", "#{home}/config/initializers/feed.rb" ],
                [ "clock", "Date.today", "#{poetry}/gems/poetry-core/lib/poetry/core/defaults.rb" ], [ "chance", "sample", "#{home}/app/helpers/application_helper.rb" ],
                [ "outside", "a process, uname", "/gems/made-1.0/lib/made.rb" ] ]
      lines, loaded = DrawnReach.apart(notes, home, poetry)
      assert_equal({ "made" => { "clock" => %w[Time.now], "outside" => %w[feeds.example:443] }, "plain" => { "chance" => %w[rand] } }, loaded,
                   "a file an item writes into the host, and its demo: what is refused as the file is loaded is kept as what it reads is")
      assert_equal [ "app/helpers/application_helper.rb draws by chance as it is loaded or outside any page (sample), and no page says what the host keeps of it",
                     "poetry/gems/poetry-core/lib/poetry/core/defaults.rb reads the clock as it is loaded or outside any page (Date.today), and no page says what the host keeps of it",
                     "the host asks an outside service outside any page (a process, uname, from /gems/made-1.0/lib/made.rb), which is refused where pages are drawn",
                     "the host asks an outside service outside any page (hooks.example:443, from config/initializers/feed.rb), which is refused where pages are drawn" ], lines
      assert_equal [ [ "what tells the time is not found among the host's gems (tzinfo), and a clock read through it is seen by nobody" ], {} ],
                   DrawnReach.apart([], home, poetry, [ "tzinfo" ])
    end
  end

  def test_a_refusal_met_on_a_page_holds_by_whose_file_met_it
    made = { "demo.html.erb" => "<p>Made.</p>\n", "files/app/helpers/made_helper.rb" => "module MadeHelper\nend\n" }
    above = { "demo.html.erb" => "<p>Above.</p>\n", "item.yml" => { "registryDependencies" => %w[made] } }
    moved(items: ITEMS.merge("made" => made, "above" => above)) do
      home, poetry = "/drawn/ports", "/drawn/poetry"
      helper = "#{home}/app/helpers/made_helper.rb"
      notes = [ [ "refused", "feeds.example:443", helper, "made" ], [ "refused", "feeds.example:443", "#{home}/registry/items/made/demo.html.erb", "made" ],
                [ "refused", "lists.example:443", helper, "above" ], [ "refused", "tiles.example:443", helper, "plain" ], [ "refused", "maps.example:443", helper, nil ],
                [ "refused", "hooks.example:443", "#{home}/app/helpers/application_helper.rb", "made" ],
                [ "refused", "tweets.example:443", "#{poetry}/gems/poetry-ui/app/components/poetry/ui/feed/component.rb", "made" ],
                [ "refused", "a process, uname", "/gems/made-1.0/lib/made.rb", "made" ] ]
      lines, loaded = DrawnReach.apart(notes, home, poetry)
      assert_equal({ "made" => { "refused" => %w[feeds.example:443 lists.example:443] } }, loaded,
                   "met by a file of the item drawn, or of one it builds on: the file's item's, each word once")
      said = ->(by, word) { "#{by} asks an outside service as a page is drawn (#{word}), which is refused there, and no page says what the host keeps of it" }
      assert_equal [ said.("/gems/made-1.0/lib/made.rb", "a process, uname"), said.("app/helpers/application_helper.rb", "hooks.example:443"),
                     said.("app/helpers/made_helper.rb", "maps.example:443"), said.("app/helpers/made_helper.rb", "tiles.example:443"),
                     said.("poetry/gems/poetry-ui/app/components/poetry/ui/feed/component.rb", "tweets.example:443") ], lines,
                   "met by any other file, or on a page of an item that does not build on the file's, or on no item's page: nobody can say which pages it answers"
      assert_equal [ "a file of its own asks an outside service as a page is drawn (feeds.example:443), which is refused there, and nobody drew its page with what it is answered" ],
                   DrawnReach.kept_by(loaded["made"], "its own")
      assert_equal [ [ "the host has loaded what calls below Ruby (Fiddle), where the drawing stops no clock and refuses nothing" ], {} ],
                   DrawnReach.apart([], home, poetry, [], [ "Fiddle" ])
    end
  end

  def test_a_refusal_met_on_a_page_reaches_the_items_drawn_with_the_file_or_every_item
    made = { "demo.html.erb" => "<p>Made.</p>\n" }
    above = { "demo.html.erb" => "<p>Above.</p>\n", "item.yml" => { "registryDependencies" => %w[made] } }
    names = %w[above docked made plain tilted]
    moved(items: ITEMS.merge("made" => made, "above" => above)) do |base|
      drawn = lambda do |root, asked|
        lines(asked, loaded: File.basename(root) == base ? {} : { "made" => { "refused" => %w[feeds.example:443] } }) { |name| page(ITEMS.fetch(name, "<p>#{name}</p>\n")) }
      end
      with_no_host(drawn) { assert(DrawnReach.draw({ base => names }, jobs: 1) { nil }) }
      reached, said, checking = reached(base)
      assert_equal %w[above made], reached, "the item whose file met the refusal, and the one that builds on it, on the side it was met on alone"
      assert_equal %w[docked plain tilted], checking
      assert_includes said, "a file of its own asks an outside service as a page is drawn (feeds.example:443), which is refused there, " \
                            "and nobody drew its page with what it is answered: made"
      assert_includes said, "a file of an item it builds on asks an outside service as a page is drawn (feeds.example:443)"
    end
    line = "app/helpers/application_helper.rb asks an outside service as a page is drawn (feeds.example:443), which is refused there, and no page says what the host keeps of it"
    moved do |base|
      drawn = ->(root, asked) { lines(asked, apart: File.basename(root) == base ? [] : [ line ]) { |name| page(demo(name)) } }
      with_no_host(drawn) { assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil }) }
      reached, said, = reached(base)
      assert_equal %w[docked plain tilted], reached, "met by a file of the host's own, the side answers for no item"
      assert_includes said, "on #{Catalog.poetry} #{line}"
    end
  end

  def test_the_outside_note_is_the_reason_given_for_a_page_that_has_one
    moved do |base|
      asks = [ "its probe asks a server for something as it runs (fetch), and nobody drew what it is answered",
               "its page asks an outside service as it is drawn (tweets.example:443), which is refused there, and nobody drew what it is answered" ]
      keep_both(base) { |name| page(demo(name)) }
      rekeep(Catalog.poetry) { |kept| kept["pages"]["plain"]["asks"] = asks }
      rekeep(base) { |kept| kept["pages"]["tilted"]["asks"] = asks.first(1) }
      names, said, = reached(base)
      assert_equal %w[plain tilted], names
      assert_includes said, "#{asks.last}: plain", "what was seen as the page was drawn comes before what its files only name"
      assert_includes said, "#{asks.first}: tilted"
    end
  end

  def test_what_the_processes_wrote_is_let_go_once_it_is_kept
    moved do |base|
      out = File.join(DrawnReach.cache, base, "out")
      write(out, "bodies/items-plain.html.gz" => "a body kept in an earlier form", "pages-0-9.jsonl" => "{}\n")
      drawn = lambda do |root, names|
        write(File.join(root, "out"), "pages-0-0.jsonl" => "{}\n", "pages-0-0.log" => "what the process said\n")
        lines(names) { |name, _, time| page(demo(name), pins: name == "plain" && time == DrawnReach::LATER ? MAP.merge(ENGINE_NOW) : MAP) }
      end
      with_no_host(drawn) { assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil }) }
      assert_equal %w[frame.json pages-0-0.log], Dir.children(out).sort, "what a process said besides its lines stays, to be read when one stops"
      assert_equal %w[docked plain tilted], DrawnReach.side(base)["pages"].keys, "and the pages are kept"
      named = DrawnReach.side(base)["pages"].values.flat_map { |kept| kept["drawn"].map { _1["map"] } }.uniq
      assert_equal 2, named.size
      assert_equal named.sort, DrawnReach.side(base)["maps"].keys.sort, "with every script map a page names, whichever process wrote it and at whichever moment"
    end
  end

  def test_what_a_host_reads_outside_any_page_leaves_every_item_to_the_file_rules
    read = "poetry/gems/poetry-core/lib/poetry/core/defaults.rb reads the clock as it is loaded or outside any page (Time.now), and no page says what the host keeps of it"
    reached_for = "the host asks an outside service outside any page (feeds.example:443, from config/initializers/feed.rb), which is refused where pages are drawn"
    { { is: { apart: [ read ] } } => read, { was: { frame: { "apart" => [ reached_for ] } } } => reached_for }.each do |kept, line|
      moved do |base|
        keep_both(base, **kept) { |name| page(demo(name)) }
        names, said, checking = reached(base)
        assert_equal %w[docked plain tilted], names
        assert_empty checking
        assert_includes said, "on #{kept.key?(:is) ? Catalog.poetry : base} #{line}: script/prove --draw draws them"
      end
    end
  end

  def test_what_the_host_read_outside_any_page_as_its_pages_were_drawn_is_kept_with_the_side
    line = "poetry/lib/poetry.rb reads the clock as it is loaded or outside any page (Time.now), and no page says what the host keeps of it"
    moved do |base|
      drawn = ->(root, names) { lines(names, apart: File.basename(root) == base ? [ line ] : []) { |name| page(demo(name)) } }
      with_no_host(drawn) { assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil }) }
      assert_equal [ [ line ], [] ], [ base, Catalog.poetry ].map { DrawnReach.side(_1)["apart"] }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "on #{base} #{line}"
    end
  end

  def test_pages_kept_from_other_work_of_poetrys_checkout_are_drawn_again
    moved(WAS, IS.merge(NOTES => "NOTES = 1\n"), committed: false) do |base|
      now = Catalog.poetry
      asked = []
      drawn = lambda do |root, names|
        asked << [ File.basename(root), names ]
        lines(names) { |name| page(demo(name)) }
      end
      with_no_host(drawn) do
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil })
        assert_equal %w[docked plain tilted], reached(base).last
        File.write(File.join(Catalog::POETRY_ROOT, NOTES), "NOTES = 2\n")
        asked.clear
        DrawnReach.forget
        later = Catalog.poetry(fresh: true)
        refute_equal now, later, "a new file that changed: Poetry is another, and its name says so"
        assert_includes reached(base)[1], "their pages are not drawn on #{later}: script/prove --draw draws them"
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil })
        assert_equal [ [ later, %w[docked plain tilted] ] ], asked, "every page of it is drawn, and the side the items were proven on stands"
        assert_equal DrawnReach.work, DrawnReach.side(later)["work"]
        assert_equal %w[docked plain tilted], reached(base).last
        # Pages kept under the right name from other work, as a kept file changed by hand would be: drawn again.
        rekeep(later) { _1["work"] = "0a1b2c3d4e5f6a7b" }
        asked.clear
        DrawnReach.forget
        assert_includes reached(base)[1], "Poetry's checkout holds other work than the pages on #{later} were drawn on"
        assert(DrawnReach.draw({ base => %w[docked plain tilted] }, jobs: 1) { nil })
        assert_equal [ [ later, %w[docked plain tilted] ] ], asked
      end
    end
  end

  def test_a_kept_file_is_read_only_for_the_poetry_it_says_it_is_of
    moved do |base|
      keep_both(base) { |name| page(demo(name)) }
      assert_equal %w[docked plain tilted], reached(base).last
      FileUtils.cp(DrawnReach.kept(Catalog.poetry), DrawnReach.kept(base))
      DrawnReach.forget
      assert_nil DrawnReach.side(base), "the pages of the Poetry the host runs, under the name of the one the items were proven on"
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "their pages are not drawn on #{base}: script/prove --draw draws them"
    end
  end

  def test_a_body_sent_packed_is_not_taken_for_read
    moved do |base|
      keep_both(base) { |name| page(demo(name), headers: name == "plain" ? { "content-encoding" => "gzip" } : {}) }
      names, said, = reached(base)
      assert_equal %w[plain], names
      assert_includes said, "its page holds a body that is sent packed (gzip) and is not read for what it asks, and nobody drew what it is answered: plain"
    end
  end

  def test_the_work_of_poetrys_checkout_counts_the_files_git_ignores_that_a_host_reads
    moved(WAS.merge(".gitignore" => "dist/\nnode_modules/\n", "#{MOTION}/poetry-motion.gemspec" => gemspec("poetry-motion")), IS) do |base|
      keep_both(base) { |name| page(demo(name)) }
      assert_equal %w[docked plain tilted], reached(base).last
      now, work = Catalog.poetry, DrawnReach.work
      write(Catalog::POETRY_ROOT, "#{MOTION}/node_modules/kept/index.js" => "kept\n")
      assert_equal [ now, work ], [ Catalog.poetry(fresh: true), DrawnReach.work ], "a file git ignores where no host reads is no work"
      assert_equal %w[docked plain tilted], reached(base).last

      write(Catalog::POETRY_ROOT, BUILT => "export { built }\n")
      refute_equal work, DrawnReach.work
      built = Catalog.poetry(fresh: true)
      assert_match(/\A#{now}\+\h{8}\z/, built, "what a build left where a host is served from: Poetry is another")
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "their pages are not drawn on #{built}: script/prove --draw draws them"
    end
  end

  def test_pages_drawn_from_other_files_than_are_on_disk_are_left_to_the_file_rules
    { "registry/items/plain/demo.html.erb" => "an item's own file", "app/views/layouts/application.html.erb" => "what every page shares",
      "README.md" => "prose, whose words the stylesheet under every page is built from",
      "app/javascript/controllers/community/other_controller.js" => "a new script, which every page's script map names" }.each do |path, what|
      moved(host: { "README.md" => "The host.\n", "app/views/layouts/application.html.erb" => "<html><%= yield %></html>\n" }) do |base|
        keep_both(base) { |name| page(demo(name)) }
        assert_equal %w[docked plain tilted], reached(base).last
        write(Catalog::ROOT, path => "<p class=\"text-lg\">Other.</p>\n")
        names, said, checking = reached(base)
        assert_equal %w[docked plain tilted], names, what
        assert_empty checking
        assert_includes said, "the pages drawn on #{base} were drawn from other files than the host has now: script/prove --draw draws them"
      end
    end
    moved do |base|
      keep(base) { |name| page(demo(name)) }
      write(Catalog::ROOT, "registry/items/plain/demo.html.erb" => "<p>Plainer.</p>\n")
      keep(Catalog.poetry) { |name| page(demo(name)) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names, "one side alone drawn from the files as they are"
      assert_includes said, "the pages drawn on #{base} were drawn from other files"
    end
    moved do |base|
      keep_both(base) { |name| page(demo(name)) }
      write(Catalog::ROOT, "registry/items/plain/screenshot.webp" => "another picture", "tmp/proof/items.json" => "{}\n")
      File.write(File.join(Catalog::ROOT, ".gitignore"), "/tmp/\n") && keep_both(base) { |name| page(demo(name)) }
      write(Catalog::ROOT, "registry/items/plain/screenshot.webp" => "a third picture", "tmp/proof/items.json" => "{ }\n")
      assert_equal %w[docked plain tilted], reached(base).last, "a screenshot, and what git ignores, draw no page"
    end
  end

  def test_an_error_on_either_side_is_left_to_the_file_rules
    %i[was is].each do |broken|
      moved do |base|
        keep_both(base) { |name, side| page(demo(name), status: name == "docked" && side == broken ? 500 : 200) }
        names, said, checking = reached(base)
        assert_equal %w[docked], names
        assert_equal %w[plain tilted], checking
        assert_includes said, "/items/docked answers 500 on #{broken == :was ? base : Catalog.poetry}: docked"
      end
    end
    moved do |base|
      keep_both(base) { |name| page(demo(name), status: name == "docked" ? 404 : 200) }
      assert_equal %w[docked], reached(base).first, "the same error on both is no page to compare"
    end
  end

  def test_an_address_the_host_answers_that_nobody_drew_is_left_to_the_file_rules
    links = { "plain" => %(<a href="/">Every item</a>), "docked" => %(<a href="?page=2">Next</a>),
              "tilted" => %(<form action="/threads/7" method="post"><img src="/assets/photo-0a1b2c3d.png"><a href="#top">Top</a></form>) }
    moved do |base|
      keep_both(base) { |name| page(links.fetch(name)) }
      names, said, checking = reached(base)
      assert_equal %w[docked plain], names
      assert_equal %w[tilted], checking, "a path no route takes, an asset and a place in the page ask the host for nothing that was not seen"
      assert_includes said, "names /, which the host answers and nobody drew: plain"
      assert_includes said, "names /items/docked?page=2, which the host answers and nobody drew: docked"
    end
    elsewhere = { "plain" => %(<div data-href-value="/poetry/llms.txt"></div>), "docked" => %(<script>fetch("/items/tilted")</script>),
                  "tilted" => %(<a href="https://example.com/">Away</a><a href="mailto:a@example.com">Write</a><link rel="icon" href="/icon.png">) }
    moved do |base|
      keep_both(base) { |name| page(elsewhere.fetch(name)) }
      names, = reached(base)
      assert_equal %w[docked plain], names, "a path in quotes anywhere in the page"
    end
    moved do |base|
      pinned = MAP.merge("live" => "/poetry/live.js")
      keep_both(base) { |name| page(demo(name), pins: pinned) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names, "a pin the host answers by a route is no file with a stamp of its content"
      assert_includes said, "names /poetry/live.js, which the host answers and nobody drew"
    end
  end

  def test_an_address_a_probe_goes_to_that_nobody_drew_is_left_to_the_file_rules
    probes = { "docked" => %(visit "\#{origin}/items/docked"\npress("/")\nexpect("it stays") { js("location.pathname") == "/messages" }\n),
               "plain" => %(url = "\#{origin}/items/plain?sort=\#{key}"\n), "tilted" => %(visit "\#{origin}/items/docked"\n) }
    items = ITEMS.to_h { |name, demo| [ name, { "demo.html.erb" => demo, "probe.rb" => probes.fetch(name) } ] }
    moved(items: items) do |base|
      keep_both(base) { |name| page(demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[plain tilted], names
      assert_equal %w[docked], checking, "its own page as it is drawn, a key to press and a path no route takes are no page nobody drew"
      assert_includes said, "its probe goes to /items/plain?sort=#, which the host answers and nobody drew: plain"
      assert_includes said, "its probe goes to /items/docked, which the host answers and nobody drew: tilted"
    end
  end

  def test_a_probe_that_asks_a_server_by_script_is_left_to_the_file_rules
    probes = { "docked" => %(click text: "Next"\nexpect("it stays") { js("location.pathname === '/items/docked' && location.hash == ''") }\n),
               "plain" => %(away = "\#{js("location.pathname")}?away"\njs(%(void Turbo.visit(\#{away.to_json})))\n),
               "tilted" => %(expect("it loads") { js("fetch('rows.json').then((rows) => rows.ok)") }\n) }
    items = ITEMS.to_h { |name, demo| [ name, { "demo.html.erb" => demo, "probe.rb" => probes.fetch(name) } ] }
    moved(items: items) do |base|
      keep_both(base) { |name| page(demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[plain tilted], names
      assert_equal %w[docked], checking, "a probe that reads where the page is asks for nothing"
      assert_includes said, "its probe asks a server for something as it runs (Turbo.visit), and nobody drew what it is answered: plain"
      assert_includes said, "its probe asks a server for something as it runs (fetch), and nobody drew what it is answered: tilted"
    end
  end

  def test_a_script_that_asks_a_server_as_it_runs_is_left_to_the_file_rules
    controller = ->(body) { "import { Controller } from \"@hotwired/stimulus\"\nexport default class extends Controller { #{body} }\n" }
    scripts = { "docked" => { "files/app/javascript/controllers/community/docked_controller.js" => controller.("load() { fetch(this.urlValue) }") },
                "plain" => { "files/app/javascript/controllers/community/plain_controller.js" =>
                               controller.("connect() { if (location.hash === \"#top\" || this.location == null) this.element.focus() }") },
                "tilted" => {} }
    items = ITEMS.to_h { |name, demo| [ name, { "demo.html.erb" => demo }.merge(scripts.fetch(name)) ] }
    moved(items: items) do |base|
      keep_both(base) { |name| page(demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[docked], names
      assert_equal %w[plain tilted], checking, "a script that reads where the page is asks for nothing"
      assert_includes said, "a script of its own asks a server for something as it runs (fetch), and nobody drew what it is answered: docked"
    end
    built = items.merge("tilted" => items["tilted"].merge("item.yml" => { "registryDependencies" => %w[docked] }),
                        "plain" => { "demo.html.erb" => demo("plain"), "item.yml" => { "demoDependencies" => %w[tilted] } })
    moved(items: built) do |base|
      keep_both(base) { |name| page(demo(name)) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names, "an item draws with the scripts of the items it builds on or shows, however far down"
      assert_includes said, "a script of an item it builds on asks a server for something as it runs (fetch), and nobody drew what it is answered: plain, tilted"
    end
    { "app/javascript/application.js" => %(import "controllers"\nnew EventSource(document.body.dataset.events)\n),
      "vendor/javascript/reload.js" => "export const again = () => window.location.reload()\n" }.each do |path, script|
      moved(host: { path => script }) do |base|
        keep_both(base) { |name| page(demo(name)) }
        names, said, = reached(base)
        assert_equal %w[docked plain tilted], names, path
        assert_includes said, "a script of the host's that every page is handed asks a server for something as it runs"
      end
    end
  end

  def test_what_a_page_asks_for_as_it_runs_is_left_to_the_file_rules
    asking = { "docked" => %(<form data-action="submit->docked#send"><input name="q"></form>),
               "plain" => %(<form method="dialog"><button>Close</button></form><form action="/messages" method="post" data-action="input->plain#save"></form>),
               "tilted" => %(<button onclick="window.location.href = this.dataset.next">Next</button>) }
    moved do |base|
      keep_both(base) { |name| page(asking.fetch(name)) }
      names, said, checking = reached(base)
      assert_equal %w[docked tilted], names
      assert_equal %w[plain], checking, "a form that closes a dialog, and one sent to a path no route takes, ask the host for nothing that was not seen"
      assert_includes said, "its page holds a form that names no address, and nobody drew what it is answered: docked"
      assert_includes said, "its page holds a script that asks a server for something as it runs (location.href), and nobody drew what it is answered: tilted"
    end
    posted = %(<form method="post" action="#"><input name="q"></form>)
    moved do |base|
      keep_both(base) { |name| page(name == "docked" ? %(#{posted}<button formmethod="get">Look</button>) : posted) }
      names, said, checking = reached(base)
      assert_equal %w[docked tilted], names, "a form posted to its own page asks for it where a route takes what is posted, or a button sends it to be read"
      assert_equal %w[plain], checking, "posted where no route takes it, it asks for a path no route takes"
      assert_includes said, "its page holds a form that names no address, and nobody drew what it is answered: docked, tilted"
    end
    again = { "docked" => %(<form action="#rows"><input name="q"></form>), "plain" => %(<div data-next-value="?page=2&amp;sort=name"></div>),
              "tilted" => %(<turbo-cable-stream-source channel="Turbo::StreamsChannel" signed-stream-name="0a"></turbo-cable-stream-source>) }
    moved do |base|
      keep_both(base) { |name| page(again.fetch(name)) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "its page holds a form that names no address, and nobody drew what it is answered: docked"
      assert_includes said, "names /items/plain?page=2&sort=name, which the host answers and nobody drew: plain"
      assert_includes said, "its page holds a stream from the server, and nobody drew what it is answered: tilted"
    end
  end

  def test_what_every_page_stands_in_must_be_the_same_on_both
    { { "stack" => FRAME["stack"] + %w[Poetry::Gate] } => "the host is built of other middleware on",
      { "nowhere" => [ FRAME["nowhere"].first.merge("status" => 200) ] } => "the host answers a path none of its routes takes otherwise on",
      { "served" => FRAME["served"] + [ "#{MOTION}/themes" ] } => "serves files from #{MOTION}/themes, which the file rules do not read as files" }.each do |frame, why|
      moved do |base|
        keep_both(base, is: { frame: frame }) { |name| page(demo(name)) }
        names, said, checking = reached(base)
        assert_equal %w[docked plain tilted], names, why
        assert_empty checking
        assert_includes said, why
      end
    end
    moved do |base|
      keep_both(base, was: { failed: "the host does not start there (LoadError)" }) { |name| page(demo(name)) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "the pages drawn on #{base} were not made: the host does not start there (LoadError)"
    end
    moved do |base|
      keep_both(base) { |name| page(demo(name)) }
      rekeep(base) { _1["form"] = "0" }
      assert_equal %w[docked plain tilted], reached(base).first, "a drawing kept in another form is not read"
    end
    moved do |base|
      layered = { frame: { "stack" => FRAME["stack"] + [ "Poetry::Ui::Preview#{DrawnReach::OWN}" ] } }
      keep_both(base, was: layered, is: layered) { |name| page(demo(name)) }
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names, "the same layer on both, which may answer another way on each"
      assert_includes said, "a request passes Poetry::Ui::Preview (Poetry's own) before the host's routes, and what that answers is not drawn"
    end
  end

  CHECK = "#{CORE}/lib/poetry/core/check.rb".freeze
  CHECKED = { CHECK => "module Poetry\n  module Core\n    module Check\n      RULES = 1\n    end\n  end\nend\n" }.freeze
  CHECKED_NOW = { CHECK => CHECKED[CHECK].sub("RULES = 1", "RULES = 2") }.freeze

  def test_a_page_that_differs_holds_an_item_the_file_rules_only_hold_to_the_check
    moved(WAS.merge(CHECKED), CHECKED_NOW) do |base|
      names, said, checking = reached(base)
      assert_empty names
      assert_equal %w[docked plain tilted], checking, "by the file rules alone the change is the check's to read"
      assert_includes said, "script/prove --draw draws them"
      assert_equal({ base => %w[docked plain tilted] }, PoetryReach.to_draw(Catalog.names.to_h { [ _1, { "poetry" => base } ] }))

      keep_both(base) { |name, side| page(name == "plain" && side == :is ? "<p>Other.</p>" : demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[plain], names
      assert_equal %w[docked tilted], checking
      assert_includes said, "so 3 owe a check. Their pages as drawn on both say which of them it changes: 2 are handed to a browser the same " \
                            "and owe poetry:check alone, 1 are held"
    end
    moved(WAS.merge(CHECKED), CHECKED_NOW) do |base|
      keep_both(base) { |name, side| page(demo(name)) unless name == "plain" && side == :was }
      names, said, checking = reached(base)
      assert_empty names, "an item the drawing does not answer for has the file rules' answer, which is the check"
      assert_equal %w[docked plain tilted], checking
      assert_includes said, "script/prove --draw draws the pages that are missing"
      assert_includes said, "2 are handed to a browser the same, 1 more the drawing does not answer for and the file rules do not reach, " \
                            "and all 3 owe poetry:check alone, 0 are held", "and is not counted as a page a browser is handed the same"
    end
  end

  def test_the_drawing_is_asked_only_where_the_file_rules_hold_an_item_for_what_a_page_is_drawn_with
    prose = "#{CORE}/README.md"
    moved(WAS.merge(prose => "Poetry's core.\n"), { prose => "The core of Poetry.\n" }) do |base|
      keep_both(base) { |name, side| page(side == :is ? "<p>Other.</p>" : demo(name)) }
      names, said, checking = reached(base)
      assert_empty names, "the file rules hold no item, and that is their answer as it is"
      assert_empty checking
      refute_includes said, "as drawn"
      assert_empty PoetryReach.to_draw(Catalog.names.to_h { [ _1, { "poetry" => base } ] })
    end
    moved(WAS, { ENGINE => "export const animate = () => { requestAnimationFrame(animate) }\n" }) do |base|
      keep_both(base) { |name, side| page(side == :is ? "<p>Other.</p>" : demo(name)) }
      names, said, checking = reached(base)
      assert_equal %w[docked], names, "nothing a page is drawn with changed: the scripts are the file rules' alone"
      assert_empty checking
      refute_includes said, "as drawn"
    end
    moved do |base|
      assert_equal({ base => %w[docked plain tilted] }, PoetryReach.to_draw(Catalog.names.to_h { [ _1, { "poetry" => base } ] }))
      assert_empty PoetryReach.to_draw(Catalog.names.to_h { [ _1, { "poetry" => "#{base}+0a1b2c3d" } ] }), "work that was never committed cannot be drawn again"
    end
  end

  def test_work_not_committed_in_poetry_is_drawn_and_read_as_it_is
    moved(WAS, IS.merge(ENGINE => "export const animate = () => { requestAnimationFrame(animate) }\n"), committed: false) do |base|
      assert_match(/\A#{base}\+\h{8}\z/, Catalog.poetry)
      keep_both(base) { |name, side| page(demo(name), pins: side == :is ? MAP.merge(ENGINE_NOW) : MAP) }
      names, _, checking = reached(base)
      assert_equal %w[docked], names
      assert_equal %w[plain tilted], checking
    end
    notes = "#{CORE}/lib/poetry/core/notes.rb"
    moved(WAS, IS.merge(notes => "NOTES = 1\n"), committed: false) do |base|
      keep_both(base) { |name| page(demo(name)) }
      assert_equal %w[docked plain tilted], reached(base).last
      now = Catalog.poetry
      File.write(File.join(Catalog::POETRY_ROOT, notes), "NOTES = 2\n")
      later = Catalog.poetry(fresh: true)
      refute_equal now, later, "a new file changed again is another Poetry: its name tells what the file holds"
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "their pages are not drawn on #{later}: script/prove --draw draws them"
    end
  end

  def test_a_file_a_browser_is_handed_keeps_the_file_rules
    loaded = %w[poetry-core poetry-ui poetry-motion]
    handed = %W[#{ENGINE} #{MOTION}/app/assets/stylesheets/poetry/motion.css #{MOTION}/lib/generators/poetry/motion/install_generator.rb
                gems/poetry-docs/app/views/docs/index.html.erb README.md #{MOTION}/vendor/javascript/spring.js #{MOTION}/dist/javascript/poetry/motion/index.js]
    drawn = %W[#{BASE} #{MOTION}/config/importmap.rb #{MOTION}/config/locales/en.yml #{MOTION}/config/component_registry.yml
               #{MOTION}/config/controllers_manifest.json #{MOTION}/lib/tasks/poetry/motion.rake #{MOTION}/app/components/poetry/motion/dock/component.html.erb
               #{MOTION}/poetry-motion.gemspec #{MOTION}/package.json poetry.gemspec lib/poetry.rb]
    assert_equal handed, handed.select { DrawnReach.handed?(_1, loaded) }
    assert_empty drawn.select { DrawnReach.handed?(_1, loaded) }
  end

  def test_what_is_kept_of_an_answer
    host = Host.new
    status, headers, body = page(demo("docked"))
    kept, map = DrawnReach.read("/items/docked", status, headers, body, host)
    again, = DrawnReach.read("/items/docked", *page(demo("docked")), host)
    assert_equal kept, again, "what is made for the one request is no part of what is kept"
    assert_equal "a browser", kept["as"]
    assert_equal({ "content-type" => "text/html; charset=utf-8", "etag" => "of the body", "link" => headers["link"], "server-timing" => "",
                   "set-cookie" => "_host_session=; path=/; httponly; samesite=lax", "x-request-id" => "", "x-runtime" => "" }, kept["headers"])
    assert_equal 200, kept["status"]
    assert_empty kept["unseen"]
    assert_equal MAP.sort.to_h, map["imports"]
    assert_equal PRELOADED.map { MAP[_1] }, map["preloads"]
    assert_equal "poetry:#{ENGINE}", map["sources"][MAP["@poetry/motion/engine"]]
    assert_equal "host:app/javascript/application.js", map["sources"][MAP["application"]]

    other, = DrawnReach.read("/items/docked", status, headers, body.sub("data-controller", "data-controllers"), host)
    refute_equal kept["body"], other["body"]
    other, other_map = DrawnReach.read("/items/docked", *page(demo("docked"), pins: MAP.merge(ENGINE_NOW)), host)
    assert_equal kept["body"], other["body"], "the script map is set aside from the body"
    refute_equal kept["map"], other["map"]
    assert_equal ENGINE_NOW.values.first, other_map["imports"]["@poetry/motion/engine"]

    hinted = headers.merge("link" => "#{headers["link"]}, <#{MAP["application"]}>; rel=modulepreload")
    other, other_map = DrawnReach.read("/items/docked", status, hinted, body, host)
    assert_equal kept["headers"]["link"], other["headers"]["link"], "a header that preloads a script is the script map's"
    assert_includes other_map["preloads"], MAP["application"]
    refute_equal map["shapes"], other_map["shapes"]
    assert_equal "W/\"0a\"", DrawnReach.read("/items/docked", status, headers.merge("etag" => "W/\"0a\""), body, host).first["headers"]["etag"]
    assert_equal "9", DrawnReach.read("/items/docked", status, headers.merge("content-length" => "9"), body, host).first["headers"]["content-length"]
    assert_equal "of the body", DrawnReach.read("/items/docked", status, headers.merge("content-length" => body.bytesize.to_s), body, host).first["headers"]["content-length"]
  end

  def test_the_addresses_a_page_names
    host = Host.new
    unseen = ->(html) { DrawnReach.unseen("/items/docked", html, host) }
    assert_empty unseen.(%(<a href="#top"></a><a href=""></a><a href="https://example.com/a"></a><a href="//cdn.example.com/a.js"></a>))
    assert_empty unseen.(%(<a href="mailto:a@example.com"></a><img src="data:image/png;base64,AAAA"><a href="javascript:void(0)"></a>))
    assert_empty unseen.(%(<form action="/messages" method="post"><button formaction="/messages/7?kind=draft"></button></form><img src="/icon.png">))
    assert_empty unseen.(%(<img srcset="/assets/a-0a1b2c3d.png 1x, /assets/b-0a1b2c3d.png 2x"><div data-controller="poetry--motion--dock"></div>))
    assert_equal %w[/], unseen.(%(<a href="/">Home</a>))
    assert_equal %w[/items/docked/together], unseen.(%(<a href="/items/docked/together">Together</a>))
    assert_equal %w[/items/docked], unseen.(%(<turbo-frame id="rows" src="/items/docked" loading="lazy"></turbo-frame>)), "the page itself, asked for again"
    assert_equal %w[/items/docked?page=2&sort=name], unseen.(%(<a href="?page=2&amp;sort=name">Next</a>))
    assert_equal %w[/items/other], unseen.(%(<a href="other">A page beside this one</a>))
    assert_equal %w[/items/tilted], unseen.(%(<a href="http://localhost/items/tilted">By its whole address</a>))
    assert_equal %w[/poetry/llms.txt], unseen.(%(<div data-routes="{&quot;docs&quot;:&quot;/poetry/llms.txt&quot;}"></div>))
    assert_equal %w[/items/tilted], unseen.(%(<script>const next = '/items/tilted'</script>))
    assert_equal %w[/ /items/tilted], unseen.(%(<img srcset="/ 1x, /items/tilted 2x">))
    assert_equal [ "http://[" ], unseen.(%(<a href="http://[">An address that cannot be read</a>))
    assert_equal %w[/items/tilted], unseen.(%(<a href=/items/tilted>With no quotes</a>))
    assert_equal %w[/], unseen.(%(<a href=/>Home, with no quotes</a>))
    assert_equal %w[/poetry/llms.txt], unseen.(%(<p>The docs for agents are at /poetry/llms.txt, as text.</p>))
    assert_equal %w[/up.], unseen.(%(<p>The host says it is up at /up.</p>))
    assert_equal %w[/items/tilted], unseen.(%(<div style="background: url(/items/tilted)"></div>))
    assert_equal %w[/items/tilted], unseen.(%(<meta http-equiv="refresh" content="5;url=/items/tilted">))
    assert_equal %w[/items/tilted], unseen.(%(<script>const next = "\\/items\\/tilted"</script>))
    assert_equal %w[/items/tilted], unseen.(%(<div data-row="&lt;a href=&quot;/items/tilted&quot;&gt;Next&lt;/a&gt;"></div>))
    assert_equal %w[/items/tilted], unseen.(%(<a href="http://127.0.0.1:3000/items/tilted">By the number of the machine</a>))
    assert_equal %w[/items/tilted], unseen.(%(<a href="//127.0.0.1:3000/items/tilted">The same, by whatever scheme the page has</a>))
    assert_equal %w[/], unseen.(%(<div data-home="/"></div>)), "the root alone, in quotes"
    assert_equal %w[/], unseen.(%(<script>const home = {"path":"/"}</script>))
    assert_equal %w[/items/tilted], unseen.(%(<div data-next="&#47;items&#47;tilted"></div>)), "a slash written as a browser reads one"
    assert_empty unseen.(%(<img src="/poetry/mark.svg">)), "a file the host serves, at a path a route would take without it"
    assert_equal %w[/cable], unseen.(%(<div data-cable-url-value="ws://localhost/cable"></div>))
    assert_equal [ "a stream from the server" ], unseen.(%(<turbo-cable-stream-source channel="Turbo::StreamsChannel" signed-stream-name="0a"></turbo-cable-stream-source>))
    assert_equal %w[/items/docked?page=2], unseen.(%(<div data-next-value="?page=2"></div>)), "a query in quotes asks for the page again"
    assert_equal %w[/items/docked?page=2], unseen.(%(<script>const next = {"query":"?page=2"}</script>))
    assert_empty unseen.(%(<p>Is it "?" or "?!" that ends it, and what of "a?b=c"?</p>))
    assert_equal [ "a form that names no address" ], unseen.(%(<form><input name="q"></form>))
    assert_equal [ "a form that names no address" ], unseen.(%(<form class="a>b" action="" data-action="submit->q#send"></form>))
    assert_equal [ "a form that names no address" ], unseen.(%(<FORM ACTION='#top' METHOD=get></FORM>))
    assert_empty unseen.(%(<form method="dialog"></form><form method=dialog></form><form data-action="click->q#send" action="/messages"></form>))
    assert_empty unseen.(%(<form action=/messages></form><p>A form in prose, and a <formula> too.</p>))
    assert_empty unseen.(%(<form method="post"><input name="q"></form><form METHOD=POST action="#"></form>)), "posted to a page no route takes what is posted to"
    assert_equal [ "a form that names no address" ], unseen.(%(<form method="post"></form><input type="submit" formmethod="get">))
    assert_equal [ "a form that names no address" ], DrawnReach.unseen("/items/tilted?page=2", %(<form method="post"></form>), host)
    assert_equal [ "a form that names no address" ], unseen.(%(<form method="put"></form>)), "a way no browser sends a form is the way it reads"
    assert_equal [ "/items/docked", "a form that names no address" ], unseen.(%(<form><a href="/items/docked">Again</a></form>)), "after the addresses"
    { %(<script>fetch(next)</script>) => "fetch", %(<script>await fetch (next)</script>) => "fetch", %(<a onclick="Turbo.visit(next)">Next</a>) => "Turbo.visit",
      %(<script>location = next</script>) => "location", %(<script>window.location.href=next</script>) => "location.href",
      %(<script>location.assign(next)</script>) => "location.assign", %(<script>document.location.replace(next)</script>) => "location.replace",
      %(<script>location.reload()</script>) => "location.reload", %(<script>new XMLHttpRequest()</script>) => "XMLHttpRequest",
      %(<script>navigator.sendBeacon(next)</script>) => "sendBeacon", %(<script>window.open(next)</script>) => "window.open",
      %(<script>new  WebSocket(next)</script>) => "new WebSocket", %(<script>new EventSource(next)</script>) => "new EventSource",
      %(<script>const consumer = await cable.getConsumer()</script>) => "getConsumer", %(<script>createConsumer()</script>) => "createConsumer",
      %(<button onclick="fetch&#40;next&#41;">Load</button>) => "fetch" }.each do |html, word|
      assert_equal [ "a script that asks a server for something as it runs (#{word})" ], unseen.(html), html
    end
    assert_empty unseen.(%(<script>if (location.hash === "#a" || location.pathname == here || allocation == 1) refetch(); prefetch (x)</script>))
    assert_empty unseen.(%(<script>const consumers = []; history.replaceState({}, "", location.hash)</script>))
    assert_empty unseen.(%(<script>const shader = "layout(location = 0) in vec4 a_position; layout(std140, location=1, binding = 2) uniform b;"</script>))
    assert_equal [ "a script that asks a server for something as it runs (location)" ], unseen.(%(<script>location = 0 + next</script>))
    assert_empty unseen.(%(<p>One of 3/4, and/or a date 12/25, text/html, a closing </p><br /><a href="https://example.com/items/tilted">Away</a>))
    assert_equal %w[/poetry/live.js], DrawnReach.unseen("/items/docked", "<p>Plain.</p>", host, %w[/assets/application-11111111.js /poetry/live.js https://cdn.example.com/chart.js])
  end

  def test_what_the_pages_are_drawn_from
    moved(host: { ".gitignore" => "/tmp/\n", "README.md" => "The host.\n" }) do
      root = Catalog::ROOT
      was = DrawnReach.inputs(root, DrawnReach.listed)
      after = lambda do |path, text|
        write(root, path => text)
        DrawnReach.inputs(root, DrawnReach.listed)
      end
      %w[registry/items/plain/demo.html.erb app/views/layouts/application.html.erb README.md test/script/a_test.rb script/prove public/r/plain.json
         config/importmap.rb Gemfile.lock app/javascript/controllers/community/other_controller.js].each do |path|
        refute_equal was, (was = after.(path, "other\n")), path
      end
      %w[registry/items/plain/screenshot.webp tmp/drawn/0a.json].each { |path| assert_equal was, after.(path, "other\n"), path }
      assert_nil DrawnReach.listed(File.join(root, "nowhere"))
    end
    Dir.mktmpdir do |dir|
      host(dir, items: ITEMS)
      standing(dir, poetry: dir) do
        assert_nil DrawnReach.on_disk, "a folder git cannot list"
        %w[0a 0b].each { DrawnReach.write(_1, "form" => DrawnReach::FORM, "poetry" => _1, "from" => nil, "pages" => {}) }
        assert_equal "git cannot list the files the host has now", DrawnReach.answer("0a", %w[plain], {}, now: "0b"),
                     "where nothing says what is on disk, no drawing is taken for one of it"
      end
    end
  end
end
