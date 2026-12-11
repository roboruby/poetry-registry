# frozen_string_literal: true

module Community
  module CultUiTerminalAnimation
    # A terminal window that plays a scenario per tab: the command is typed
    # out after a $ under a blinking block, then each line of its output
    # shows after its own delay, then a trailing $ prompt. The tabs sit
    # under the output; choosing one plays its scenario. The server renders
    # every tab finished (the command, every line, and the prompt unless
    # hide_cursor_on_complete:), so the page reads whole without
    # JavaScript; the controller replays the chosen tab when it connects,
    # when the tab changes and on a --refresh command, which goes back to
    # default_tab:. The window slides up from 16rem lower when it first
    # comes into view. Reduced motion shows each tab finished at once and
    # the window in place.
    #
    # The tabs are Poetry's Tabs, restyled under the root's class: the
    # arrow keys, Home and End move along them. A line's colour is any CSS
    # colour, written into a style block that carries the page's Content
    # Security Policy nonce; a line without one is muted.
    #
    # Adapted from cult-ui's terminal-animation (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original is a kit of parts a page composes; this one is the kit as
    # its demo composes it, and it types one character every 42 ms where
    # the original waits 25 to 60 ms at random.
    #
    # @example Two scenarios on a dark window
    #   <%= cult_ui_terminal_animation(always_dark: true, tabs: [
    #         { label: "install", command: "bundle install",
    #           lines: [ { text: "Bundle complete!", color: "#22ff73", delay: 400 } ] },
    #         { label: "test", command: "bin/rails test",
    #           lines: [ { text: "12 runs, 40 assertions, 0 failures", delay: 300 } ] }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_terminal_animation

      # A line's delay before it shows when it names none (ms), as the original's.
      LINE_DELAY = 100
      # What a line's colour may be written with: names, hex, functions
      # (rgb(), oklch(), var()), numbers, percentages and spaces.
      SAFE_COLOR = %r{\A[A-Za-z0-9#%.,()/\s+-]+\z}
      UNSAFE_COLOR = /url|expression|import/i

      # The original's default scenarios: a project scaffolded, served,
      # linted, formatted, tested and built. Its Tailwind colour classes are
      # the colours they name.
      DEFAULT_TABS = [
        { label: "new", command: "vite new my-app", lines: [
          { text: "", delay: 80 },
          { text: "  Scaffolding project in ./my-app...", color: "#b39aff", delay: 400 },
          { text: "", delay: 80 },
          { text: "  Select a framework:", color: "oklch(70.8% 0 0)", delay: 200 },
          { text: "    Vanilla", color: "oklch(55.6% 0 0)", delay: 80 },
          { text: "    Vue", color: "oklch(55.6% 0 0)", delay: 80 },
          { text: "  > React", color: "#32f3e9", delay: 80 },
          { text: "    Preact", color: "oklch(55.6% 0 0)", delay: 80 },
          { text: "    Svelte", color: "oklch(55.6% 0 0)", delay: 80 },
          { text: "", delay: 200 },
          { text: "  Select a variant:", color: "oklch(70.8% 0 0)", delay: 200 },
          { text: "  > TypeScript", color: "#32f3e9", delay: 80 },
          { text: "", delay: 200 },
          { text: "  Done. Now run:", color: "oklch(70.8% 0 0)", delay: 300 },
          { text: "", delay: 50 },
          { text: "    cd my-app", color: "oklch(87% 0 0)", delay: 100 },
          { text: "    vite dev", color: "oklch(87% 0 0)", delay: 100 }
        ] },
        { label: "dev", command: "vite dev", lines: [
          { text: "", delay: 80 },
          { text: "  VITE v6.3.0  ready in 124 ms", color: "#b39aff", delay: 400 },
          { text: "", delay: 80 },
          { text: "  >  Local:   http://localhost:5173/", color: "#32f3e9", delay: 200 },
          { text: "  >  Network: http://192.168.1.42:5173/", color: "oklch(55.6% 0 0)", delay: 100 },
          { text: "  >  press h + enter to show help", color: "oklch(43.9% 0 0)", delay: 100 },
          { text: "", delay: 300 },
          { text: "  hmr update /src/App.tsx 2ms", color: "oklch(55.6% 0 0)", delay: 600 },
          { text: "  hmr update /src/App.tsx 1ms", color: "oklch(55.6% 0 0)", delay: 400 }
        ] },
        { label: "lint", command: "vite lint ./src", lines: [
          { text: "", delay: 80 },
          { text: "  Checked 42 files in 8ms", color: "oklch(70.8% 0 0)", delay: 300 },
          { text: "", delay: 80 },
          { text: "  src/App.tsx:14:5", color: "oklch(55.6% 0 0)", delay: 150 },
          { text: "    warning  Unexpected console statement       no-console", color: "oklch(85.2% 0.199 91.936)", delay: 100 },
          { text: "", delay: 80 },
          { text: "  src/utils.ts:31:1", color: "oklch(55.6% 0 0)", delay: 150 },
          { text: "    warning  Missing return type on function    return-type", color: "oklch(85.2% 0.199 91.936)", delay: 100 },
          { text: "", delay: 80 },
          { text: "  src/api/client.ts:7:10", color: "oklch(55.6% 0 0)", delay: 150 },
          { text: "    error    Unused variable 'baseUrl'          no-unused", color: "oklch(70.4% 0.191 22.216)", delay: 100 },
          { text: "", delay: 80 },
          { text: "  3 problems (1 error, 2 warnings)  [8ms]", color: "oklch(87% 0 0)", delay: 300 }
        ] },
        { label: "fmt", command: "vite fmt ./src", lines: [
          { text: "", delay: 80 },
          { text: "  Checked 42 files in 4ms", color: "oklch(70.8% 0 0)", delay: 200 },
          { text: "", delay: 80 },
          { text: "  Fixed  src/App.tsx", color: "#22ff73", delay: 150 },
          { text: "  Fixed  src/components/Header.tsx", color: "#22ff73", delay: 100 },
          { text: "  Fixed  src/utils/format.ts", color: "#22ff73", delay: 100 },
          { text: "", delay: 80 },
          { text: "  3 files formatted", color: "oklch(87% 0 0)", delay: 200 },
          { text: "  39 files unchanged", color: "oklch(55.6% 0 0)", delay: 100 },
          { text: "", delay: 80 },
          { text: "  Done in 4ms", color: "oklch(70.8% 0 0)", delay: 200 }
        ] },
        { label: "test", command: "vite test", lines: [
          { text: "", delay: 80 },
          { text: "  RUN  v6.3.0", color: "#b39aff", delay: 300 },
          { text: "", delay: 80 },
          { text: "  src/utils.test.ts", color: "oklch(70.8% 0 0)", delay: 200 },
          { text: "    ✓ formats currency correctly", color: "#22ff73", delay: 150 },
          { text: "    ✓ parses date strings", color: "#22ff73", delay: 100 },
          { text: "    ✓ handles edge cases", color: "#22ff73", delay: 100 },
          { text: "  src/App.test.tsx", color: "oklch(70.8% 0 0)", delay: 200 },
          { text: "    ✓ renders heading", color: "#22ff73", delay: 100 },
          { text: "    ✓ handles click events", color: "#22ff73", delay: 100 },
          { text: "", delay: 80 },
          { text: "  Tests  5 passed (5)", color: "#22ff73", delay: 200 },
          { text: "  Time   38ms", color: "oklch(55.6% 0 0)", delay: 100 }
        ] },
        { label: "build", command: "vite build", lines: [
          { text: "", delay: 80 },
          { text: "  vite v6.3.0 building for production...", color: "#b39aff", delay: 400 },
          { text: "", delay: 80 },
          { text: "  transforming...", color: "oklch(55.6% 0 0)", delay: 300 },
          { text: "  ✓ 42 modules transformed.", color: "#22ff73", delay: 300 },
          { text: "", delay: 80 },
          { text: "  rendering chunks...", color: "oklch(55.6% 0 0)", delay: 200 },
          { text: "  computing gzip size...", color: "oklch(55.6% 0 0)", delay: 200 },
          { text: "", delay: 80 },
          { text: "  dist/index.html                 0.46 kB  |  gzip:  0.30 kB", color: "oklch(70.8% 0 0)", delay: 100 },
          { text: "  dist/assets/index-Dk2a9f.css    1.28 kB  |  gzip:  0.65 kB", color: "oklch(70.8% 0 0)", delay: 80 },
          { text: "  dist/assets/index-Ba3x7q.js   143.36 kB  |  gzip: 46.12 kB", color: "oklch(70.8% 0 0)", delay: 80 },
          { text: "", delay: 80 },
          { text: "  ✓ built in 218ms", color: "#22ff73", delay: 300 }
        ] }
      ].map(&:freeze).freeze

      # One scenario: its tab's label, the command typed and the lines it prints.
      Tab = Data.define(:label, :command, :lines)
      # One line of output: its words, its CSS colour (nil for muted) and its delay in ms.
      Line = Data.define(:text, :color, :delay)

      AGENT_RULES = [
        "tabs: is one { label:, command:, lines: } per tab; each line is { text:, color:, delay: }, text may be " \
        "empty for a blank line, color: is a CSS colour (\"#22ff73\", \"oklch(70.8% 0 0)\", \"var(--chart-2)\"), " \
        "never a class, and delay: is the ms before the line shows (100 when omitted).",
        "default_tab: is the index of the tab shown at load and after a --refresh command (a button with " \
        "commandfor: the root's id and command: \"--refresh\").",
        "always_dark: true keeps the window dark in the light scheme; the block is laid over the window's backdrop " \
        "(a Refresh button at absolute top-4 left-4 z-20)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-terminal-animation" do
            register
            value :hide_cursor, from: :hide_cursor_on_complete
            value :default_tab, from: :default_tab_value
            action :change, on: "poetry:tabs:change"
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on(:window) { controller(:"community--cult-ui-terminal-animation") { target :window } }
      end

      option :tabs, ActiveModel::Type::Value.new, default: DEFAULT_TABS,
                                                  doc: "The scenarios, one per tab: { label:, command:, lines: [ { text:, color:, " \
                                                       "delay: } ] }; the original's six vite scenarios when omitted."
      option :default_tab, :integer, default: 0, doc: "The index of the tab shown at load and after --refresh."
      option :label, :string, doc: "The tab list's accessible name; \"Terminal commands\" when blank."
      option :hide_cursor_on_complete, :boolean, default: true,
                                                 doc: "Hide the trailing $ prompt 600 ms after the last line; false keeps it, " \
                                                      "its block blinking."
      option :animate_on_visible, :boolean, default: true,
                                            doc: "Slide the window up from 16rem lower when it first comes into view."
      option :background_image, :string, doc: "The address of a picture laid over the backdrop, covering it."
      option :gradient, :boolean, default: true,
                                  doc: "The violet to indigo gradient over the backdrop when no background_image: is given."
      style :always_dark, variants: :boolean, default: false,
                          doc: "Keep the terminal dark in the light scheme: the root carries the dark class."

      validates :default_tab, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

      part "cult-ui-terminal-animation", "The backdrop: a clipped box the width of its container, centring the window",
           vars: {
             "--cult-ui-terminal-animation-from" => "the gradient's first colour (violet 600 at 40%)",
             "--cult-ui-terminal-animation-via" => "its middle colour (fuchsia 600 at 30%)",
             "--cult-ui-terminal-animation-to" => "its last colour (indigo 950)"
           }
      part "cult-ui-terminal-animation-image", "The background_image: picture, covering the backdrop"
      part "cult-ui-terminal-animation-gradient", "The gradient over the backdrop when there is no picture"
      part "cult-ui-terminal-animation-container", "The column that holds the window, 43rem at most"
      part "cult-ui-terminal-animation-window", "The window: a card with an outline, its top corners rounded",
           states: { "data-cult-ui-terminal-animation-rise" => "present when it slides into view; lowered while it waits " \
                                                              "off screen" }
      part "cult-ui-terminal-animation-content", "One tab's terminal, inside its tab panel"
      part "cult-ui-terminal-animation-command-line", "The $ and the command"
      part "cult-ui-terminal-animation-sign", "The $ before the command"
      part "cult-ui-terminal-animation-command", "The command: its words for screen readers, the typed copy and the cursor"
      part "cult-ui-terminal-animation-reader", "The whole command, visually hidden"
      part "cult-ui-terminal-animation-typed", "The command as typed so far, aria-hidden"
      part "cult-ui-terminal-animation-cursor", "The blinking block, after the command while it is typed and in the prompt"
      part "cult-ui-terminal-animation-output", "The output, a polite log; hidden while the command is typed"
      part "cult-ui-terminal-animation-line", "One line of output, hidden until its delay has passed",
           states: { "data-cult-ui-terminal-animation-delay" => "the ms before the line shows" }
      part "cult-ui-terminal-animation-line-text", "The line's words in its colour",
           states: { "data-cult-ui-terminal-animation-color" => "the line's colour, by its place in the style block" }
      part "cult-ui-terminal-animation-prompt", "The $ and the blinking block after the last line"
      part "cult-ui-terminal-animation-prompt-sign", "The prompt's $"

      # Raises for scenarios the window could not play.
      # @api private
      def before_render
        raise ArgumentError, "cult_ui_terminal_animation needs at least one tab" if terminal_tabs.empty?
        return if default_tab < terminal_tabs.size

        raise ArgumentError, "default_tab: #{default_tab} is past the last of #{terminal_tabs.size} tabs"
      end

      # The scenarios, read from tabs:.
      #
      # @return [Array<Tab>]
      def terminal_tabs
        @terminal_tabs ||= Array(tabs).map do |tab|
          tab = tab.to_h.symbolize_keys
          lines = Array(tab[:lines]).map do |line|
            line = line.to_h.symbolize_keys
            Line.new(text: line[:text].to_s, color: safe_color(line[:color]), delay: delay_of(line[:delay]))
          end
          Tab.new(label: tab[:label].to_s, command: tab[:command].to_s, lines: lines)
        end
      end

      # The block that colours the lines: one rule per colour, scoped to this
      # terminal, carrying the page's nonce. Nothing when no line has a colour.
      #
      # @return [ActiveSupport::SafeBuffer, nil]
      def palette_style
        return if palette.empty?

        scope = %([data-cult-ui-terminal-animation-palette="#{palette_id}"])
        sheet = palette.each_with_index.map do |color, index|
          %(#{scope} [data-cult-ui-terminal-animation-color="#{index}"] { color: #{color}; })
        end
        element_tag(:style, sheet.join("\n").html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- colours checked by safe_color, the rest numbers and an id of word characters
      end

      # The root: the palette it scopes.
      def root_attributes
        super(palette.empty? ? {} : { "data-cult-ui-terminal-animation-palette" => palette_id })
      end

      # The window: the rise when it slides into view.
      # @api private
      def window_attributes
        element_attributes(:window, animate_on_visible ? { "data-cult-ui-terminal-animation-rise" => "" } : {})
      end

      # The $ and the command: its words for screen readers, the copy the
      # controller types and the cursor it shows while typing, joined with
      # no space between them.
      # @api private
      def command_line(tab)
        command = element_tag(:div, safe_join([
          element_tag(:span, tab.command, **element_attributes(:reader)),
          element_tag(:span, tab.command, **element_attributes(:typed, { "aria-hidden" => "true" })),
          cursor(hidden: true)
        ]), **element_attributes(:command))
        element_tag(:div, safe_join([ element_tag(:span, "$", **element_attributes(:sign)), command ]),
                    **element_attributes(:command_line))
      end

      # One line of output: its words in its colour (a no-break space for a blank line).
      # @api private
      def output_line(line)
        attrs = line.color ? { "data-cult-ui-terminal-animation-color" => palette.index(line.color).to_s } : {}
        text = element_tag(:span, line.text.presence || " ", **element_attributes(:line_text, attrs))
        element_tag(:div, text, **element_attributes(:line, { "data-cult-ui-terminal-animation-delay" => line.delay.to_s }))
      end

      # The trailing prompt: shown at rest unless the cursor hides on completion.
      # @api private
      def prompt
        element_tag(:div, safe_join([ element_tag(:span, "$", **element_attributes(:prompt_sign)), cursor(hidden: false) ]),
                    **element_attributes(:prompt, hide_cursor_on_complete ? { "hidden" => true } : {}))
      end

      # The tab list's name: label:, or the original's words.
      # @api private
      def tab_list_label
        label.presence || t("community.cult_ui_terminal_animation.label", default: "Terminal commands")
      end

      private

      def cursor(hidden:)
        element_tag(:span, "", **element_attributes(:cursor, { "aria-hidden" => "true", "hidden" => hidden }.compact_blank))
      end

      # Every colour the lines name, once each, in order.
      def palette
        @palette ||= terminal_tabs.flat_map(&:lines).filter_map(&:color).uniq
      end

      def palette_id
        @palette_id ||= poetry_instance_id("cult-ui-terminal-animation").to_s.gsub(/[^\w-]/, "-")
      end

      def default_tab_value = default_tab.to_s

      def delay_of(delay)
        return LINE_DELAY if delay.nil?

        number = Integer(delay, exception: false)
        raise ArgumentError, "a line's delay: is a whole number of ms, not #{delay.inspect}" if number.nil? || number.negative?

        number
      end

      def safe_color(color)
        return if color.blank?

        text = color.to_s.strip
        return text if text.match?(SAFE_COLOR) && !text.match?(UNSAFE_COLOR)

        raise ArgumentError, "a line's color: is a CSS colour (\"#22ff73\", \"oklch(70.8% 0 0)\"), not #{text.inspect}"
      end

      # The nonce of the page's Content Security Policy: nil where the app
      # sets none, and where the render has no request or session to keep
      # one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
