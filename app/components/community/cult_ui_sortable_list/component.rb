# frozen_string_literal: true

module Community
  module CultUiSortableList
    # A list of dark rows a person reorders by dragging, or with the Up and
    # Down arrow keys. Each row shows a checkbox, its number and its title;
    # checking it narrows the row, turns its title into a red "Delete" and
    # slides a trash button out beside it, which removes the row. A checked
    # row cannot be dragged, and starting a move unchecks every checked row.
    # Given a block, each row also carries a settings button that opens the
    # row in place on the block's content (called with the row's item), with
    # a close button at its top right. The server renders the rows in order,
    # their checked state and the open row. Buttons elsewhere on the page
    # command the list (commandfor: its id): --add appends a blank row,
    # --reset puts back the rows the server rendered, --close closes the
    # open row. Every change is dispatched as an event for the host to keep.
    #
    # Adapted from cult-ui's sortable-list (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original takes the items and their setters from its page and a
    # renderExtra function for each row; this one renders the rows from
    # items: and the block, and keeps the order itself.
    #
    # @example Rows that open on an editor, with an add and a reset button
    #   <%= poetry_button(variant: :ghost, size: :"icon-sm", label: "Add task", command: "--add", commandfor: "tasks") do %>
    #     <%= poetry_icon(name: :plus) %>
    #   <% end %>
    #   <%= poetry_button(variant: :ghost, size: :"icon-sm", label: "Reset", command: "--reset", commandfor: "tasks") do %>
    #     <%= poetry_icon(name: :repeat) %>
    #   <% end %>
    #   <%= cult_ui_sortable_list(id: "tasks", label: "Tasks", addable: true, max_items: 6,
    #                             items: [ { id: 1, text: "Gather Data" }, { id: 2, text: "Analyze Copy" } ]) do |item| %>
    #     <%= poetry_input(value: item[:text], "data-cult-ui-sortable-list-field": "title") %>
    #     <%= poetry_button(size: :sm, command: "--close", commandfor: "tasks") { "Done" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_sortable_list

      IDENTIFIER = "community--cult-ui-sortable-list"

      AGENT_RULES = [
        "items: is a list of { id:, text:, checked: } hashes in order; ids are unique. Any other keys ride along " \
        "to the block, which is called with each item and is the content the row opens on.",
        "A row is checked, dragged and moved by Up and Down in the browser; the list dispatches " \
        "community--cult-ui-sortable-list:check, :reorder, :remove, :add and :reset and posts nothing.",
        "Page buttons command the list with commandfor: its id: --add (with addable: true), --reset and --close. " \
        "max_items: disables the --add buttons once the list holds that many rows.",
        "Inside the block, an input with data-cult-ui-sortable-list-field=\"title\" retitles its row as it is " \
        "typed in, and an element with data-cult-ui-sortable-list-echo (a number of characters) shows the title."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :max_items, if: -> { max_items.to_i.positive? }
            value :new_text, from: :new_item_text, if: :addable
            value :moved_message, from: :moved_text
            value :removed_message, from: :removed_text
            value :added_message, from: :added_text, if: :addable
            action :command, on: :command
            action :checked, on: "poetry:checkbox:change"
            action :typed, on: :input
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :list do
          controller(IDENTIFIER.to_sym) { target :list }
        end
        on :item do
          controller IDENTIFIER.to_sym do
            target :item
            action :key, on: :keydown
            action :press, on: :pointerdown
          end
        end
        on :open do
          controller(IDENTIFIER.to_sym) { action :open, on: :click }
        end
        on :close do
          controller(IDENTIFIER.to_sym) { action :close, on: :click }
        end
        on :remove do
          controller(IDENTIFIER.to_sym) { action :remove, on: :click }
        end
        on :live do
          controller(IDENTIFIER.to_sym) { target :live }
        end
        on :blank do
          controller(IDENTIFIER.to_sym) { target :blank }
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [],
                                                   doc: "The rows, in order: a list of { id:, text:, checked: } hashes " \
                                                        "(checked: false when left out). Other keys are passed to the " \
                                                        "block with the item."
      option :open, :string, doc: "The id of the row rendered open, on the block's content."
      option :label, :string, doc: "The list's accessible name; \"Sortable list\" when blank."
      option :addable, :boolean, default: false,
                                 doc: "Renders a blank row (the block called with { id: \"new\", text: \"\" }) that " \
                                      "a --add command appends, titled \"Item\" and its number."
      option :max_items, :integer, doc: "The most rows the list holds: buttons that send it --add are disabled at " \
                                        "that many."

      part "cult-ui-sortable-list", "The list's box, in the dark scheme in both; the controller rides here"
      part "cult-ui-sortable-list-list", "The list of rows, named by label:"
      part "cult-ui-sortable-list-item", "One row and its delete pod: a tab stop named by its title, moved by Up and " \
                                         "Down",
           states: {
             "data-open" => "present while the row is open on its panel",
             "data-dragging" => "present while the row is dragged, until it settles",
             "data-leaving" => "present while a deleted row fades out",
             "data-opening" => "present for the moment the panel's entrance plays",
             "data-closing" => "present for the moment the title's entrance plays"
           }
      part "cult-ui-sortable-list-row", "The dark rounded row; it narrows while checked"
      part "cult-ui-sortable-list-body", "The row's content"
      part "cult-ui-sortable-list-lead", "The checkbox, the number and the title; hidden while open"
      part "cult-ui-sortable-list-check", "The box round the row's checkbox"
      part "cult-ui-sortable-list-number", "The row's place in the list"
      part "cult-ui-sortable-list-heading", "The title, and Delete in its place while checked"
      part "cult-ui-sortable-list-title", "The row's title, which names it"
      part "cult-ui-sortable-list-delete", "The red Delete shown in place of the title while checked"
      part "cult-ui-sortable-list-extra", "The settings button and the panel, when a block is given"
      part "cult-ui-sortable-list-open", "The settings button that opens the row"
      part "cult-ui-sortable-list-panel", "The block's content, shown while the row is open"
      part "cult-ui-sortable-list-content", "The block's content, under the close button"
      part "cult-ui-sortable-list-close", "The button at the panel's top right that closes the row"
      part "cult-ui-sortable-list-connector", "The dark seam between a checked row and its pod"
      part "cult-ui-sortable-list-pod", "The pod beside a checked row, holding the trash button"
      part "cult-ui-sortable-list-remove", "The trash button that deletes the row"
      part "cult-ui-sortable-list-hint", "The keyboard hint every row is described by, hidden"
      part "cult-ui-sortable-list-live", "The polite live region that announces a move, an addition or a deletion"
      part "cult-ui-sortable-list-blank", "The template of the row --add appends"

      # Keeps the block, which is called with each row's item.
      # @api private
      def render_in(view_context, &block)
        @panel_block = block
        super
      end

      # Raises for rows the controller could not tell apart.
      # @api private
      def before_render
        raise ArgumentError, "items: is a list of { id:, text: } hashes" unless items.nil? || items.is_a?(Array)

        ids = rows.map { |row| row[:id] }
        raise ArgumentError, "each item needs an id:" if ids.any?(&:empty?)
        raise ArgumentError, "item ids must be unique" if ids.uniq.size != ids.size
        raise ArgumentError, "max_items: must be above 0" if max_items && !max_items.positive?
      end

      # The rows, read from items: with string ids, their numbers and ids.
      #
      # @return [Array<Hash>]
      def rows
        @rows ||= Array(items).each_with_index.map do |item, index|
          row_entry(item.to_h.transform_keys(&:to_sym), index.to_s, index + 1)
        end
      end

      # The row --add clones: the block called with a blank item.
      # @api private
      def blank_row = row_entry({ id: "new", text: "" }, "new", nil)

      # The list's accessible name.
      # @api private
      def list_label = label.presence || t("community.cult_ui_sortable_list.label", default: "Sortable list")

      # One row: its tab stop, the row, and the seam and pod beside it.
      # @api private
      def row_tag(row)
        element_tag(:li, **item_attributes(row)) do
          safe_join([ element_tag(:div, **element_attributes(:row)) do
                        element_tag(:div, **element_attributes(:body)) { safe_join([ lead_tag(row), extra_tag(row) ].compact) }
                      end,
                      element_tag(:div, "", **element_attributes(:connector, { "aria-hidden" => "true" })),
                      element_tag(:div, **element_attributes(:pod)) { remove_button(row) } ])
        end
      end

      # The hint's id, which every row's description points to.
      # @api private
      def hint_id = "#{base_id}-hint"

      # The words that tell a keyboard user how to move a row.
      # @api private
      def hint_text
        t("community.cult_ui_sortable_list.hint", default: "Press Up Arrow or Down Arrow to move this row.")
      end

      # The announcement of a move, with %{item}, %{position} and %{count}.
      # @api private
      def moved_text
        t("community.cult_ui_sortable_list.moved", item: "%{item}", position: "%{position}", count: "%{count}",
                                                   default: "%{item} moved to position %{position} of %{count}.")
      end

      # The announcement of a deletion, with %{item}.
      # @api private
      def removed_text = t("community.cult_ui_sortable_list.removed", item: "%{item}", default: "%{item} deleted.")

      # The announcement of an addition, with %{item}.
      # @api private
      def added_text = t("community.cult_ui_sortable_list.added", item: "%{item}", default: "%{item} added.")

      # A new row's title, with %{number}.
      # @api private
      def new_item_text = t("community.cult_ui_sortable_list.new_item", number: "%{number}", default: "Item %{number}")

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-sortable-list")

      def row_entry(item, key, number)
        id = "#{base_id}-item-#{key}"
        { id: item[:id].to_s, text: item[:text].to_s, number: number, item: item,
          checked: ActiveModel::Type::Boolean.new.cast(item[:checked]) || false,
          open: @panel_block.present? && open.present? && item[:id].to_s == open.to_s,
          title_id: "#{id}-title", check_id: "#{id}-check", open_id: "#{id}-open", close_id: "#{id}-close",
          remove_id: "#{id}-remove", panel_id: "#{id}-panel" }
      end

      def item_attributes(row)
        attrs = { "tabindex" => "0", "data-item-id" => row[:id], "aria-labelledby" => row[:title_id],
                  "aria-describedby" => hint_id }
        attrs["data-open"] = "" if row[:open]
        element_attributes(:item, attrs)
      end

      def lead_tag(row)
        element_tag(:div, **element_attributes(:lead)) do
          safe_join([ element_tag(:div, **element_attributes(:check)) { checkbox(row) },
                      element_tag(:p, row[:number].to_s, **element_attributes(:number)),
                      element_tag(:div, **element_attributes(:heading)) do
                        safe_join([ element_tag(:span, row[:text], **element_attributes(:title, { "id" => row[:title_id] })),
                                    element_tag(:span, delete_text, **element_attributes(:delete, { "aria-hidden" => "true" })) ])
                      end ])
        end
      end

      # The settings button and the panel, only for a list given a block.
      def extra_tag(row)
        return unless @panel_block

        element_tag(:div, **element_attributes(:extra)) do
          panel = element_tag(:div, **element_attributes(:panel, { "id" => row[:panel_id], "role" => "group",
                                                                   "aria-labelledby" => row[:title_id] })) do
            content = element_tag(:div, **element_attributes(:content)) { helpers.capture(row[:item], &@panel_block) }
            safe_join([ close_button(row), content ])
          end
          safe_join([ open_button(row), panel ])
        end
      end

      # Poetry's checkbox at the original's size, named "Mark to delete" and
      # the row's title.
      def checkbox(row)
        mark = t("community.cult_ui_sortable_list.mark", default: "Mark to delete")
        render(Poetry::Ui::Checkbox::Component.new(checked: row[:checked], id: row[:check_id], label: mark,
                                                   class: css(:checkbox),
                                                   "aria-labelledby" => "#{row[:check_id]} #{row[:title_id]}"))
      end

      def open_button(row)
        words = t("community.cult_ui_sortable_list.open", default: "Settings")
        icon_button(row, :open, words, :"settings-2", { "aria-expanded" => row[:open].to_s,
                                                       "aria-controls" => row[:panel_id] })
      end

      def close_button(row)
        icon_button(row, :close, t("community.cult_ui_sortable_list.close", default: "Close"), :x)
      end

      def remove_button(row)
        icon_button(row, :remove, delete_text, :trash)
      end

      # A ghost icon button of Poetry's, named by its words and the row's
      # title, wearing the part's slot and wiring.
      def icon_button(row, part, words, glyph, extra = {})
        id = row[:"#{part}_id"]
        attrs = { variant: :ghost, size: :icon, label: words, id: id, class: css(part),
                  "data-slot" => "cult-ui-sortable-list-#{part}", "aria-labelledby" => "#{id} #{row[:title_id]}" }
        render(Poetry::Ui::Button::Component.new(**attrs, **extra, **stimulus_attributes_for(part))) do
          render(Poetry::Ui::Icon::Component.new(name: glyph, class: css(:"#{part}_icon")))
        end
      end

      def delete_text = t("community.cult_ui_sortable_list.delete", default: "Delete")
    end
  end
end
