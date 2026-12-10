# frozen_string_literal: true

module Community
  module AstryxComponentList
    # A vertical list: a native <ul> (an <ol> for numbers and letters) of
    # rows with one density, optional dividers, a marker style, an optional
    # header that names the list, and an edge that says where the rows'
    # text, dividers and backgrounds sit against the container around it.
    #
    # The block takes the list: list.item(label:, ...) renders one row, an
    # <li> that is astryx_component_item with the list's density, its start
    # and end content from the item's slots, and href:, button:, selected:
    # and disabled: as the item takes them. With a marker style each row
    # draws the original's bullet (disc, circle, square) or counter
    # (decimal, lower_alpha, lower_roman) before its content; numbers end
    # in a period, line up on their end in tabular figures and hang into
    # the row's inline inset before they push its text. task: :checked or
    # :unchecked draws a read-only checkbox in the marker's place.
    #
    # edge: :padded keeps the text inside each row's padding; :flush drops
    # the rows' inline padding; :outset and :bleed put the text on the
    # heading's line and reach the rows into the padding a container
    # publishes as --astryx-container-padding-* (an Astryx card or
    # section): outset a row's inset past it, bleed to the container's
    # edges with square rows. Without such a container they look padded.
    #
    # Adapted from Astryx's List and ListItem (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/List/List.tsx, ListItem.tsx and ListContext.tsx at
    # v0.7.22. Its reorderable rows, swipe actions, animated layout and
    # interactiveRef are not ported.
    #
    # @example Settings rows under a header, ruled apart
    #   <%= astryx_component_list(header: "Settings", dividers: true) do |list| %>
    #     <%= list.item(label: "Notifications", description: "Push, email, and SMS alerts", href: notifications_path) do |item| %>
    #       <% item.with_start_content { poetry_icon(name: :info) } %>
    #       <% item.with_end_content { poetry_badge(variant: :secondary) { "3 new" } } %>
    #     <% end %>
    #     <%= list.item(label: "Privacy", description: "Manage data sharing preferences", href: privacy_path) %>
    #   <% end %>
    # @example Numbered steps starting at 4
    #   <%= astryx_component_list(list_style: :decimal, start: 4) do |list| %>
    #     <%= list.item(label: "Start building", description: "Use components in your app") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_list

      DENSITIES = Community::AstryxComponentItem::Component::DENSITIES
      EDGES = %i[padded flush outset bleed].freeze
      LIST_STYLES = %i[none disc circle square decimal lower_alpha lower_roman].freeze
      # The styles that count, and so render an <ol>.
      ORDERED = %i[decimal lower_alpha lower_roman].freeze
      TASKS = %i[checked unchecked].freeze

      AGENT_RULES = [
        "Render the rows in the block with list.item(label:, ...); never put another element straight inside the list.",
        "A row's action is list.item's href: or button:; controls in its start and end content stay their own.",
        "header: names the list for assistive technology; give a list without one an aria-label.",
        "edge: :outset or :bleed reaches into an Astryx card's or section's padding; elsewhere it looks padded."
      ].freeze

      requires_content "the rows: list.item(label: ...) for each"

      renders_one :heading, doc: "Rich content above the rows in place of header: (a heading, a label with an icon); it names the list."

      option :density, :symbol, default: :balanced,
                                doc: "The rows' block padding: compact 4px, balanced 8px, spacious 12px (and 12px inline)."
      option :dividers, :boolean, default: false, doc: "Rules a 1px border-colour line under every row but the last, with square rows."
      option :edge, :symbol, default: :padded,
                            doc: "padded, flush, outset or bleed: where the rows' text and backgrounds sit against the container."
      option :header, :string, doc: "Body text above the rows, which names the list."
      option :list_style, :symbol, default: :none,
                                   doc: "none, disc, circle, square, decimal, lower_alpha or lower_roman; the last three render an <ol>."
      option :start, :integer, doc: "The first counter's number (1 by default)."

      validates :density, inclusion: { in: DENSITIES }
      validates :edge, inclusion: { in: EDGES }
      validates :list_style, inclusion: { in: LIST_STYLES }

      part "astryx-component-list", "The <ul> (or <ol> for a counted style) with role=list, its rows the item's <li> rows",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-edge" => { condition: "always", values: EDGES.map(&:to_s) },
             "data-list-style" => { condition: "always", values: LIST_STYLES.map { it.to_s.dasherize } },
             "data-dividers" => "set when dividers: is true",
             "data-astryx-component-list-start" => "set with start:, the name its <style> block is scoped to"
           }
      part "astryx-component-list-wrapper", "With a header, the column holding the header above the list"
      part "astryx-component-list-header", "The header, which the list's aria-labelledby names"
      part "astryx-component-list-marker", "A row's bullet or counter inside the item's marker part",
           states: { "data-marker" => { condition: "always", values: %w[disc circle square decimal lower-alpha lower-roman] } }

      # Reads the block first, which renders the rows and fills the heading,
      # and raises without one.
      # @api private
      def before_render
        ensure_content!
      end

      # The list, after the start's <style> block, inside the header's
      # column when there is a header.
      # @api private
      def call
        rows = content
        list = element_tag(ordered? ? :ol : :ul, rows, **root_attributes)
        parts = safe_join([ start_style, list ].compact)
        return parts unless header?

        element_tag(:div, safe_join([ header_tag, parts ]), **element_attributes(:wrapper))
      end

      # One row: astryx_component_item as an <li> at the list's density,
      # with the list's marker (or a task's checkbox) before its content.
      # The options are the item's (label:, description:, href:, button:,
      # selected:, disabled:, align:); as: and density: are the list's.
      # @param task [Symbol, nil] :checked or :unchecked for a task's read-only checkbox
      # @param options [Hash] astryx_component_item's options
      # @return [ActiveSupport::SafeBuffer] the row
      def item(task: nil, **options, &block)
        task = task&.to_sym
        raise ArgumentError, "astryx_component_list item task: must be one of #{TASKS.inspect}" if task && !TASKS.include?(task)

        kind = task ? :task : marker_kind
        data = (options[:data] || {}).merge(astryx_component_list_marker: kind&.to_s&.dasherize)
        row = Community::AstryxComponentItem::Component.new(**options, as: :li, density:, data: data.compact)
        row.with_marker_content(task ? task_box(task, options[:label]) : marker_tag) if kind
        render(row, &block)
      end

      # The list's attributes: its role, its layout as data, and the header
      # that names it.
      def root_attributes
        attrs = { "role" => "list", "data-density" => density.to_s, "data-edge" => edge.to_s,
                  "data-list-style" => list_style.to_s.dasherize }
        attrs["data-dividers"] = "true" if dividers
        attrs["aria-labelledby"] = header_id if header?
        if counter_start
          attrs["start"] = start.to_s if ordered?
          attrs["data-astryx-component-list-start"] = start.to_s
        end
        super(attrs)
      end

      private

      def ordered? = ORDERED.include?(list_style)

      def marker_kind = list_style == :none ? nil : list_style

      # A header from header: or the heading slot.
      def header? = header.present? || heading?

      def header_id = @header_id ||= "#{poetry_instance_id("astryx-component-list")}-header"

      def header_tag
        element_tag(:div, heading? ? heading.to_s : header, **element_attributes(:header, { "id" => header_id }))
      end

      # The bullet's shape or the counter's box, drawn by the stylesheet.
      def marker_tag
        element_tag(:span, "", **element_attributes(:marker, { "data-marker" => list_style.to_s.dasherize }))
      end

      # The original's task marker: a small read-only checkbox named by the
      # row's label.
      def task_box(task, label)
        render(Community::AstryxComponentCheckboxInput::Component.new(label: label.to_s, checked: task == :checked, size: :sm,
                                                                       label_hidden: true, read_only: true))
      end

      # start: when it moves the counter off 1.
      def counter_start = start.present? && start.to_i != 1 && marker_kind ? start.to_i : nil

      # The counter's first value, scoped to the list. The value is an
      # integer, so nothing a caller passes can close the rule.
      def start_style
        return unless counter_start

        scope = "[data-astryx-component-list-start=\"#{counter_start}\"]"
        sheet = "#{scope} { counter-reset: astryx-component-list #{counter_start - 1}; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- an integer alone
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in (a broadcast rendered in a
      # job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
