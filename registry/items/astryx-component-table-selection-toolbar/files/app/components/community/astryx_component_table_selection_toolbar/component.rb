# frozen_string_literal: true

module Community
  module AstryxComponentTableSelectionToolbar
    # The bulk-action bar of a table with selection: a small, muted
    # astryx_component_toolbar that shows while rows of the table named by
    # table: are selected, and is not rendered visible otherwise. The
    # host's actions go in with_start_content; the end holds the count
    # ("3 selected"), spoken politely when it changes (never on load, and
    # only the latest count), and a ghost "Unselect All" button that
    # clears the whole selection. The bar is never inside the table: the
    # page places it, in flow or with its own positioning.
    #
    # It reads the table, an astryx_component_table with selection: true and
    # an id:, through its selection-change event
    # (community--astryx-component-table:selection-change, which bubbles to
    # the document) and its data-selected-count, and clears it with the
    # table's --clear-selection command. Pass selected_count: the number of
    # rows the table starts with selected, so the first paint is right.
    #
    # Adapted from Astryx's TableSelectionToolbar (MIT, Copyright (c) 2026
    # Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Table/TableSelectionToolbar.tsx at v0.7.22. The
    # original takes the state its hook returns; here the table's own events
    # carry it.
    #
    # @example Export and Delete over a members table
    #   <%= astryx_component_table_selection_toolbar(table: "members-table", selected_count: 1) do |toolbar| %>
    #     <% toolbar.with_start_content do %>
    #       <%= poetry_button(variant: :ghost, size: :sm) { "Export" } %>
    #       <%= poetry_button(variant: :ghost, size: :sm, command: "--clear-selection", commandfor: "members-table") { "Delete" } %>
    #     <% end %>
    #   <% end %>
    #   <%= astryx_component_table(rows: @members, id: "members-table", id_key: :id, selection: true, selected: [ "1" ]) { ... } %>
    # @example Another count and clear label
    #   <%= astryx_component_table_selection_toolbar(table: "invoices", label: "Invoice actions",
    #                                                count_label: "%{count} invoices selected", clear_label: "Clear invoices") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_table_selection_toolbar

      # The words' English, the original's for the same keys.
      ENGLISH = { bulk_actions: "Bulk actions", clear_all: "Unselect All", selected_count: "%{count} selected" }.freeze
      COUNT = "%{count}"
      # The size of the buttons inside a toolbar of each size.
      BUTTON_SIZES = { sm: :sm, md: :default, lg: :lg }.freeze

      AGENT_RULES = [
        "table: is the id of the astryx_component_table (selection: true) the bar belongs to; the table needs that id:.",
        "Pass selected_count: the number of rows the table starts with selected, from the same selected: the table gets.",
        "Put the actions in with_start_content, sized :sm. A button that clears the selection takes " \
        "command: \"--clear-selection\" and commandfor: the table's id.",
        "Place the bar yourself, above the table or in a sticky wrapper; it never goes inside the table."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-table-selection-toolbar" do
            register
            value :table, from: :table
            value :count_label, from: :count_template
            value :selected, from: :selected_count
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :bar do
          controller(:"community--astryx-component-table-selection-toolbar") { target :bar }
        end
        on :count do
          controller(:"community--astryx-component-table-selection-toolbar") { target :count }
        end
        on :status do
          controller(:"community--astryx-component-table-selection-toolbar") { target :status }
        end
      end

      renders_one :start_content, doc: "The host's bulk actions, at the start of the bar: sm ghost buttons."
      renders_one :center_content, doc: "Content in the middle of the bar; switches the toolbar to three lanes."

      option :table, :string, required: true, doc: "The id of the table whose selection the bar shows and clears."
      option :selected_count, :integer, default: 0, doc: "How many rows the table starts with selected; the bar is hidden at 0."
      option :label, :string, doc: "The toolbar's accessible name. Default: \"Bulk actions\"."
      option :clear_label, :string, doc: "The clear button's words. Default: \"Unselect All\"."
      option :count_label, :string,
             doc: "The count's words, with %{count} for the number (default \"%{count} selected\"); empty shows no count."
      option :size, :symbol, default: :sm, doc: "sm, md or lg: the toolbar's size; pass the same size to the buttons you add."
      option :variant, :symbol, default: :muted, doc: "The bar's fill: transparent, section or muted."
      option :gap, :float, default: 1, doc: "The gap between the lanes and the controls: a step of the spacing scale."
      option :dividers, ActiveModel::Type::Value.new, default: [], doc: "The sides that draw a 1px rule: any of top, bottom, start, end."

      validates :size, inclusion: { in: Community::AstryxComponentToolbar::Component::SIZES }
      validates :variant, inclusion: { in: Community::AstryxComponentToolbar::Component::VARIANTS }

      part "astryx-component-table-selection-toolbar", "The wrapper: the bar and the status line",
           states: { "data-selected-count" => "the number of rows selected, kept current" }
      part "astryx-component-table-selection-toolbar-bar", "The toolbar's holder, hidden (the attribute) while nothing is selected"
      part "astryx-component-table-selection-toolbar-count", "The count's text, in the end lane"
      part "astryx-component-table-selection-toolbar-status",
           "A visually hidden polite status that speaks the new count, never on load"

      # Runs the block, which fills the lanes, and refuses loose content.
      # @api private
      def before_render
        return if content.blank?

        raise ArgumentError, "astryx_component_table_selection_toolbar puts content in with_start_content or with_center_content"
      end

      # The wrapper: the bar, then the status line.
      # @api private
      def call
        element_tag(:div, safe_join([ bar, status ]), **root_attributes)
      end

      # The wrapper's attributes: the count, as the page has it.
      def root_attributes
        super("data-selected-count" => selected.to_s)
      end

      # The count's template as the controller reads it.
      # @api private
      def count_template = count_label.nil? ? say(:selected_count) : count_label

      # The number of rows selected, never negative.
      # @api private
      def selected = [ selected_count.to_i, 0 ].max

      private

      def bar
        toolbar = Community::AstryxComponentToolbar::Component.new(label: label.presence || say(:bulk_actions), size:, variant:, gap:,
                                                                   dividers: Array(dividers))
        holder = render(toolbar) do |bar|
          bar.with_start_content { start_content.to_s } if start_content?
          bar.with_center_content { center_content.to_s } if center_content?
          bar.with_end_content { safe_join([ count, clear ]) }
          nil
        end
        element_tag(:div, holder, **element_attributes(:bar, { "hidden" => ("hidden" if selected.zero?) }.compact))
      end

      # The count's words with the number grouped as the page's language does.
      def count
        element_tag(:span, count_template.sub(COUNT, helpers.number_with_delimiter(selected)), **element_attributes(:count))
      end

      def clear
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: BUTTON_SIZES.fetch(size), command: "--clear-selection", commandfor: table)) do
          clear_label.presence || say(:clear_all)
        end
      end

      # The polite status the controller writes the new count to.
      def status
        element_tag(:span, "", **element_attributes(:status, { "role" => "status", "aria-live" => "polite", "aria-atomic" => "true" }))
      end

      def say(key) = t("community.astryx_component_table_selection_toolbar.#{key}", default: ENGLISH.fetch(key))
    end
  end
end
