# frozen_string_literal: true

module Community
  module AssistantUiDiffViewer
    # A code diff in a mono panel: per file a header with the file name (old
    # -> new on a rename), an optional extension badge, the added and removed
    # counts and a copy button that writes the file's unified diff, then the
    # lines with old/new line numbers and a +/- gutter, added lines tinted
    # with the theme's success colour and removed ones with its destructive
    # colour. unified shows one column; split pairs each removed run with the
    # added run after it, old on the left and new on the right. It reads a
    # unified patch (patch:, one or several files) or compares two texts
    # (old_text:, new_text:) line by line, all on the server.
    # max_collapsed_lines: clips a longer file under "Show all N lines".
    #
    # Adapted from assistant-ui's diff-viewer (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A patch from a tool call
    #   <%= assistant_ui_diff_viewer(patch: result[:diff], show_icon: true) %>
    # @example Two versions, side by side
    #   <%= assistant_ui_diff_viewer(old_text: before, new_text: after, new_name: "app/models/user.rb", view_mode: :split) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_diff_viewer

      VIEW_MODES = %i[unified split].freeze
      VARIANTS = %i[default ghost muted].freeze
      SIZES = %i[sm default lg].freeze
      INDICATORS = { add: "+", del: "-", normal: " ", marker: "" }.freeze

      AGENT_RULES = [
        "Pass patch: (a unified diff, several files allowed) or old_text: and new_text:, never both; patch: wins.",
        "A file header (name, stats, copy) shows only when the file has a name: from the patch's ---/+++ lines, " \
        "or old_name:/new_name: with texts.",
        "max_collapsed_lines: clips each file longer than that many rendered rows under a Show all toggle."
      ].freeze

      option :patch, :string, doc: "A unified diff, as git diff prints it; several files render one after another."
      option :old_text, :string, doc: "The text before the change, compared with new_text: when there is no patch:."
      option :new_text, :string, doc: "The text after the change."
      option :old_name, :string, doc: "The old file's name, with old_text:."
      option :new_name, :string, doc: "The new file's name, with new_text:."
      option :view_mode, :symbol, default: :unified, doc: "unified (one column) or split (old left, new right)."
      option :show_line_numbers, :boolean, default: true, doc: "The line-number gutter."
      option :show_icon, :boolean, default: false, doc: "The file-extension badge before the name."
      option :show_stats, :boolean, default: true, doc: "The +added and -removed counts in the header."
      option :copyable, :boolean, default: true, doc: "The header's copy button, which copies the file's unified diff."
      option :max_collapsed_lines, :integer, doc: "A file with more rendered rows than this opens clipped under a Show all toggle."
      style :variant, default: :default, variants: VARIANTS, doc: "The panel: default (a border and faint fill), ghost (none) or muted (a stronger fill)."
      style :size, default: :default, variants: SIZES, doc: "The type: sm 11px, default 12.5px, lg 13.5px."

      validates :view_mode, inclusion: { in: VIEW_MODES }

      part "assistant-ui-diff-viewer", "The root",
           states: { "data-view-mode" => { condition: "always", values: %w[unified split] } }
      part "assistant-ui-diff-viewer-file", "One file of the patch",
           states: { "data-collapsed" => "while a long file is clipped" }
      part "assistant-ui-diff-viewer-header", "The file name, badge, stats and copy button",
           states: { "data-copied" => "for a beat after a copy" }
      part "assistant-ui-diff-viewer-file-badge", "The file extension"
      part "assistant-ui-diff-viewer-stats", "The added and removed counts"
      part "assistant-ui-diff-viewer-copy", "The copy button"
      part "assistant-ui-diff-viewer-content", "The scrolling lines"
      part "assistant-ui-diff-viewer-line", "One unified row",
           states: { "data-type" => { condition: "always", values: %w[add del normal marker] } }
      part "assistant-ui-diff-viewer-line-number", "A line number"
      part "assistant-ui-diff-viewer-indicator", "The + / - gutter"
      part "assistant-ui-diff-viewer-line-content", "A line's text"
      part "assistant-ui-diff-viewer-split-line", "One split row"
      part "assistant-ui-diff-viewer-split-left", "The old side of a split row",
           states: { "data-type" => { condition: "always", values: %w[del normal empty] } }
      part "assistant-ui-diff-viewer-split-right", "The new side of a split row",
           states: { "data-type" => { condition: "always", values: %w[add normal marker empty] } }
      part "assistant-ui-diff-viewer-toggle", "Show all N lines / Show less"

      def root_attributes
        super({ "data-view-mode" => view_mode, "data-variant" => variant, "data-size" => size })
      end

      private

      def files
        @files ||= if patch.present?
          Diff.parse(patch)
        elsif !old_text.nil? && !new_text.nil?
          [ Diff::FileDiff.new(old_name.presence, new_name.presence, [ Diff.compare(old_text, new_text) ]) ]
        else
          []
        end
      end

      def split? = view_mode == :split

      def base_id = @base_id ||= poetry_instance_id("assistant-ui-diff-viewer")

      def rows(file) = split? ? Diff.split_pairs(file.lines) : file.lines

      def collapsible?(count) = !max_collapsed_lines.nil? && max_collapsed_lines >= 0 && count > max_collapsed_lines

      def display_name(file) = file.new_name.presence || file.old_name

      def renamed?(file) = file.old_name.present? && file.new_name.present? && file.old_name != file.new_name

      def extension(file)
        display_name(file).to_s.split(".").last.to_s.upcase.presence
      end

      def line_number(line)
        return "" if line.type == :marker

        line.type == :add ? line.new_number : line.old_number
      end

      def side_indicator(line, side)
        return "" if line.nil? || line.type == :marker

        line.type == (side == :left ? :del : :add) ? INDICATORS[line.type] : " "
      end

      def row_class(base, hidden) = class_names(css(base), (css(:hidden_row) if hidden))

      def file_attributes(collapsible)
        attrs = { "data-slot" => "assistant-ui-diff-viewer-file", "class" => css(:file) }
        return attrs unless collapsible

        attrs["data-collapsed"] = ""
        attrs.merge(stimulus_attributes("community--assistant-ui-diff-viewer", &:register_controller))
      end

      def header_attributes(file)
        attrs = { "data-slot" => "assistant-ui-diff-viewer-header", "class" => css(:header) }
        return attrs unless copyable

        attrs.merge(stimulus_attributes(:clipboard_text) do |clipboard|
          clipboard.register_controller
          clipboard.with_value(:text, Diff.unified_text(file))
          clipboard.with_value(:message, t("poetry.clipboard_text.copied", default: "Copied"))
        end)
      end

      def copy_attributes(file)
        { "type" => "button", "data-slot" => "assistant-ui-diff-viewer-copy", "class" => css(:copy),
          "aria-label" => t("community.assistant_ui_diff_viewer.copy", name: display_name(file), default: "Copy diff of %{name}") }
          .merge(stimulus_attributes(:clipboard_text) { _1.with_action(:copy, on: :click) })
      end

      def toggle_attributes(content_id)
        { "type" => "button", "data-slot" => "assistant-ui-diff-viewer-toggle", "class" => css(:toggle),
          "aria-expanded" => "false", "aria-controls" => content_id }
          .merge(stimulus_attributes("community--assistant-ui-diff-viewer") do |toggle|
            toggle.with_target(:toggle)
            toggle.with_action(:toggle, on: :click)
          end)
      end

      def show_all_label(count) = t("community.assistant_ui_diff_viewer.show_all", count:, default: "Show all %{count} lines")

      def show_less_label = t("community.assistant_ui_diff_viewer.show_less", default: "Show less")

      def empty_label = t("community.assistant_ui_diff_viewer.empty", default: "No diff content provided")
    end
  end
end
