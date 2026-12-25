# frozen_string_literal: true

module Community
  module AssistantUiElementsCommandPalette
    # A command palette: a search input with an "esc" hint over the app's
    # commands, grouped by where they act (one group per distinct group:,
    # in first-appearance order), each row showing its shortcut keys as
    # chips. Filtering, arrow keys, aria-activedescendant and the highlight
    # are poetry_command's own; this component lays the original's look
    # over it. active_id: seats the highlight, and as in the original only
    # the arrow keys move it: a hovered row is tinted, typing keeps the
    # highlight on its row, and while the query hides that row none is
    # highlighted. query: fills the input (the server renders the filtered
    # state, the empty message included). With run_url:, picking a command
    # (Enter or a click) posts its id to that route; without one nothing
    # posts.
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
      LABEL = "Type a command"

      AGENT_RULES = [
        "commands: is a list of hashes {id:, label:, group:, keys: []} (string keys work); groups show in " \
        "first-appearance order.",
        "Pass run_url: and picking a command (Enter or a click) posts id=<command id> to it; without run_url: " \
        "nothing posts.",
        "query: fills the input and the server renders the filtered list; active_id: seats the highlight, which " \
        "only the arrow keys move (typing keeps it on its row, a hovered row is only tinted)."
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

      # Whether a command survives the query: its label holds the query,
      # as poetry_command's filter reads the two.
      # @api private
      def match?(command) = fold(command[:label]).include?(fold(query))

      # The active command: active_id:'s, else the first the query keeps.
      # @api private
      def active_command
        return command_list.find { |command| match?(command) } if active_id.blank?

        command_list.find { |command| command[:id] == active_id }
      end

      # poetry_command's value:, the active command while the query keeps
      # its row.
      # @api private
      def highlight_id = (active_command[:id] if active_command && match?(active_command))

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

      # One row's options for poetry_command's with_item: the key chips go
      # in Command's shortcut slot, which its filter leaves out. A row the
      # query hides renders hidden, and the active one keeps its mark there
      # as poetry_command leaves it on a row its filter hides: the
      # highlight is back when the query shows the row again.
      # @api private
      def item_options(command)
        options = { value: command[:id], class: run_url.present? ? css(:item_runnable) : css(:item),
                    shortcut: keys_markup(command[:keys]) }
        return options if match?(command)

        options.merge!(hidden: true, "data-hidden": "")
        options[:"data-highlighted"] = "" if command == active_command
        options
      end

      # A row's label.
      # @api private
      def row_markup(command) = content_tag(:span, command[:label], class: css(:label))

      # The empty message with the live query.
      # @api private
      def empty_markup
        safe_join([ "No command matches “", element_tag(:span, query, **element_attributes(:query)), "”" ])
      end

      # poetry_command with the groups and rows, its highlight left to the
      # arrow keys (auto_highlight: :never, highlight_on_hover: false),
      # plus the server state its filter pass would set on connect: the
      # query in the input and the empty message shown and the list marked
      # data-empty when nothing matches (Poetry gap: no initial query
      # option, and the empty part always renders hidden).
      # @api private
      def command_markup
        palette = Poetry::Ui::Command::Component.new(
          "aria-label": LABEL, placeholder: LABEL, list_label: "Commands", loop: true,
          auto_highlight: :never, highlight_on_hover: false, value: highlight_id, class: css(:command)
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
