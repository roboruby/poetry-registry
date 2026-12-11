# frozen_string_literal: true

module Community
  module AstryxComponentPagination
    # Pagination: a <nav> landmark with ghost chevron buttons for the
    # previous and next page and, between them, what variant: names: page
    # number buttons with ellipses (:pages, the current page on the neutral
    # fill and aria-current="page"), the item range "21–40 of 200" (:count),
    # "Page 5 of 10" (:compact), a radio group of dots (:dots), an editable
    # "Page [n] / 10" box (:input) or nothing (:none). The input variant
    # adds double-chevron buttons for the first and last page, and compact
    # takes them with first_last: true. page_size_options: puts a selector
    # of page sizes before the controls.
    #
    # With path: every page number, previous, next, first and last control
    # is a link to path.call(page) (path.call(page, page_size) when the proc
    # takes two arguments and a page size is set), so each page has its own
    # address; a choice of dot, page box or page size goes to its page's
    # address too. Without path: the controls are buttons: a press moves
    # the current page in the browser and dispatches
    # community--astryx-component-pagination:change with { page }, and a
    # page size choice dispatches :page-size-change with { pageSize }, then
    # the change to page 1. Previous and next stop at the ends, where they
    # stay focusable and refuse the press (aria-disabled), as in the
    # original.
    #
    # Adapted from Astryx's Pagination (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Pagination/Pagination.tsx at v0.7.22 (its
    # generatePageRange is page_range here), with the English from
    # packages/core/locales/en.json.
    #
    # @example Numbered pages, each a link
    #   <%= astryx_component_pagination(page: @page, total_items: @count, page_size: 25,
    #                                    path: ->(page) { orders_path(page:) }) %>
    #
    # @example An item range with a page size selector, moved in the browser
    #   <%= astryx_component_pagination(page: 1, total_items: 350, page_size: 10,
    #                                    page_size_options: [10, 25, 50, 100], variant: :count) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_pagination

      IDENTIFIER = :"community--astryx-component-pagination"
      VARIANTS = %i[pages count compact dots input none].freeze
      SIZES = %i[sm md].freeze
      # The marker for an elided run of pages in page_range.
      GAP = :gap
      # The page a path: is called with to make the address template the
      # dots and the page box fill in the browser.
      MARK = 987_654_321
      # The chevron each end control draws.
      EDGES = { first: :"chevrons-left", previous: :"chevron-left", next: :"chevron-right", last: :"chevrons-right" }.freeze

      # The original's English for each string, the default of its lookup.
      ENGLISH = {
        label: "Pagination", previous: "Go to previous page", next: "Go to next page",
        previous_by: "Go back %{step} pages", next_by: "Go forward %{step} pages",
        first: "Go to first page", last: "Go to last page", go_to_page: "Go to page %{page}",
        go_to_page_input: "Go to page", page_label: "Page", of_total_pages: "/ %{total}",
        page_indicators: "Page indicators", items_per_page: "Items per page",
        count: "%{from}–%{to} of %{total}", page_of_total: "Page %{current} of %{total}",
        page_announce: "Page %{current}"
      }.freeze

      AGENT_RULES = [
        "page: is the current page, from 1; give total_items: (with page_size:) or total_pages:, or more: true when the total is unknown.",
        "path: ->(page) { orders_path(page:) } makes every page control a link; without it the controls are buttons and " \
        "the page moves in the browser, dispatching community--astryx-component-pagination:change with { page }.",
        "variant: is :pages (the default), :count, :compact, :dots, :input or :none; give each pagination on a page its own label:."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :page
            value :total_pages, if: -> { total_pages.present? }
            value :total_items, if: -> { total_items.present? }
            value :page_size, from: :per_page
            value :more
            value :sibling_count, from: :siblings
            value :step, from: :stride
            value :variant
            value :disabled
            value :links, from: :links?
            value :page_url, from: :page_url_template, if: :page_url_template
            value :size_urls, if: -> { links? && size_options.any? }
            value :words
            value :locale, from: :locale_tag
            action :press, on: :click
            action :hold, on: :mousedown
            action :key, on: :keydown
            action :follow, on: :focusin
            action :commit, on: "community--astryx-component-number-input:change"
            action :resize, on: "community--astryx-component-selector:change"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :page, :integer, required: true, doc: "The current page, from 1."
      option :total_items, :integer, doc: "How many items there are; the page count is reckoned from it and page_size:."
      option :total_pages, :integer, doc: "How many pages there are; wins over total_items:."
      option :more, :boolean, default: false, doc: "With no total, whether a page follows the current one (cursor pagination)."
      option :page_size, :integer, doc: "Items on a page (10 when left out)."
      option :page_size_options, ActiveModel::Type::Value.new, default: [].freeze,
                                                               doc: "Page sizes to choose from; shows the page size selector."
      option :variant, :symbol, default: :pages, doc: "What sits between previous and next: pages, count, compact, dots, input or none."
      option :page_label, :string, doc: "The word before the input variant's box (\"Page\")."
      option :first_last, :boolean,
             doc: "Double-chevron first and last buttons: shown in the input variant unless false, in compact only when true."
      option :step, :integer, default: 1, doc: "How many pages previous and next move."
      option :sibling_count, :integer, default: 1, doc: "Page buttons on each side of the current page in the pages variant."
      option :size, :symbol, default: :md, doc: "sm (28px controls) or md (32px)."
      option :disabled, :boolean, default: false, doc: "Dims every control and refuses every press."
      option :label, :string, doc: "The landmark's accessible name (\"Pagination\")."
      option :path, ActiveModel::Type::Value.new,
             doc: "A proc from a page (and the page size) to its address; makes the controls links."

      validates :variant, inclusion: { in: VARIANTS }
      validates :size, inclusion: { in: SIZES }

      part "astryx-component-pagination", "The <nav> landmark: the page size selector, then the row of controls",
           states: {
             "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
             "data-size" => { condition: "always", values: SIZES.map(&:to_s) }
           }
      part "astryx-component-pagination-page-size", "The page size selector's 80px seat"
      part "astryx-component-pagination-list", "The row of controls, which wraps when it does not fit"
      part "astryx-component-pagination-ellipsis", "An elided run of pages, hidden from assistive technology"
      part "astryx-component-pagination-info", "The count or compact text"
      part "astryx-component-pagination-dots", "The dots' radio group"
      part "astryx-component-pagination-dot", "One page's dot, a role=radio button; aria-checked on the current page"
      part "astryx-component-pagination-input-group", "The input variant's word, box and total"
      part "astryx-component-pagination-input-label", "The word before the box"
      part "astryx-component-pagination-input-box", "The page box's seat: 32px, 28px at sm, wider while an entry is refused"
      part "astryx-component-pagination-input-total", "The total after the box (\"/ 10\")"

      # The original's generatePageRange: the pages to show around +current+,
      # with GAP where a run of pages is elided. First and last always show,
      # with +siblings+ pages on each side of the current one, and every
      # row holds the same count of entries (5 + 2 * siblings).
      #
      # @example
      #   page_range(5, 10, 1) # => [1, :gap, 4, 5, 6, :gap, 10]
      #   page_range(1, 10, 1) # => [1, 2, 3, 4, 5, :gap, 10]
      def self.page_range(current, total, siblings)
        slots = 5 + (2 * siblings)
        return (1..total).to_a if total <= slots

        left = [ current - siblings, 1 ].max
        right = [ current + siblings, total ].min
        left_gap = left > 2
        right_gap = right < total - 1
        edge = 3 + (2 * siblings)

        if !left_gap && right_gap
          [ *1..edge, GAP, total ]
        elsif left_gap && !right_gap
          [ 1, GAP, *(total - edge + 1)..total ]
        else
          [ 1, GAP, *left..right, GAP, total ]
        end
      end

      # Nothing renders when there are no items or no pages.
      # @api private
      def render?
        !(total_items && total_items <= 0) && !(total && total <= 0)
      end

      # The landmark, the page size selector and the controls.
      # @api private
      def call
        element_tag(:nav, safe_join([ page_size_selector, controls ].compact), **root_attributes)
      end

      # The landmark's name, variant and size.
      def root_attributes
        super("aria-label" => label.presence || say(:label), "data-variant" => variant.to_s, "data-size" => size.to_s)
      end

      # Items on a page: page_size: as a whole number from 1, else 10.
      # @api private
      def per_page = page_size ? [ page_size, 1 ].max : 10

      # How many page entries a row holds on either side of the current page.
      # @api private
      def siblings = [ sibling_count.to_i, 0 ].max

      # How far previous and next move: step: when it is a whole number from
      # 1, else 1.
      # @api private
      def stride = step.to_i >= 1 ? step.to_i : 1

      # Whether the controls are links.
      # @api private
      def links? = path.respond_to?(:call)

      # The address of the current page size's pages with MARK for the page,
      # which the browser fills for a dot or the page box; nil when path:
      # does not write the page into the address as given.
      # @api private
      def page_url_template
        return @page_url_template if defined?(@page_url_template)

        url = page_url(MARK).to_s if links?
        @page_url_template = url&.include?(MARK.to_s) ? url : nil
      end

      # Page 1's address at each page size, for the selector's choice.
      # @api private
      def size_urls = size_options.to_h { [ it.to_s, page_url(1, it) ] }

      # The words the browser writes, with %{name} for what only it knows.
      # @api private
      def words
        {
          go_to_page: say(:go_to_page, page: "%{page}"), count: say(:count, from: "%{from}", to: "%{to}", total: "%{total}"),
          page_of_total: say(:page_of_total, current: "%{current}", total: "%{total}"),
          page_announce: say(:page_announce, current: "%{current}"), of_total_pages: say(:of_total_pages, total: "%{total}")
        }
      end

      # The locale the browser writes numbers in.
      # @api private
      def locale_tag = I18n.locale.to_s.tr("_", "-")

      # The page sizes offered, as whole numbers from 1.
      # @api private
      def size_options = Array(page_size_options).filter_map { Integer(it, exception: false) }.select(&:positive?)

      private

      def base_id = @base_id ||= html_attributes[:id].presence || poetry_instance_id("astryx-component-pagination")

      # The page count: total_pages:, else reckoned from total_items:; nil
      # when neither is known.
      def total
        return @total if defined?(@total)

        @total = total_pages || (total_items && (total_items.to_f / per_page).ceil)
      end

      # The most pages any offered page size gives, so the browser has a
      # control for each when a smaller size is chosen.
      def most_pages
        return total unless total_pages.nil? && total_items && size_options.any?

        [ total, (total_items.to_f / size_options.min).ceil ].max
      end

      def previous? = page > 1
      def next? = total ? page < total : more

      def first_last?
        return false if total.nil?

        variant == :input ? first_last != false : variant == :compact && first_last == true
      end

      def clamp(target) = total ? target.clamp(1, [ total, 1 ].max) : [ target, 1 ].max

      def size_in_url? = !page_size.nil? || size_options.any?

      # A page's address; a proc that takes two arguments is also given the
      # page size, nil when the pagination sets none.
      def page_url(target, size_given = per_page)
        return path.call(target) if path.arity == 1

        path.call(target, (size_given if size_in_url?))
      end

      def controls
        parts = []
        parts << edge(:first, 1, previous?) if first_last?
        parts << edge(:previous, clamp(page - stride), previous?)
        parts << indicator
        parts << edge(:next, clamp(page + stride), next?)
        parts << edge(:last, total, next?) if first_last?
        element_tag(:div, safe_join(parts.compact), **element_attributes(:list))
      end

      def indicator
        case variant
        when :pages then page_buttons if total
        when :count then info(say(:count, from: delimited(((page - 1) * per_page) + 1), to: delimited(range_end), total: delimited(total_items))) if total_items
        when :compact then info(say(:page_of_total, current: delimited(page), total: delimited(total))) if total
        when :dots then dots if total
        when :input then page_input
        end
      end

      def range_end = total_items ? [ page * per_page, total_items ].min : page * per_page

      # A chevron button with the original's tooltip, which the controller
      # holds shut while the button is disabled.
      def edge(kind, target, available)
        name = edge_name(kind)
        attrs = control_attributes(kind, target, available)
        tooltip = Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: "contents",
                                                     content_class: "astryx-component-tooltip")
        render(tooltip) do |tip|
          tip.with_trigger(variant: :ghost, size: size == :sm ? :"icon-sm" : :icon, label: name, **attrs) do
            render(Poetry::Ui::Icon::Component.new(name: EDGES.fetch(kind), class: chevron_class))
          end
          name
        end
      end

      def edge_name(kind)
        return say(:"#{kind}_by", step: delimited(stride)) if stride > 1 && %i[previous next].include?(kind)

        say(kind)
      end

      def chevron_class = css(size == :sm ? :chevron_sm : :chevron)

      # A control's page and state: a link to its page when it can be used
      # and path: is set, else a button, aria-disabled when it cannot.
      def control_attributes(kind, target, available)
        attrs = { data: { control: kind, page: target } }
        if !available || disabled
          attrs[:"aria-disabled"] = "true"
        elsif links?
          attrs[:href] = page_url(target)
        end
        attrs
      end

      # The pages variant's row: a page button in every entry the row can
      # hold and an ellipsis in each inner entry, so the browser redraws a
      # new window by numbering and showing them. Links never redraw, so
      # they render only what shows.
      def page_buttons
        range = self.class.page_range(page, total, siblings)
        count = links? ? range.size : [ most_pages, 5 + (2 * siblings) ].min
        (0...count).flat_map do |index|
          item = range[index]
          inner = !links? && index.positive? && index < count - 1
          [ (ellipsis(index, item == GAP) if item == GAP || inner), (page_button(index, item) unless links? && item == GAP) ]
        end.compact.then { safe_join(it) }
      end

      def ellipsis(index, shown)
        element_tag(:span, "…", **element_attributes(:ellipsis, { "aria-hidden" => "true", "data-index" => index, "hidden" => (true unless shown) }.compact))
      end

      def page_button(index, item)
        number = item.is_a?(Integer) ? item : nil
        attrs = { data: { control: "page", index:, page: number }.compact }
        attrs[:hidden] = true unless number
        attrs[:label] = say(:go_to_page, page: delimited(number)) if number
        attrs[:"aria-current"] = "page" if number && number == page
        if disabled
          attrs[:"aria-disabled"] = "true"
        elsif links? && number
          attrs[:href] = page_url(number)
        end
        button = Poetry::Ui::Button::Component.new(variant: :ghost, size: size == :sm ? :sm : :default, **attrs)
        render(button) { (number || (index + 1)).to_s }
      end

      def info(text)
        words = render(Community::AstryxComponentText::Component.new(type: :body, size: :sm, color: :secondary)) { text }
        element_tag(:span, words, **element_attributes(:info))
      end

      # One dot per page, the current one checked and the group's one Tab
      # stop; arrows move the focus and the page follows it.
      def dots
        stop = page.between?(1, total) ? page : 1
        buttons = (1..most_pages).map do |number|
          attrs = {
            "type" => "button", "role" => "radio", "data-control" => "dot", "data-page" => number,
            "aria-label" => say(:page_announce, current: delimited(number)), "aria-checked" => (number == page).to_s,
            "tabindex" => number == stop ? "0" : "-1", "aria-disabled" => ("true" if disabled), "hidden" => (true if number > total)
          }
          element_tag(:button, "", **element_attributes(:dot, attrs.compact))
        end
        element_tag(:div, safe_join(buttons), **element_attributes(:dots, { "role" => "radiogroup", "aria-label" => say(:page_indicators) }))
      end

      # "Page [n] / 10": the number input's box alone, named "Go to page" by
      # a hidden label, held between 1 and the last page; disabled with no
      # known total.
      def page_input
        label_id = "#{base_id}-page-label"
        box = Community::AstryxComponentNumberInput::Component.new(
          id: "#{base_id}-page", label: say(:go_to_page_input), labelled_by: label_id, value: page, min: 1, max: total,
          integer_only: true, size:, disabled: disabled || total.nil?
        )
        parts = [
          element_tag(:span, page_label.presence || say(:page_label), **element_attributes(:input_label, { "aria-hidden" => "true" })),
          content_tag(:span, say(:go_to_page_input), id: label_id, hidden: true),
          element_tag(:div, render(box), **element_attributes(:input_box)),
          (element_tag(:span, say(:of_total_pages, total: delimited(total)), **element_attributes(:input_total)) if total)
        ]
        element_tag(:div, safe_join(parts.compact), **element_attributes(:input_group))
      end

      def page_size_selector
        return if size_options.empty?

        selector = Community::AstryxComponentSelector::Component.new(
          id: "#{base_id}-page-size", label: say(:items_per_page), label_hidden: true, options: size_options.map(&:to_s),
          value: per_page.to_s, size:, disabled:
        )
        element_tag(:div, render(selector), **element_attributes(:page_size))
      end

      def delimited(value) = ActiveSupport::NumberHelper.number_to_delimited(value)

      def say(key, **values)
        t("community.astryx_component_pagination.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
