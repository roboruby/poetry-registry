# frozen_string_literal: true

module Community
  module ReactAriaCssGridlist
    # A grid of cards (role=grid): each item is a row holding an image, a
    # title and an optional description, laid out as a responsive grid or a
    # single stacked column, optionally grouped into sections under sticky
    # headers. Items can be selected one at a time or several at once; in
    # multiple mode each card carries a checkbox over its image, and a
    # selected card shows a two-tone ring. The grid is one Tab stop: Left
    # and Right move focus along the items, Up and Down move a row (by
    # position in grid layout), Home and End jump to the ends, typing jumps
    # to a matching title, Space, Enter or a click toggles, Escape clears
    # and Ctrl or Cmd+A selects everything in multiple mode. Selection shows
    # at once and is dispatched as community--react-aria-css-gridlist:change;
    # with name: it is also submitted through hidden fields. A card with an
    # href: is a link, and with actions: every card acts: while nothing is
    # selected, Enter or a press dispatches
    # community--react-aria-css-gridlist:action and follows the card's link.
    #
    # Adapted from React Aria's css-gridlist (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The React version is
    # composed from GridList, GridListItem, GridListSection, GridListHeader,
    # Text and GridListLoadMoreItem; this one renders the whole grid on the
    # server from data. The selection checkbox is Poetry's checkbox under
    # the react-aria-css-checkbox restyle, and the load-more spinner
    # composes react-aria-css-progresscircle.
    #
    # @example A multi-select photo grid
    #   <%= react_aria_css_gridlist(label: "Photos", selection_mode: :multiple, selected: ["1"],
    #         items: [{ value: "1", title: "Desert sunset", description: "Jane", src: "https://..." }]) %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_gridlist

      SELECTION_MODES = %i[none single multiple].freeze
      LAYOUTS = %i[grid stack].freeze
      SIZES = %i[default small].freeze

      AGENT_RULES = [
        "items: is an array of { value:, title:, description:, src:, alt:, disabled: } hashes; a { section:, items: [...] } hash groups items under a header.",
        "Always pass label: so the grid has an accessible name.",
        "selection_mode: :single or :multiple makes items selectable (multiple adds a checkbox per card); selected: lists the selected values.",
        "Listen for community--react-aria-css-gridlist:change (detail.values) or pass name: to submit the selection in a form.",
        "href: on an item makes the card a link; actions: true makes every card act: listen for community--react-aria-css-gridlist:action (detail.value)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-gridlist" do
            register
            value :selection_mode
            value :layout
            value :name
            value :actions
            action :keydown, on: :keydown
            action :press, on: :click
          end
          behavior :roving_focus, orientation: "horizontal", loop: false
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The cards: { value:, title:, description:, src:, alt:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header."
      option :selection_mode, :symbol, default: :none, doc: "none, single or multiple."
      option :selected, :list, default: -> { [] }, doc: "The selected values."
      option :layout, :symbol, default: :grid, doc: "grid (responsive columns) or stack (one column)."
      option :size, :symbol, default: :default, doc: "default (200px cards) or small (150px cards)."
      option :label, :string, doc: "The grid's accessible name."
      option :name, :string, doc: "A form field name; the selection is submitted as hidden fields (name[] when multiple)."
      option :loading, :boolean, default: false, doc: "Shows the load-more spinner after the last card."
      option :empty_text, :string, default: "No results.", doc: "What an empty grid says."
      option :actions, :boolean, default: false,
                       doc: "Every card acts: while nothing is selected, Enter or a press dispatches the action event."

      validates :selection_mode, inclusion: { in: SELECTION_MODES }
      validates :layout, inclusion: { in: LAYOUTS }
      validates :size, inclusion: { in: SIZES }

      part "react-aria-css-gridlist", "The role=grid root - selection, typeahead and roving focus ride here",
           states: { "data-layout" => { condition: "always", values: LAYOUTS.map(&:to_s) },
                     "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
                     "data-empty" => "the grid has no items" }
      part "react-aria-css-gridlist-section", "A role=rowgroup of cards under a header"
      part "react-aria-css-gridlist-header", "A section's sticky header: a row holding the rowheader that names the section"
      part "react-aria-css-gridlist-item", "One card (role=row)",
           states: { "data-selected" => "the card is selected (controller-written with aria-selected)",
                     "data-disabled" => "the card cannot be focused or selected",
                     "data-value" => "always - the card's value",
                     "data-href" => "the card is a link to this address" }
      part "react-aria-css-gridlist-cell", "The card's gridcell, a column of image and text"
      part "react-aria-css-gridlist-selection", "The checkbox holder over the image (multiple mode)"
      part "react-aria-css-gridlist-image", "The card's image"
      part "react-aria-css-gridlist-title", "The card's title"
      part "react-aria-css-gridlist-description", "The card's description"
      part "react-aria-css-gridlist-loader", "The load-more row holding the progress circle"
      part "react-aria-css-gridlist-fields", "The hidden fields that submit the selection under name:"

      def root_attributes
        attrs = { "role" => "grid", "data-layout" => layout, "data-size" => size }
        attrs["aria-label"] = label if label.present?
        attrs["aria-multiselectable"] = "true" if selection_mode == :multiple
        attrs["data-sections"] = "" if entries.any? { section?(_1) }
        if entries.empty?
          attrs["data-empty"] = "true"
          attrs["tabindex"] = "0"
        end
        super(attrs)
      end

      private

      def entries = Array(items).map { |entry| entry.to_h.symbolize_keys }

      def section?(entry) = entry.key?(:section)

      def section_items(entry) = Array(entry[:items]).map { |item| item.to_h.symbolize_keys }

      def flat_items = entries.flat_map { |entry| section?(entry) ? section_items(entry) : [ entry ] }

      def selected_values
        @selected_values ||= begin
          values = Array(selected).map(&:to_s)
          case selection_mode
          when :none then []
          when :single then values.first(1)
          else values
          end
        end
      end

      def selected?(item) = selected_values.include?(item[:value].to_s)

      # The card that holds the Tab stop: the first selected enabled card,
      # else the first enabled one.
      def tab_stop
        @tab_stop ||= begin
          enabled = flat_items.reject { _1[:disabled] }
          (enabled.find { selected?(_1) } || enabled.first)&.dig(:value).to_s
        end
      end

      def base_id = @base_id ||= poetry_instance_id("react-aria-css-gridlist")

      def header_id(index) = "#{base_id}-section-#{index}"

      # A card with a title and a description is named by both, as the
      # original's row is: its aria-label (the title) and the description,
      # through aria-labelledby. Rows are numbered in the order they render.
      def row_id(item)
        return unless item[:title].present? && item[:description].present?

        @row_index = (@row_index || -1) + 1
        "#{base_id}-row-#{@row_index}"
      end

      def item_attributes(item, id)
        value = item[:value].to_s
        attrs = { "role" => "row", "data-slot" => "react-aria-css-gridlist-item", "class" => css(:item),
                  "data-value" => value, "data-text-value" => item[:text_value] || item[:title],
                  "data-poetry-collection-item" => "" }
        attrs["aria-label"] = item[:title] if item[:title].present?
        attrs["data-href"] = item[:href] if item[:href].present?
        if id
          attrs["id"] = id
          attrs["aria-labelledby"] = "#{id} #{id}-description"
        end
        attrs["aria-selected"] = selected?(item).to_s unless selection_mode == :none
        attrs["data-selected"] = "" if selected?(item)
        if item[:disabled]
          attrs["aria-disabled"] = "true"
          attrs["data-disabled"] = ""
        else
          attrs["tabindex"] = value == tab_stop ? "0" : "-1"
        end
        attrs
      end

      # One card: the checkbox (multiple mode), the image, the title and
      # the description, inside the row's one gridcell.
      def item_tag(item)
        id = row_id(item)
        parts = []
        if selection_mode == :multiple
          box = Poetry::Ui::Checkbox::Component.new(checked: selected?(item), disabled: item[:disabled] || false,
                                                    label: "Select #{item[:title]}", tabindex: "-1")
          parts << tag.span(render(box), data: { slot: "react-aria-css-gridlist-selection" },
                                         class: "react-aria-css-checkbox #{css(:selection)}")
        end
        if item[:src].present?
          parts << tag.img(src: item[:src], alt: item[:alt] || "", draggable: "false",
                           data: { slot: "react-aria-css-gridlist-image" }, class: css(:image))
        end
        parts << tag.span(item[:title], data: { slot: "react-aria-css-gridlist-title" }, class: css(:title)) if item[:title].present?
        if item[:description].present?
          parts << tag.span(item[:description], id: id && "#{id}-description",
                                                data: { slot: "react-aria-css-gridlist-description" }, class: css(:description))
        end
        cell = tag.div(safe_join(parts), role: "gridcell", data: { slot: "react-aria-css-gridlist-cell" }, class: css(:cell))
        tag.div(cell, **item_attributes(item, id))
      end

      def field_name = selection_mode == :multiple ? "#{name}[]" : name

      private :entries, :section?, :section_items, :flat_items, :selected_values, :selected?, :tab_stop,
              :base_id, :header_id, :row_id, :item_attributes, :item_tag, :field_name
    end
  end
end
