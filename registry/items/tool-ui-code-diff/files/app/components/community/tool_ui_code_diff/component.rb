# frozen_string_literal: true

module Community
  module ToolUiCodeDiff
    # A code change in a bordered card: the language and file name with
    # the added and removed line counts and a copy button in the header,
    # then the diff, unified or side by side, with line numbers and the
    # unchanged stretches between hunks folded into "N unmodified lines",
    # which unfold from two files (a patch does not hold their lines).
    # Where a removed line and an added one pair up, the words that differ
    # are marked in both.
    # It takes two files (old_code:, new_code:) or a unified patch
    # (patch:), and works the diff out on the server. With
    # max_collapsed_lines: a longer diff opens clipped to 200px under a
    # "Show full diff" toggle.
    #
    # Adapted from tool-ui's code-diff (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Two versions of a file
    #   <%= tool_ui_code_diff(old_code: before, new_code: after, language: "ruby", filename: "app/models/user.rb") %>
    # @example A patch, side by side
    #   <%= tool_ui_code_diff(patch: result.diff, language: "typescript", diff_style: :split, max_collapsed_lines: 20) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_code_diff

      LANGUAGE_NAMES = {
        "typescript" => "TypeScript", "javascript" => "JavaScript", "python" => "Python", "tsx" => "TSX",
        "jsx" => "JSX", "json" => "JSON", "bash" => "Bash", "shell" => "Shell", "css" => "CSS", "html" => "HTML",
        "markdown" => "Markdown", "sql" => "SQL", "yaml" => "YAML", "go" => "Go", "rust" => "Rust",
        "text" => "Plain Text"
      }.freeze
      LINE_NUMBERS = %i[visible hidden].freeze
      DIFF_STYLES = %i[unified split].freeze
      # A fold longer than this unfolds a hundred lines a press from either
      # end, or all at once, as the original's does.
      EXPANSION_LINES = 100

      AGENT_RULES = [
        "Pass either patch: (a unified diff) or old_code:/new_code:, never both.",
        "max_collapsed_lines: clips a longer diff under a Show full diff toggle; expanded: true opens it."
      ].freeze

      use_stimulus do
        on :root do
          controller :clipboard_text do
            register
            value :text, from: :copyable_code
            value :message, from: :copied_message
          end
          controller :"community--tool-ui-code-diff", if: :interactive? do
            register
            value :expanded
          end
        end
        on :copy_button do
          controller(:clipboard_text) { action :copy, on: :click }
        end
        on :expand do
          controller :"community--tool-ui-code-diff" do
            action :expand, on: :click
          end
        end
        on :toggle do
          controller :"community--tool-ui-code-diff" do
            target :toggle
            action :toggle, on: :click
          end
        end
      end

      option :old_code, :string, doc: "The file before the change."
      option :new_code, :string, doc: "The file after the change."
      option :patch, :string, doc: "A unified diff, in place of old_code: and new_code:."
      option :language, :string, default: "text", doc: "The language, for the header and highlighting (rouge in the host)."
      option :filename, :string, doc: "The file's name, shown after the language."
      option :line_numbers, :symbol, default: :visible, doc: "visible or hidden."
      option :diff_style, :symbol, default: :unified, doc: "unified, or split for old and new side by side."
      option :max_collapsed_lines, :integer, doc: "A diff longer than this opens clipped under a Show full diff toggle."
      option :expanded, :boolean, default: false, doc: "Opens a collapsible diff in full."

      validates :line_numbers, inclusion: { in: LINE_NUMBERS }
      validates :diff_style, inclusion: { in: DIFF_STYLES }

      part "tool-ui-code-diff", "The root"
      part "tool-ui-code-diff-header", "The language, file name, line counts and copy button"
      part "tool-ui-code-diff-content", "The scrolling diff; clipped to 200px while collapsed",
           states: { "data-collapsed" => "on the root while a long diff is clipped" }
      part "tool-ui-code-diff-line", "One row of the diff (change: a split row with a side added or removed)",
           states: { "data-type" => { condition: "always", values: %w[context add del change gap] } }
      part "tool-ui-code-diff-word", "A stretch of a changed line that differs from the line it pairs with"
      part "tool-ui-code-diff-gap-count", "A fold's \"N unmodified lines\""
      part "tool-ui-code-diff-expand", "A button that unfolds a fold of two files: its first hundred lines (start), " \
                                       "its last (end) or all of it",
           states: { "data-expand" => { condition: "always", values: %w[start end all] } }
      part "tool-ui-code-diff-toggle", "Show full diff / Collapse"

      def root_attributes
        attrs = { "class" => css }
        attrs["data-collapsed"] = "" if collapsed?
        super(attrs)
      end

      private

      def patch_mode? = patch.present?

      def diff
        @diff ||= patch_mode? ? Diff.from_patch(patch) : Diff.from_files(old_code, new_code)
      end

      def language_name = LANGUAGE_NAMES.fetch(language.to_s.downcase) { language.to_s.upcase }

      def copyable_code = patch_mode? ? patch.to_s : (new_code.presence || old_code.to_s)

      def copied_message = t("poetry.clipboard_text.copied", default: "Copied")

      def collapsible? = max_collapsed_lines.to_i.positive? && diff.line_count > max_collapsed_lines

      def collapsed? = collapsible? && !expanded

      def interactive? = collapsible? || diff.rows.any? { expandable?(_1) }

      def expandable?(row) = row[:lines].present?

      def chunked?(row) = row[:count] > EXPANSION_LINES

      # A fold's buttons as the original lays them out: a short fold has
      # one that unfolds it all, drawn toward the code it grows from; a
      # long one has a button for each end it touches a change at, and
      # Expand all after its count.
      def gap_buttons(row)
        start = [ "start", :"chevron-down", t("community.tool_ui_code_diff.expand_down", default: "Expand down") ]
        finish = [ "end", :"chevron-up", t("community.tool_ui_code_diff.expand_up", default: "Expand up") ]
        return [ (start unless row[:first]), (finish unless row[:last]) ].compact if chunked?(row)
        return [ finish ] if row[:first]
        return [ start ] if row[:last]

        [ [ "all", :"chevrons-up-down", expand_all_text ] ]
      end

      def expand_all_text = t("community.tool_ui_code_diff.expand_all", default: "Expand all")

      def numbers? = line_numbers == :visible

      def split? = diff_style == :split

      def content_id = @content_id ||= "#{poetry_instance_id("tool-ui-code-diff")}-content"

      # One highlighted fragment per side line, from the host's rouge when
      # it has one (Poetry's CodeBlock seam), the escaped text otherwise.
      def highlighted(side)
        @highlighted ||= {}
        @highlighted[side] ||= begin
          source = side == :old ? diff.old_side : diff.new_side
          if defined?(Poetry::Ui::CodeBlockHighlighter)
            Poetry::Ui::CodeBlockHighlighter.highlight_lines(source, language: language)
          else
            source.map { ERB::Util.html_escape(_1) }
          end
        end
      end

      def code_html(row, side = nil)
        side ||= row[:type] == :add ? :new : :old
        index = side == :new ? row[:new_idx] : row[:old_idx]
        with_marks(highlighted(side)[index] || "", row[:marks], row[:type])
      end

      # A highlighted line with its changed words wrapped. The marks are
      # stretches of the line's text, so the walk counts characters of
      # text, an entity as one. The line is read as pieces, a tag of the
      # highlighter's or a run of text inside one stretch or none, and
      # each marked run is wrapped on its own, which keeps every tag
      # paired; the first and last run of a stretch round its two ends.
      def with_marks(html, marks, type)
        return html if marks.blank?

        pieces = []
        at = 0
        String.new(html).scan(/<[^>]*>|&[#\w]+;|./m) do |piece|
          next pieces << [ :tag, piece ] if piece.length > 1 && piece.start_with?("<")

          stretch = marks.index { |start, length| at >= start && at < start + length }
          last = pieces.last
          last && last[0] == :text && last[2] == stretch ? last[1] << piece : pieces << [ :text, +piece, stretch ]
          at += 1
        end
        runs = pieces.each_index.select { pieces[_1][0] == :text && pieces[_1][2] }
        pieces.each_with_index.map do |(kind, text, stretch), index|
          next text unless kind == :text && stretch

          ends = [ (css(:word_start) if runs.none? { _1 < index && pieces[_1][2] == stretch }),
                   (css(:word_end) if runs.none? { _1 > index && pieces[_1][2] == stretch }) ]
          "<span data-slot=\"tool-ui-code-diff-word\" class=\"#{class_names(css(:"word_#{type}"), *ends)}\">#{text}</span>"
        end.join.html_safe # rubocop:disable Rails/OutputSafety -- the highlighter's escaped markup and the wrap's own tags
      end

      def gap_text(row) = t("community.tool_ui_code_diff.unmodified", count: row[:count],
                            default: row[:count] == 1 ? "1 unmodified line" : "#{row[:count]} unmodified lines")

      def number_class(type) = class_names(css(:number), css(:"number_#{type}"))

      def code_class(type) = class_names(css(:code), css(:"code_#{type}"))

      def copy_button
        Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label: t("community.tool_ui_code_diff.copy", default: "Copy code"),
                                          class: css(:copy), "data-slot" => "tool-ui-code-diff-copy", **stimulus_attributes_for(:copy_button))
      end

      def toggle_button
        Poetry::Ui::Button::Component.new(variant: :ghost, class: css(:toggle), "data-slot" => "tool-ui-code-diff-toggle",
                                          "aria-expanded" => (!collapsed?).to_s, "aria-controls" => content_id,
                                          **stimulus_attributes_for(:toggle))
      end
    end
  end
end
