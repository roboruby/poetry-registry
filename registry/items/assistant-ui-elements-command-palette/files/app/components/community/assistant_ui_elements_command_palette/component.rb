# frozen_string_literal: true

module Community
  module AssistantUiElementsCommandPalette
    # A command palette: a search input with an "esc" hint over the app's
    # commands, grouped by where they act (one group per distinct group:,
    # in first-appearance order), each row showing its shortcut keys as
    # chips. Filtering, arrow keys, aria-activedescendant and the highlight
    # are poetry_command's own; this component lays the original's look
    # over it. active_id: seats the initial highlight and query: fills the
    # input (the server renders the filtered state, the empty message
    # included). With run_url:, picking a command (Enter or a click) posts
    # its id to that route; without one nothing posts.
    #
    # Adapted from @assistant-ui/elements-command-palette (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_command_palette(
    #         commands: [{ id: "new-thread", label: "New thread", group: "Thread", keys: ["⌘", "N"] }],
    #         active_id: "new-thread", run_url: run_command_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_command_palette

      CONTROLLER = :"community--assistant-ui-elements-command-palette"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      # A highlight value no command carries: seats no highlight when the
      # query leaves nothing visible.
      NO_HIGHLIGHT = "assistant-ui-elements-command-palette:none"
      LABEL = "Type a command"

      AGENT_RULES = [
        "commands: is a list of hashes {id:, label:, group:, keys: []} (string keys work); groups show in " \
        "first-appearance order.",
        "Pass run_url: and picking a command (Enter or a click) posts id=<command id> to it; without run_url: " \
        "nothing posts.",
        "query: fills the input and the server renders the filtered list; active_id: seats the highlight."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :run, on: "poetry:command:select"
            action :filter, on: "poetry:command:filter"
          end
        end
        on :form do
          controller(CONTROLLER) { target :form }
        end
        on :query do
          controller(CONTROLLER) { target :query }
        end
      end

      option :commands, ActiveModel::Type::Value.new, default: [],
                                                       doc: "The commands: hashes {id:, label:, group:, keys: []}."
      option :query, :string, default: "", doc: "The query the input opens with; the list renders filtered by it."
      option :active_id, :string, doc: "The highlighted command's id (the first visible one when absent)."
      option :run_url, :string, doc: "Where a picked command's id posts; nothing posts without it."

      part "assistant-ui-elements-command-palette", "The floating surface around the palette"
      part "assistant-ui-elements-command-palette-esc", "The esc hint at the end of the input row"
      part "assistant-ui-elements-command-palette-keys", "A row's shortcut key chips"
      part "assistant-ui-elements-command-palette-form", "The hidden form a picked command posts through (run_url:)"

      # The surface classes from elements-surfaces beside the dictionary's.
      def root_attributes
        own = super
        own["class"] = class_names(SURFACES::FLOATING, own["class"])
        own
      end

      # The commands with symbol keys.
      # @api private
      def command_list
        @command_list ||= Array(commands).map do |command|
          command = command.to_h.symbolize_keys
          { id: command[:id].to_s, label: command[:label].to_s, group: command[:group].to_s,
            keys: Array(command[:keys]).map(&:to_s) }
        end
      end

      # The group names in first-appearance order.
      # @api private
      def groups = command_list.map { |command| command[:group] }.uniq

      # The commands of one group, in their given order.
      # @api private
      def commands_in(group) = command_list.select { |command| command[:group] == group }

      # Poetry's filter text: trimmed, lower case, diacritics folded.
      # @api private
      def fold(text) = text.to_s.strip.downcase.unicode_normalize(:nfkd).gsub(/\p{Mn}/, "")

      # Poetry's filter band for a label (prefix 4, word 3, substring 2,
      # hidden 0; an empty query keeps every row at 1).
      # @api private
      def score(label)
        needle = fold(query)
        return 1 if needle.empty?

        text = fold(label)
        return 4 if text.start_with?(needle)
        return 3 if text.split(/[\s\-_\/]+/).any? { |word| word.start_with?(needle) }

        text.include?(needle) ? 2 : 0
      end

      # Whether a command survives the query.
      # @api private
      def match?(command) = score(command[:label]).positive?

      # The highlighted id: active_id: with no query, else the best match
      # (the seat poetry_command's filter pass makes), else none.
      # @api private
      def highlight_id
        return active_id.presence if fold(query).empty?

        best = command_list.select { |command| match?(command) }.max_by.with_index do |command, index|
          [ score(command[:label]), -index ]
        end
        best ? best[:id] : NO_HIGHLIGHT
      end

      # Nothing survives the query.
      # @api private
      def empty_result? = command_list.none? { |command| match?(command) }

      # The key chips of a row (nil without keys).
      # @api private
      def keys_markup(keys)
        return if keys.empty?

        element_tag(:span, **element_attributes(:keys)) do
          safe_join(keys.map { |key| content_tag(:span, key, class: chip_class) })
        end
      end

      # A field-and-mono chip, as the esc hint and the shortcut keys wear.
      # @api private
      def chip_class = class_names(SURFACES::FIELD, SURFACES::MONO, css(:chip))

      # The esc hint, seated as the input row's trailing item.
      # @api private
      def esc_markup
        element_tag(:span, "esc", **element_attributes(:esc, { "class" => chip_class }))
      end

      # One row's options for poetry_command's with_item.
      # @api private
      def item_options(command)
        options = { value: command[:id], class: run_url.present? ? css(:item_runnable) : css(:item),
                    "data-filter-value": command[:label] }
        options.merge!(hidden: true, "data-hidden": "") unless match?(command)
        options
      end

# A row: the label and the key chips. The chips sit inside Command's
# label span, since its shortcut: option leaks out as a raw attribute
# (Poetry gap); data-filter-value keeps them out of the filter text.
# @api private
def row_markup(command)
  safe_join([ content_tag(:span, command[:label], class: css(:label)), keys_markup(command[:keys]) ].compact)
end

      # The empty message with the live query.
      # @api private
      def empty_markup
        safe_join([ "No command matches “", element_tag(:span, query, **element_attributes(:query)), "”" ])
      end

      # poetry_command with the groups and rows, plus the server state its
      # filter pass would set on connect: the query in the input and the
      # empty message shown and the list marked data-empty when nothing
      # matches (Poetry gap: no initial
      # query option, and the empty part always renders hidden).
      # @api private
      def command_markup
        palette = Poetry::Ui::Command::Component.new(
          "aria-label": LABEL, placeholder: LABEL, list_label: "Commands", loop: true,
          value: highlight_id, class: css(:command)
        )
        palette.input_trailing = -> { esc_markup }
        html = render(palette) do |command|
          command.with_empty { empty_markup }
          groups.each do |group|
            members = commands_in(group)
            hidden = members.none? { |member| match?(member) }
            command.with_group(heading: group, **(hidden ? { hidden: true } : {})) do |section|
              members.each { |member| section.with_item(**item_options(member)) { row_markup(member) } }
            end
          end
        end.to_str
        html = html.sub("<input ") { %(<input value="#{ERB::Util.html_escape(query)}" ) } if query.present?
        if empty_result?
          html = html.sub(/(data-slot="command-empty"[^>]*?) hidden="hidden"/) { Regexp.last_match(1) }
          html = html.sub('data-slot="command-list"', 'data-slot="command-list" data-empty=""')
        end
        html.html_safe # rubocop:disable Rails/OutputSafety -- Poetry's own rendered markup plus escaped values
      end
    end
  end
end
