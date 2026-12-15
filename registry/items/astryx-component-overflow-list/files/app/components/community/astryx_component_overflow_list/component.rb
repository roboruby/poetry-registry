# frozen_string_literal: true

module Community
  module AstryxComponentOverflowList
    # A row of the host's items that shows as many as fit its width and
    # collapses the rest behind one overflow indicator: a "+3 more" button,
    # a "+3" badge, or a dropdown menu holding the hidden items.
    #
    # list.item { ... } adds an item; list.with_overflow { ... } is the
    # indicator, shown only while something is hidden, after the items (or
    # before them with collapse_from: :start). Inside it,
    # list.overflow_count("+%{count} more") is words the browser draws with
    # the number of hidden items, from an attribute the controller rewrites,
    # so the page's text is the same whatever the row hides; the controller
    # names the button or link round them with the same words.
    # list.row_attributes(index) marks a menu row that stands for item index,
    # shown only while that item is hidden. A small Stimulus controller
    # measures the items on connect and
    # whenever the row or its parent resizes, reserving the indicator's
    # width at its widest count, hides what does not fit and dispatches
    # community--astryx-component-overflow-list:overflow-change with
    # { indexes } each time the hidden set changes (never while nothing has
    # been hidden).
    #
    # Before the controller connects, the server renders every item, the
    # row clipped at its edge, and hides only what max_visible_items: caps
    # (the indicator then shows with that count).
    #
    # Adapted from Astryx's OverflowList (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/OverflowList/OverflowList.tsx and its measurement in
    # hooks/useOverflow.ts and hooks/computeOverflow.ts at v0.7.22. The
    # original renders a hidden copy of every item to measure; here the
    # controller shows every item for the length of one measurement, within
    # one task, so nothing paints in between.
    #
    # @example Five actions and a "+N more" button
    #   <%= astryx_component_overflow_list(gap: 2) do |list| %>
    #     <% %w[Edit Duplicate Share Archive Delete].each do |action| %>
    #       <% list.item { poetry_button(variant: :secondary, size: :sm) { action } } %>
    #     <% end %>
    #     <% list.with_overflow do %>
    #       <%= poetry_button(variant: :ghost, size: :sm) { list.overflow_count("+%{count} more") } %>
    #     <% end %>
    #   <% end %>
    # @example Three actions at most, the rest in a menu
    #   <%= astryx_component_overflow_list(max_visible_items: 3) do |list| %>
    #     <% actions.each { |action| list.item { poetry_button(variant: :secondary, size: :sm) { action } } } %>
    #     <% list.with_overflow do %>
    #       <%= poetry_dropdown_menu(align: :start) do |menu| %>
    #         <% menu.with_trigger(variant: :ghost, size: :sm) { list.overflow_count("+%{count}") } %>
    #         <% actions.each_with_index { |action, index| menu.with_item(**list.row_attributes(index)) { action } } %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_overflow_list

      # The spacing scale's steps, for the gap.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      COLLAPSE_FROM = %i[start end].freeze
      BEHAVIORS = %i[observe_self observe_parent].freeze
      # What overflow_count writes when given no template.
      COUNT = "%{count}"

      AGENT_RULES = [
        "Add each item with list.item { ... }; one block is one item, however much markup it holds.",
        "The indicator is list.with_overflow { ... }: put list.overflow_count(\"+%{count} more\") inside a button, a badge or a menu trigger. " \
        "Give that button no aria-label of your own: the controller names it with the drawn words, count included.",
        "A menu indicator lists every item as a row with list.row_attributes(index); the browser shows only the hidden ones.",
        "Make the indicator a control (a dropdown menu) when people need the hidden items; a count alone only says they exist.",
        "Listen for community--astryx-component-overflow-list:overflow-change ({ indexes }) to feed hidden items into a menu the page already has."
      ].freeze

      requires_content "the items: list.item { ... } for each"

      renders_one :overflow, doc: "The indicator shown while items are hidden: a button, a badge or a dropdown menu, " \
                                  "with list.overflow_count inside for the hidden count."

      use_stimulus do
        on :root do
          controller :"community--astryx-component-overflow-list" do
            register
            value :min_visible, from: :min_visible_items
            value :max_visible, from: :max_visible_items, if: :capped?
            value :max_rows, from: :row_limit
            value :collapse_from, from: :collapse_name
            value :observe_parent, from: :observe_parent?
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :item do
          controller(:"community--astryx-component-overflow-list") { target :item }
        end
        on :overflow do
          controller(:"community--astryx-component-overflow-list") { target :overflow }
        end
        on :count do
          controller(:"community--astryx-component-overflow-list") { target :count }
        end
        on :row do
          controller(:"community--astryx-component-overflow-list") { target :row }
        end
      end

      option :gap, :float, default: 2, doc: "The gap between items: a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10)."
      option :min_visible_items, :integer, default: 0, doc: "Items always shown, even when they do not fit."
      option :max_visible_items, :integer,
             doc: "Items ever shown, even when all fit; the rest go behind the indicator. A smaller value than min_visible_items yields to it."
      option :max_rows, :integer, doc: "Wraps the items across up to this many rows before collapsing the rest. Unset or 1 is one line."
      option :collapse_from, :symbol, default: :end, doc: ":end hides the last items and puts the indicator after; :start hides the first and puts it before."
      option :behavior, :symbol, default: :observe_self,
                                 doc: ":observe_self fits the row's own width; :observe_parent fits its parent's, the row sized by its content."

      validates :gap, inclusion: { in: STEPS }
      validates :collapse_from, inclusion: { in: COLLAPSE_FROM }
      validates :behavior, inclusion: { in: BEHAVIORS }
      validates :min_visible_items, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
      validates :max_visible_items, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
      validates :max_rows, numericality: { only_integer: true, greater_than_or_equal_to: 1 }, allow_nil: true

      part "astryx-component-overflow-list", "The row: a clipped flex line, or rows that wrap with max_rows:",
           states: {
             "data-collapse-from" => { condition: "always", values: COLLAPSE_FROM.map(&:to_s) },
             "data-behavior" => { condition: "always", values: BEHAVIORS.map { _1.to_s.tr("_", "-") } },
             "data-multi-row" => "set when max_rows: is above 1",
             "data-overflowing" => "set while any item is hidden",
             "data-in-flex-row" => "set by the controller when the parent lays the row out in a flex row"
           },
           vars: {
             "--astryx-component-overflow-list-floor" => "The row's minimum width: the fewest items it keeps and the indicator",
             "--astryx-component-overflow-list-preferred" => "In a flex row, the row's width with every item it may show",
             "--astryx-component-overflow-list-max-height" => "With max_rows:, the height of that many rows and their gaps"
           }
      part "astryx-component-overflow-list-item", "One item's box, hidden while it does not fit",
           states: { "data-astryx-component-overflow-list-index" => "always: the item's place in the list, from 0" }
      part "astryx-component-overflow-list-overflow", "The indicator's box, hidden while every item shows"
      part "astryx-component-overflow-list-count", "Words drawn from an attribute with the hidden count; the span holds no text",
           states: { "data-astryx-component-overflow-list-template" => "always: the words, %{count} standing for the number",
                     "data-astryx-component-overflow-list-text" => "always: the words drawn, the number in place; the controller rewrites it" }

      # Runs the block, which adds the items and fills the indicator, and
      # raises without one.
      # @api private
      def before_render
        ensure_content!
        content
        raise ArgumentError, "astryx_component_overflow_list needs at least one list.item" if entries.empty?
      end

      # The row: the indicator first when items collapse from the start,
      # else last.
      # @api private
      def call
        parts = entries.each_with_index.map { |entry, index| item_tag(entry, index) }
        indicator = overflow_tag
        parts = collapse_from == :start ? [ indicator, *parts ] : [ *parts, indicator ] if indicator
        element_tag(:div, safe_join(parts), **root_attributes)
      end

      # One item: the block's markup in its own box. Attributes given (id,
      # class, data, aria) land on the box.
      #
      # @param attributes [Hash] the box's own attributes
      # @return [nil] the item renders inside the row
      def item(**attributes, &block)
        entries << { body: block ? helpers.capture(&block) : "", attributes: attributes.stringify_keys }
        nil
      end

      # Words inside the indicator that read the hidden count: %{count} in
      # the template stands for the number. The span holds no text: its
      # words are drawn from its data-astryx-component-overflow-list-text
      # attribute, which the controller rewrites, so the page's text is the
      # same whatever the row hides. The controller names the button or link
      # round it (aria-label) with its words, unless the host named it.
      #
      # @param template [String] the words, e.g. "+%{count} more"
      # @return [ActiveSupport::SafeBuffer] the span
      def overflow_count(template = COUNT)
        template = template.to_s
        attrs = { "data-astryx-component-overflow-list-template" => template,
                  "data-astryx-component-overflow-list-text" => template.gsub(COUNT, hidden_indexes.size.to_s) }
        element_tag(:span, "", **element_attributes(:count, attrs))
      end

      # The attributes of a menu row that stands for item index: the row
      # shows only while that item is hidden. Splat them into the row
      # (menu.with_item(**list.row_attributes(index)) { ... }).
      #
      # @param index [Integer] the item's place in the list, from 0
      # @return [Hash] the row's attributes
      def row_attributes(index)
        attrs = { "data-astryx-component-overflow-list-index" => index.to_i.to_s }.merge(stimulus_attributes_for(:row))
        return attrs if hidden_indexes.include?(index.to_i)

        attrs.merge("hidden" => true)
      end

      # The root's attributes: the collapsing end, the measuring element and
      # the multi-row flag the stylesheet reads.
      # @api private
      def root_attributes
        attrs = { "data-collapse-from" => collapse_from.to_s, "data-behavior" => behavior.to_s.tr("_", "-") }
        attrs["data-multi-row"] = "" if row_limit > 1
        attrs["data-overflowing"] = "" if hidden_indexes.any?
        super(attrs)
      end

      # The row's classes: the dictionary's, then the gap's step.
      def css(element = nil, **options)
        element ? super : classnames(super, Style::GAP.fetch(STEPS.find { _1 == gap }))
      end

      # The rows the controller fits: 1 unless max_rows: is above it.
      # @api private
      def row_limit = [ max_rows.to_i, 1 ].max

      # The collapsing end as the controller reads it.
      # @api private
      def collapse_name = collapse_from.to_s

      # Whether the controller fits the parent's width.
      # @api private
      def observe_parent? = behavior == :observe_parent

      # Whether max_visible_items: is set.
      # @api private
      def capped? = !max_visible_items.nil?

      private

      def entries = @entries ||= []

      # The items the server hides before the controller connects: those
      # past max_visible_items: (min_visible_items: wins over it), counted
      # from the collapsing end.
      def hidden_indexes
        @hidden_indexes ||= begin
          count = entries.size
          shown = [ [ max_visible_items || count, count ].min, [ min_visible_items.to_i, count ].min ].max
          collapse_from == :start ? (0...(count - shown)).to_a : (shown...count).to_a
        end
      end

      def item_tag(entry, index)
        own = { "data-astryx-component-overflow-list-index" => index.to_s }
        own["hidden"] = true if hidden_indexes.include?(index)
        attrs = entry[:attributes]
        own["class"] = classnames(css(:item), attrs["class"]) if attrs.key?("class")
        element_tag(:div, entry[:body], **element_attributes(:item, attrs.merge(own)))
      end

      def overflow_tag
        return unless overflow?

        attrs = {}
        attrs["hidden"] = true if hidden_indexes.empty?
        element_tag(:div, overflow.to_s, **element_attributes(:overflow, attrs))
      end
    end
  end
end
