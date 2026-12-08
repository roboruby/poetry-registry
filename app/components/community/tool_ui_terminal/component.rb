# frozen_string_literal: true

module Community
  module ToolUiTerminal
    # The result of a shell command a tool ran, in a card: a header with
    # the working directory and the command, the run's length, its exit
    # code (red when it failed) and a copy button, then stdout and stderr
    # in monospace with their ANSI colours rendered on the server. Past
    # max_collapsed_lines: the output opens collapsed to 200px under a fade
    # with a "Show all N lines" toggle. With no output it says so.
    #
    # Adapted from tool-ui's terminal (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A command an assistant ran
    #   <%= tool_ui_terminal(command: run.command, cwd: "~/app", stdout: run.stdout, stderr: run.stderr,
    #                        exit_code: run.status, duration_ms: run.duration_ms, max_collapsed_lines: 12) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_terminal

      # SGR colour numbers 30-37 / 90-97 (and 40-47 / 100-107 for backgrounds).
      ANSI_COLORS = %w[black red green yellow blue magenta cyan white].freeze
      ANSI_SGR = /\e\[([\d;]*)m/
      ANSI_OTHER = /\e\[[\d;?]*[A-Za-ln-z]|\e\][^\a\e]*(?:\a|\e\\)/
      # SGR numbers that switch a style on, and those that switch styles off.
      SGR_ON = { 1 => :bold, 2 => :dim, 3 => :italic, 4 => :underline, 7 => :inverse, 8 => :hidden,
                 9 => :strikethrough }.freeze
      SGR_OFF = { 21 => %i[bold], 22 => %i[bold dim], 23 => %i[italic], 24 => %i[underline], 27 => %i[inverse],
                  28 => %i[hidden], 29 => %i[strikethrough] }.freeze
      # The 256-colour palette's cube levels.
      CUBE_LEVELS = [ 0, 95, 135, 175, 215, 255 ].freeze

      AGENT_RULES = [
        "command: is what ran and exit_code: its status (0 succeeded); stdout: and stderr: may carry ANSI colour codes.",
        "max_collapsed_lines: opens longer output collapsed with a Show all toggle; truncated: true says the output was cut."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-terminal" do
            register
            value :copy_label, from: :copy_label
            value :copied_label, from: :copied_label
          end
        end
        on :copy do
          controller :"community--tool-ui-terminal" do
            target :copy
            action :copy, on: :click
          end
        end
        on :stdout do
          controller(:"community--tool-ui-terminal") { target :stdout }
        end
        on :stderr do
          controller(:"community--tool-ui-terminal") { target :stderr }
        end
        on :toggle do
          controller :"community--tool-ui-terminal" do
            target :toggle
            action :toggle, on: :click
          end
        end
      end

      option :command, :string, required: true, doc: "The command that ran."
      option :exit_code, :integer, required: true, doc: "Its exit status; anything but 0 shows red."
      option :stdout, :string, doc: "Standard output; ANSI colour codes render."
      option :stderr, :string, doc: "Standard error, shown in red below stdout; ANSI colour codes render."
      option :duration_ms, :integer, doc: "How long it ran, in milliseconds."
      option :cwd, :string, doc: "The working directory, shown before the command."
      option :truncated, :boolean, default: false, doc: "Notes under the output that it was cut short."
      option :max_collapsed_lines, :integer, doc: "Past this many lines the output opens collapsed with a Show all toggle."
      option :expanded, :boolean, default: false, doc: "Opens collapsible output already expanded."

      validates :exit_code, numericality: { greater_than_or_equal_to: 0 }

      part "tool-ui-terminal", "The root; data-collapsed is true or false when the output can collapse, data-copied true for two seconds after a copy"
      part "tool-ui-terminal-header", "The directory, command, length, exit code and copy button"
      part "tool-ui-terminal-exit-code", "The exit code; data-failed when it is not 0"
      part "tool-ui-terminal-copy", "The copy button"
      part "tool-ui-terminal-output", "stdout, stderr and the truncation note"
      part "tool-ui-terminal-toggle", "Show all N lines / Collapse, below the output"
      part "tool-ui-terminal-empty", "No output"

      def root_attributes
        collapsed = (expanded ? "false" : "true") if collapsible?
        super("data-collapsed" => collapsed, "data-copied" => "false")
      end

      private

      def output? = stdout.present? || stderr.present?

      def full_output = [ stdout, stderr ].select(&:present?).join("\n")

      def line_count
        text = full_output.sub(/\n+\z/, "")
        text.empty? ? 0 : text.split("\n", -1).length
      end

      def collapsible? = max_collapsed_lines.to_i.positive? && line_count > max_collapsed_lines

      def failed? = exit_code.to_i != 0

      def formatted_duration
        return if duration_ms.nil?
        return "#{duration_ms.round}ms" if duration_ms < 1000

        # As the original's toFixed(1): the seconds' exact value, a tie
        # rounding up (3450 is 3.5s, 2050 is 2.0s); Ruby's format rounds a
        # tie to even and its round works on the shown digits.
        tenths = ((duration_ms / 1000.0).to_r * 10).round(half: :up)
        format("%.1fs", tenths / 10r)
      end

      def copy_label = t("community.tool_ui_terminal.copy", default: "Copy output")
      def copied_label = t("community.tool_ui_terminal.copied", default: "Copied")
      def empty_label = t("community.tool_ui_terminal.no_output", default: "No output to copy")

      def copy_attributes
        { variant: :ghost, size: :"icon-sm", label: output? ? copy_label : empty_label, disabled: !output?,
          class: css(:copy), "data-slot" => "tool-ui-terminal-copy" }.merge(stimulus_attributes_for(:copy))
      end

      def toggle_attributes
        { variant: :ghost, class: css(:toggle), "data-slot" => "tool-ui-terminal-toggle",
          "aria-expanded" => expanded.to_s }.merge(stimulus_attributes_for(:toggle))
      end

      # The text with its SGR codes turned into spans: the 16 colours, the
      # 256-colour palette and truecolour as foreground and background,
      # bold, dim, italic, underline, strikethrough, hidden and inverse.
      # Other escape sequences (cursor moves, titles) drop.
      def ansi(text)
        state = {}
        parts = text.to_s.gsub(ANSI_OTHER, "").split(ANSI_SGR, -1)
        nodes = parts.each_with_index.filter_map do |part, index|
          if index.odd?
            state = apply_sgr(state, part)
            nil
          elsif !part.empty?
            attributes = ansi_attributes(state)
            attributes.empty? ? part : content_tag(:span, part, **attributes)
          end
        end
        safe_join(nodes)
      end

      def apply_sgr(state, params)
        codes = params.split(";")
        codes = [ "0" ] if codes.empty?
        state = state.dup
        until codes.empty?
          code = codes.shift.to_i
          case code
          when 0 then state = {}
          when *SGR_ON.keys then state[SGR_ON[code]] = true
          when *SGR_OFF.keys then SGR_OFF[code].each { |key| state.delete(key) }
          when 30..37 then state[:fg] = ANSI_COLORS[code - 30]
          when 90..97 then state[:fg] = "bright-#{ANSI_COLORS[code - 90]}"
          when 39 then state.delete(:fg)
          when 40..47 then state[:bg] = ANSI_COLORS[code - 40]
          when 100..107 then state[:bg] = "bright-#{ANSI_COLORS[code - 100]}"
          when 49 then state.delete(:bg)
          when 38, 48
            color = extended_color(codes)
            state[code == 38 ? :fg : :bg] = color if color
          end
        end
        state
      end

      # 38;5;n and 48;5;n name one of 256 colours: the 16 above, a 6x6x6
      # cube, then 24 greys. 38;2;r;g;b and 48;2;r;g;b give the colour
      # itself. Either answers a name for the 16 or [r, g, b].
      def extended_color(codes)
        case codes.shift
        when "5"
          index = codes.shift
          palette_color(index.to_i) if index&.match?(/\A\d+\z/) && index.to_i <= 255
        when "2"
          rgb = codes.shift(3).map(&:to_i)
          rgb if rgb.length == 3 && rgb.all? { |value| value.between?(0, 255) }
        end
      end

      def palette_color(index)
        return "#{'bright-' if index > 7}#{ANSI_COLORS[index % 8]}" if index < 16
        return Array.new(3, 8 + ((index - 232) * 10)) if index >= 232

        cube = index - 16
        [ cube / 36, (cube / 6) % 6, cube % 6 ].map { |level| CUBE_LEVELS[level] }
      end

      # Inverse swaps the two colours, an unset foreground counting as
      # white and an unset background as black. A named colour is a
      # class; an exact one is an inline style, as the original writes
      # every colour.
      def ansi_attributes(state)
        fg, bg = state.values_at(:fg, :bg)
        fg, bg = (bg || "black"), (fg || "white") if state[:inverse]
        prefix = "community-tool-ui-terminal-ansi"
        classes = []
        styles = []
        classes << "#{prefix}-#{fg}" if fg.is_a?(String)
        classes << "#{prefix}-bg-#{bg}" if bg.is_a?(String)
        styles << "color: rgb(#{fg.join(' ')})" if fg.is_a?(Array)
        styles << "background-color: rgb(#{bg.join(' ')})" if bg.is_a?(Array)
        %i[bold dim italic underline strikethrough hidden].each { |key| classes << "#{prefix}-#{key}" if state[key] }
        { class: classes.join(" ").presence, style: styles.join("; ").presence }.compact
      end
    end
  end
end
