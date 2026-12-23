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
  # asks for an item's page, or a line saying why the page could not be
  # drawn, or nil for a page nobody drew.
  def keep(stamp, frame: {}, failed: nil)
    from = DrawnReach.inputs(Catalog::ROOT, DrawnReach.listed)
    maps = {}
    pages = Catalog.names.filter_map do |name|
      drawn = DrawnReach.asked(name).map do |address, who|
        answer = yield(name, who) or break
        break answer if answer.is_a?(String)

        page, map = DrawnReach.read(address, *answer, Host.new, as: who)
        maps[page["map"]] = map
        page.merge("session" => "0a")
      end or next
      next [ name, { "failed" => drawn } ] if drawn.is_a?(String)

      [ name, { "drawn" => drawn, "asks" => DrawnReach.asks(name, Catalog::ROOT, Host.new) } ]
    end
    kept = { "form" => DrawnReach::FORM, "poetry" => stamp, "from" => from, "work" => (DrawnReach.work if stamp == Catalog.poetry),
             "frame" => FRAME.merge(frame), "maps" => maps, "pages" => pages.to_h }
    DrawnReach.write(stamp, failed ? kept.merge("failed" => failed) : kept)
  end

  # Keeps both sides: the block gives each page's answer on the Poetry the
  # items were proven on (:was) and on the one the host runs now (:is),
  # to whoever asks.
  def keep_both(base, was: {}, is: {})
    keep(base, **was) { |name, who| yield(name, :was, who) }
    keep(Catalog.poetry, **is) { |name, who| yield(name, :is, who) }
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

  def test_a_page_kept_from_the_files_as_they_are_is_not_drawn_again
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
      assert_equal [ [ base, %w[tilted], true, false ], [ now, %w[plain], true, true ] ], draw.call.first, "a page that is missing or could not be drawn, beside what is kept"

      keep_both(base) { |name| page(demo(name)) }
      keep(base, failed: "the host does not start there") { |name| page(demo(name)) }
      assert_equal [ [ base, %w[docked plain tilted], false, false ] ], draw.call.first, "a side that could not be made is made again"

      keep_both(base) { |name| page(demo(name)) }
      File.write(File.join(Catalog::ITEMS, "plain", "demo.html.erb"), "<p>Plainer.</p>\n")
      assert_equal [ [ base, %w[docked plain tilted], false, false ], [ now, %w[docked plain tilted], false, true ] ], draw.call.first,
                   "one file changed: every page stands in what is made of all of them"
    ensure
      DrawnReach.define_singleton_method(:draw_side, drawing) if drawing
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
        assert_equal [ [ Catalog.poetry, %w[docked plain tilted], false, true ] ], asked, "the commit the items were proven on holds no such work"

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
        was, now = File.join(cache, "was"), File.join(cache, "now")
        files = DrawnReach.snapshot(base, was, today: false)
        assert_equal DrawnReach.listed, files
        assert_includes files, "app/models/note.rb", "a new file git does not ignore is on disk, and drawn with"
        assert_equal "<p>Not committed.</p>\n", File.read(File.join(was, "ports/registry/items/plain/demo.html.erb"))
        refute File.exist?(File.join(was, "ports/tmp")), "what git ignores is no part of what a page is drawn from"
        refute File.exist?(File.join(was, "ports/log/development.log"))
        assert File.file?(File.join(was, "ports/public/r/item-60.json"))
        assert_empty Dir.glob("public/assets/**/*", File::FNM_DOTMATCH, base: File.join(was, "ports")).select { File.file?(File.join(was, "ports", _1)) },
                     "in a folder copied whole too"
        assert_equal WAS[BASE], File.read(File.join(was, "poetry", BASE)), "Poetry as the commit holds it, whatever the checkout holds now"
        refute File.symlink?(File.join(was, "poetry"))
        assert_equal DrawnReach.inputs(Catalog::ROOT, files), DrawnReach.inputs(File.join(was, "ports"), files)

        DrawnReach.snapshot(Catalog.poetry, now, today: true)
        assert_equal File.realpath(Catalog::POETRY_ROOT), File.realpath(File.join(now, "poetry")), "the checkout itself for the Poetry the host runs"
        assert_equal IS[BASE], File.read(File.join(now, "poetry", BASE))
        assert_raises(RuntimeError) { DrawnReach.snapshot("0a1b2c3d4e5f", File.join(cache, "none"), today: false) }
      end
    end
  end

  def test_what_is_kept_for_a_poetry_no_item_is_proven_on_is_let_go
    moved do |base|
      Dir.mktmpdir do |cache|
        ENV["PORTS_DRAWN_ROOT"] = cache
        keep_both(base) { |name| page(demo(name)) }
        gone = "0a1b2c3d4e5f"
        [ base, gone ].each { DrawnReach.snapshot(_1 == gone ? base : _1, File.join(DrawnReach.cache, _1), today: false) }
        DrawnReach.snapshot(Catalog.poetry, File.join(DrawnReach.cache, "linked"), today: true)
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
    assert_equal [ [ "/items/plain", "a browser" ], [ "/items/plain", "a script" ] ], moved { break DrawnReach.asked("plain") }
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
      assert_includes said, "so 3 owe a check. Their pages as drawn on both say which of them it changes: 2 are handed to a browser the same"
    end
    moved(WAS.merge(CHECKED), CHECKED_NOW) do |base|
      keep_both(base) { |name, side| page(demo(name)) unless name == "plain" && side == :was }
      names, said, checking = reached(base)
      assert_empty names, "an item the drawing does not answer for has the file rules' answer, which is the check"
      assert_equal %w[docked plain tilted], checking
      assert_includes said, "script/prove --draw draws the pages that are missing"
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
      assert_equal now, Catalog.poetry(fresh: true), "a new file changed again leaves Poetry under the same name"
      names, said, = reached(base)
      assert_equal %w[docked plain tilted], names
      assert_includes said, "Poetry's checkout holds other work than the pages on #{now} were drawn on"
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
        %w[0a 0b].each { DrawnReach.write(_1, "form" => DrawnReach::FORM, "from" => nil, "pages" => {}) }
        assert_equal "git cannot list the files the host has now", DrawnReach.answer("0a", %w[plain], {}, now: "0b"),
                     "where nothing says what is on disk, no drawing is taken for one of it"
      end
    end
  end
end
