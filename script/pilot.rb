# frozen_string_literal: true

# What the browser steps share (script/screenshot_registry and
# script/export_demos): the pilot host started on a port of its own, a
# headless Chrome, and a page that records what goes wrong while it loads.
ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)
require "bundler/setup"
require "etc"
require "ferrum"
require "net/http"
require "socket"

module Pilot
  ROOT = File.expand_path("..", __dir__)
  ITEMS = File.join(ROOT, "registry/items")
  # A desktop window. A demo taller than it is captured past its bottom
  # edge; a taller window would stretch a block that fills the screen.
  WINDOW = [ 1280, 900 ].freeze
  # What Chrome is told of its pointer: a mouse, which is fine and hovers.
  # A laptop's Chrome says so of itself. On a machine with no pointing
  # device, as a runner is, Chrome says nothing hovers, and no hover: style
  # applies: Tailwind writes each inside a media query that asks for one.
  POINTER = "primaryHoverType=2,availableHoverTypes=2,primaryPointerType=4,availablePointerTypes=4"
  # How many demos a step has in the browser at once for each processor it
  # may keep busy. A demo in hand mostly waits, for a page to come to rest
  # or a transition to end, and how much differs by step: audited it keeps
  # about half a processor busy, framed at its two widths a quarter. A
  # probe waits as much, but some hold a demo to its timing, which a
  # crowded machine stretches, so fewer of them run at once.
  HANDS = { "axe" => 2, "probe" => 1.5, "saved" => 3 }.freeze
  # A page that had not loaded when the browser stopped waiting for it.
  Unloaded = Class.new(Ferrum::Error)
  # Images decoded and videos holding a frame: what "loaded" means here.
  # A video given nothing to load (no source at all, so its network state
  # is empty) is not waiting for anything: a player that holds its source
  # back until play is pressed is at rest that way.
  MEDIA_READY = <<~JS.tr("\n", " ")
    Array.from(document.images).every((image) => image.complete && image.naturalWidth > 0) &&
    Array.from(document.querySelectorAll("video")).every((video) => video.readyState >= 2 || video.networkState === 0)
  JS

  # The page's scripts have run (module scripts run before DOMContentLoaded)
  # and its load event has fired.
  LOADED = %(document.readyState === "complete")

  module_function

  # The items that carry a demo, by name.
  def names
    Dir[File.join(ITEMS, "*/demo.html.erb")].map { File.basename(File.dirname(_1)) }.sort
  end

  # How many demos +step+ has in the browser at once to keep that many
  # processors busy: every one the machine has, unless told otherwise.
  def hands(step, processors = Etc.nprocessors)
    (HANDS.fetch(step) * processors).ceil
  end

  def free_port
    TCPServer.open("127.0.0.1", 0) { _1.addr[1] }
  end

  # Builds the stylesheet and starts the pilot host; answers its address.
  # The host stops when the script exits. +threads+ is how many requests
  # it answers at once, for a script that opens several demos at a time.
  #
  # A script that runs several of the browser steps (script/prove) starts
  # the host once and names its address in PILOT_HOST: each step then
  # works on that host, which the script that started it built the
  # stylesheet for and stops.
  #
  # The host is told that no file of its own changes while it runs
  # (PILOT_STILL, config/environments/development.rb), so it draws a page
  # from the files as they were when it first read them. An address given
  # in PILOT_HOST by hand may be a host that does look for changes.
  def boot(threads: nil)
    return ENV["PILOT_HOST"] if ENV["PILOT_HOST"].to_s.match?(%r{\Ahttp://127\.0\.0\.1:\d+\z})

    # The stylesheet is built while the host starts. The host reads it
    # when a page asks for it, and no page is asked for until both are done.
    build = spawn("bin/rails", "tailwindcss:build", chdir: ROOT, out: File::NULL, err: File::NULL)
    port = free_port
    env = { "RAILS_ENV" => "development", "PILOT_STILL" => "1" }
    env["RAILS_MAX_THREADS"] = threads.to_s if threads
    server = spawn(env, "bin/rails", "server", "-p", port.to_s, "-b", "127.0.0.1",
                   "-P", "tmp/pids/pilot-#{port}.pid", chdir: ROOT, out: File::NULL, err: File::NULL)
    at_exit do
      Process.kill("TERM", server)
      Process.wait(server)
    rescue Errno::ESRCH, Errno::ECHILD
      nil
    end
    up = 60.times.any? do
      Net::HTTP.get_response(URI("http://127.0.0.1:#{port}/up")).is_a?(Net::HTTPSuccess)
    rescue SystemCallError
      sleep 0.5
      false
    end
    _, built = Process.wait2(build)
    abort "the stylesheet did not build (bin/rails tailwindcss:build)" unless built.success?
    abort "the pilot host did not start" unless up
    "http://127.0.0.1:#{port}"
  end

  # A headless Chrome that quits when the script exits.
  def browser
    browser = Ferrum::Browser.new(window_size: WINDOW, headless: true, timeout: 30, process_timeout: 30,
                                  browser_options: { "blink-settings" => POINTER })
    at_exit { browser.quit }
    browser
  end

  # A new page in the light scheme with motion reduced, and the list its
  # problems land in: an uncaught exception, a console error, a request
  # that fails. The frames a page holds report into the same list.
  # +browser+ is the browser, or one of its contexts.
  def page(browser)
    page = browser.create_page
    problems = []
    page.on("Runtime.exceptionThrown") do |params|
      problems << "uncaught exception: #{params.dig("exceptionDetails", "exception", "description").to_s.lines.first.to_s.strip}"
    end
    page.on("Runtime.consoleAPICalled") do |params|
      next unless params["type"] == "error"

      problems << "console error: #{params["args"].map { _1["value"] || _1["description"] }.join(" ")[0, 200]}"
    end
    page.command("Log.enable")
    page.on("Log.entryAdded") do |params|
      entry = params["entry"]
      next unless entry["level"] == "error"
      # Poetry's dialogs put autofocus on their first control, as the APG
      # asks. Chrome refuses autofocus inside a cross-origin frame and says
      # so here; the framed demo is sound, so the message is not a problem.
      next if entry["text"].to_s.start_with?("Blocked autofocusing")
      # The same refusal for focus a script moves (a dialog that opens with
      # the page and takes focus): Chrome 158 says so as a violation of the
      # focus-without-user-activation policy. A person who clicks in the
      # frame has activated it, and focus moves from then on.
      next if entry["text"].to_s.include?("focus-without-user-activation is not allowed")

      problems << "#{entry["text"][0, 160]} #{entry["url"]}".strip
    end
    page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                          { name: "prefers-reduced-motion", value: "reduce" } ])
    [ page, problems ]
  end

  # Opens a page and waits until it is there. With several pages loading,
  # the browser can say it went before the page has begun to arrive, and
  # it waits only so long for a slow one and then goes on without a word.
  # A page that never arrives raises Unloaded.
  def visit(page, url)
    page.go_to(url)
    state = nil
    (page.timeout * 4).times do
      state = begin
        page.evaluate("location.href === #{url.to_json} && document.readyState")
      rescue Ferrum::NoExecutionContextError
        nil # the page is on its way in
      end
      break if state == "complete"

      sleep 0.25
    end
    return if %w[interactive complete].include?(state)

    raise Unloaded, "#{url.sub(%r{\Ahttp://[^/]+}, "")} had not loaded after #{page.timeout} s"
  end

  # Runs the block over +items+, +jobs+ of them at a time, and answers
  # what it returned for each, in the items' order. The block is given
  # the item and which of the hands holds it (0, 1, ...), so each hand
  # can keep to a browser context of its own.
  def map(items, jobs:)
    queue = Queue.new
    items.each_with_index { |item, index| queue << [ item, index ] }
    queue.close
    results = Array.new(items.size)
    workers = Array.new([ jobs, items.size ].min) do |hand|
      Thread.new do
        while (job = queue.pop)
          results[job.last] = yield job.first, hand
        end
      end
    end
    workers.each(&:join)
    results
  end

  # Waits until the page is quiet: the network idle, every image and video
  # of +document+ (the page, or a frame it holds) loaded, then a moment
  # for a module's mount, a font's swap, a video's loading mark.
  #
  # It first waits for the load event (up to 60 s): a visit can return
  # while the page is still "interactive", before its module scripts have
  # run, and a controller that writes accessibility state on connect would
  # then be audited before it ran. A page that never completes is waited
  # for and let through, as before.
  def settle(page, problems, document: page)
    120.times.any? { document.evaluate(LOADED) || (sleep(0.5) && false) }
    begin
      page.network.wait_for_idle(timeout: 20)
    rescue Ferrum::TimeoutError
      problems << "the network never went idle"
    end
    ready = 40.times.any? { document.evaluate(MEDIA_READY) || (sleep(0.5) && false) }
    problems << "an image or a video never loaded" unless ready
    sleep 1.5
  end
end
