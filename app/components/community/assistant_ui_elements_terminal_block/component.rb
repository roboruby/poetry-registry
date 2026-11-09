# frozen_string_literal: true

module Community
  module AssistantUiElementsTerminalBlock
    # Command output that streams in line by line and ends with an exit
    # status: the command (after its working directory), a spinner while it
    # runs, then a check or an X with the exit code, the run time and a copy
    # button; below, the revealed lines with their ANSI colours, bold and
    # dim, stderr in the destructive colour, a pulsing cursor while running,
    # and a Show all / Show less toggle once a long run is done. Paper is the
    # light surface, ink the dark one.
    #
    # The server renders every revealed line (the first visible_count of
    # lines then stderr); past max_collapsed_lines they render hidden, and
    # the controller shows them in the browser. Copy writes every output
    # line, escapes removed, to the clipboard. Stream more output by
    # re-rendering the block (give it an id:) with a larger visible_count
    # and the new lines, and done: true with exit_code: at the end.
    #
    # Adapted from @assistant-ui/elements-terminal-block (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces (PAPER, GHOST_BUTTON, MONO)
    # and assistant-ui-elements-range (clamp, take); the ANSI parser is
    # Community::AssistantUiElementsTerminalBlock::Ansi.
    #
    # @example A finished run
    #   <%= assistant_ui_elements_terminal_block(id: dom_id(run), command: "bin/rails test", cwd: "~/shop",
    #         lines: run.lines, visible_count: run.lines.size, done: true, exit_code: 0, duration_ms: 3210) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_terminal_block

      CONTROLLER = :"community--assistant-ui-elements-terminal-block"
      VARIANTS = %i[paper ink].freeze
      RANGE = Community::AssistantUiElementsRangeHelper
      SLOT = "assistant-ui-elements-terminal-block"

      AGENT_RULES = [
        "lines: and stderr: are arrays of strings that may carry ANSI escapes; visible_count: reveals that many of lines then stderr.",
        "done: false shows the spinner and cursor; done: true shows exit_code: (default 0; non-zero is failed), duration_ms: and copy.",
        "max_collapsed_lines: (with done: true) hides the lines past it behind Show all; the toggle is browser state.",
        "Re-render the block with the same id: (Turbo Stream replace or morph) to stream more lines."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :lines, from: :copy_lines
            value :more_label, from: :more_label
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :command, :string, required: true, doc: "The command line."
      option :lines, ActiveModel::Type::Value.new, default: [], doc: "Stdout lines (strings, ANSI escapes allowed)."
      option :visible_count, ActiveModel::Type::Value.new, doc: "How many output lines (stdout then stderr) are revealed so far."
      option :done, :boolean, default: false, doc: "The command has finished."
      option :exit_code, :integer, doc: "The exit status once done (nil reads as 0); non-zero marks the run failed."
      option :stderr, ActiveModel::Type::Value.new, default: [], doc: "Stderr lines, shown after stdout in the destructive colour."
      option :cwd, :string, doc: "The working directory, shown as \"cwd $ \" before the command."
      option :duration_ms, ActiveModel::Type::Value.new, doc: "The run time in milliseconds, shown once done."
      option :truncated, :boolean, default: false, doc: "Adds an \"output truncated\" note under the lines."
      option :max_collapsed_lines, ActiveModel::Type::Value.new, doc: "Once done, lines past this many hide behind Show all."
      option :id, :string, doc: "The root's DOM id; the output takes <id>_output and each line <id>_line_<n>."
      style :variant, default: :paper, variants: VARIANTS, doc: "paper (light surface) or ink (dark surface)."

      part SLOT, "The block",
           states: { "data-state" => { condition: "the run", values: %w[running failed done] },
                     "data-variant" => { condition: "the surface", values: %w[paper ink] },
                     "data-copied" => "set to true while the copied check shows" }
      part "#{SLOT}-command", "The command line"
      part "#{SLOT}-cwd", "The working directory and prompt"
      part "#{SLOT}-status", "Exit icon, code, duration and copy, once done"
      part "#{SLOT}-exit", "The exit code"
      part "#{SLOT}-duration", "The run time"
      part "#{SLOT}-copy", "The copy button"
      part "#{SLOT}-spinner", "The spinner while running"
      part "#{SLOT}-output", "The revealed lines"
      part "#{SLOT}-line", "One output line (data-stream stdout or stderr)"
      part "#{SLOT}-toggle", "Show all / Show less (aria-expanded)"
      part "#{SLOT}-truncated", "The output truncated note"
      part "#{SLOT}-cursor", "The pulsing cursor while running"

      def root_attributes
        own = { "data-state" => run_state, "data-variant" => variant_name }
        own["id"] = id if id.present?
        super(own)
      end

      private

      def variant_name = VARIANTS.map(&:to_s).include?(variant.to_s) ? variant.to_s : "paper"

      def ink? = variant_name == "ink"

      # A class per variant: css(:command) is command_paper or command_ink.
      def vcss(element) = css(:"#{element}_#{variant_name}")

      def code = exit_code || 0

      def failed? = done && code != 0

      def run_state = !done ? "running" : (failed? ? "failed" : "done")

      def output = @output ||= Array(lines).map { [ _1.to_s, false ] } + Array(stderr).map { [ _1.to_s, true ] }

      def revealed = @revealed ||= RANGE.take(output, visible_count)

      def collapsed_count
        RANGE.clamp(max_collapsed_lines.nil? ? revealed.length : max_collapsed_lines, 0, revealed.length).floor
      end

      def can_collapse? = done && !max_collapsed_lines.nil? && revealed.length > collapsed_count

      def hidden_line?(index) = can_collapse? && index >= collapsed_count

      def copy? = done && output.any?

      def copy_lines = output.map { |line, _| Ansi.plain_text(line) }

      def segments(line) = Ansi.parse(line)

      def duration_text = Ansi.format_duration(duration_ms)

      def more_label = "Show all #{revealed.length} lines"

      def output_id = @output_id ||= id.present? ? "#{id}_output" : poetry_instance_id("#{SLOT}-output")

      def line_id(index) = id.present? ? "#{id}_line_#{index}" : nil

      def line_class(index, stderr)
        return css(:line_stderr) if stderr
        return vcss(:line_last) if index == revealed.length - 1

        css(:line)
      end

      def segment_class(segment, stderr)
        class_names(
          (css(:"ansi_#{variant_name}_#{segment.color}") if !stderr && segment.color),
          (css(:bold) if segment.bold),
          (css(:dim) if segment.dim)
        )
      end

      def target_data(name, **more)
        { "#{CONTROLLER.to_s.tr("-", "_")}_target": name }.merge(more)
      end

      def slot(suffix) = "#{SLOT}-#{suffix}"

      def icon(name, element, suffix = nil)
        attrs = { name: name, class: css(element), "aria-hidden": "true" }
        attrs[:data] = { slot: slot(suffix) } if suffix
        render(Poetry::Ui::Icon::Component.new(**attrs))
      end
    end
  end
end
