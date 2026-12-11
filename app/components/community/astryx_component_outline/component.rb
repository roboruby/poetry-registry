# frozen_string_literal: true

module Community
  module AstryxComponentOutline
    # A table of contents for one page: a <nav> landmark, named "Table of
    # contents" by default, listing an href="#id" link for each heading,
    # indented by its level, beside a thin track whose bar marks the active
    # heading and slides to the next one. The server draws the active link
    # (active_id:, else the first) and the bar beside it; the browser places
    # the bar by CSS anchor positioning, so nothing has to measure it.
    #
    # Uncontrolled (no active_id:), the controller follows the scroll of the
    # nearest scrolling ancestor, or of scroll_container:, or the window: the
    # active link is the last heading whose top has passed its resting line
    # (the scroller's top, plus offset:, plus the heading's own
    # scroll-margin-top), the first at the top and the last at the end. A
    # click (or Space) on a link scrolls its heading to that same line,
    # smoothly or at once under reduced motion, pushes its #id onto the
    # address, moves focus to the heading without scrolling, and makes the
    # link active once the scroll settles. With active_id: the outline is
    # controlled: it never follows the scroll, and a host's script sets the
    # controller's active-id value. from: names a container whose h1-h6
    # become the items in the browser, kept up to date as they change.
    #
    # Adapted from Astryx's Outline (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Outline/
    # (Outline.tsx, useScrollSpy.ts, useOutlineFromDOM.ts and types.ts) at
    # v0.7.22. Its touch press feedback and its xstyle, className and style
    # props are not ported.
    #
    # @example A docs page's outline, beside the article it lists
    #   <%= astryx_component_outline(items: [
    #         { id: "overview", label: "Overview", level: 2 },
    #         { id: "installation", label: "Installation", level: 2 },
    #         { id: "configuration", label: "Configuration", level: 3 }
    #       ]) %>
    # @example Built from an article's headings, in a scrolling pane under a 64px header
    #   <%= astryx_component_outline(from: "#guide", scroll_container: "#guide-pane", offset: 64) %>
    # @example Controlled: the host's script owns the active item
    #   <%= astryx_component_outline(items: sections, active_id: "details", density: :compact) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_outline

      DENSITIES = %i[default compact].freeze
      KEYS = %i[id label level].freeze

      AGENT_RULES = [
        "Give items: as a list of hashes { id:, label:, level: }; each id: is the id of a heading on the page.",
        "Or pass from: a CSS selector of the article; its h1-h6 become the items in the browser.",
        "Leave active_id: unset to follow the scroll; set it only when a script of the page owns the active item.",
        "When the article scrolls in its own box beside the outline, pass scroll_container: that box's selector.",
        "Set offset: to the height of a fixed header over the content, so headings land below it.",
        "Listen for community--astryx-component-outline:active-change, :navigate-start and :navigate-end ({ id })."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-outline") do
            register
            value :active_id, from: :active_item_id, if: -> { active_item_id.present? }
            value :controlled, from: :controlled?
            value :offset
            value :scroll_on_click
            value :from, if: -> { from.present? }
            value :scroll_container, if: -> { scroll_container.present? }
            action :click, on: :click
            action :keydown, on: :keydown
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :list do
          controller(:"community--astryx-component-outline") { target :list }
        end
        on :template do
          controller(:"community--astryx-component-outline") { target :template }
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [],
                                                   doc: "The headings, in order: hashes of id: (the heading's id), label: and level: (1 to 6)."
      option :label, :string, doc: "The nav landmark's name; \"Table of contents\" when blank. A caller's aria-label wins."
      option :density, :symbol, default: :default, doc: "default pads each link 8px top and bottom; compact 4px."
      option :active_id, :string, doc: "The active heading's id. Set, the outline is controlled and never follows the scroll."
      option :offset, :integer, default: 0, doc: "The height in px of a fixed header over the top of the scroller: " \
                                                 "headings activate and land that far lower, below their own scroll-margin-top."
      option :scroll_on_click, :boolean, default: true,
                                         doc: "false leaves the scroll to the host: a click still sets the active item, the hash and the events."
      option :from, :string, doc: "A CSS selector of a container whose h1-h6 become the items in the browser, " \
                                  "a heading without an id left out."
      option :scroll_container, :string, doc: "A CSS selector of the element whose scroll the outline follows, " \
                                              "in place of its nearest scrolling ancestor."

      validates :density, inclusion: { in: DENSITIES }
      validates :offset, numericality: { only_integer: true }

      part "astryx-component-outline", "The <nav> landmark: the list, the track and the active bar",
           states: { "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) } }
      part "astryx-component-outline-list", "The <ul role=list> of links, rebuilt in the browser with from:"
      part "astryx-component-outline-item", "One heading's <li role=listitem>"
      part "astryx-component-outline-link", "The heading's href=\"#id\" link, indented by its level",
           states: {
             "data-level" => { condition: "always", values: %w[1 2 3 4 5 6] },
             "data-active" => "the active heading's link, which also carries aria-current=\"location\"",
             "data-astryx-component-outline-id" => { condition: "always - the heading's id, in the controller's events" }
           }
      part "astryx-component-outline-label", "The label, cut with an ellipsis"
      part "astryx-component-outline-track", "The 2px track before the list, aria-hidden"
      part "astryx-component-outline-line", "The track's painted rule"
      part "astryx-component-outline-indicator", "The bar beside the active link, placed on it by CSS anchor positioning"
      part "astryx-component-outline-template", "With from:, the <template> of one item the controller fills for each heading"

      # A strongly right-to-left character (the scripts written right to left).
      RTL = /[\p{Adlam}\p{Arabic}\p{Hebrew}\p{Mandaic}\p{Nko}\p{Samaritan}\p{Syriac}\p{Thaana}؛؜؟ـ‏]/
      # A letter of any script that is not written right to left.
      LTR = /[\p{L}&&[^\p{Adlam}\p{Arabic}\p{Hebrew}\p{Mandaic}\p{Nko}\p{Samaritan}\p{Syriac}\p{Thaana}]]/

      # One heading of items:.
      # @api private
      Entry = Struct.new(:id, :label, :level, keyword_init: true)

      # The nav: the list, then the track and the bar, so the active link
      # comes before the bar that is placed on it.
      # @api private
      def call
        parts = [ element_tag(:ul, safe_join(entries.map { item(_1) }), **element_attributes(:list, { "role" => "list" })) ]
        parts << template if from.present?
        parts << element_tag(:div, element_tag(:span, "", **element_attributes(:line)), **element_attributes(:track, { "aria-hidden" => "true" }))
        parts << element_tag(:span, "", **element_attributes(:indicator, { "aria-hidden" => "true" }))
        element_tag(:nav, safe_join(parts), **root_attributes)
      end

      # The landmark's name and density.
      def root_attributes
        super("aria-label" => label.presence || t("community.astryx_component_outline.label", default: "Table of contents"),
              "data-density" => density.to_s)
      end

      # The id of the item drawn active: active_id:, else the first item's.
      #
      # @return [String, nil]
      def active_item_id
        active_id.presence || entries.first&.id
      end

      # Whether the host owns the active item.
      def controlled? = active_id.present?

      private

      # items: as entries, each hash's keys checked.
      def entries
        @entries ||= read(items)
      end

      def read(list)
        raise ArgumentError, "astryx_component_outline items: must be a list of hashes, for example [{ id: \"intro\", label: \"Introduction\", level: 1 }]" unless list.is_a?(Array)

        list.map do |item|
          given = item.to_h.symbolize_keys
          unknown = given.keys - KEYS
          raise ArgumentError, "astryx_component_outline items take #{KEYS.join(", ")}; not #{unknown.join(", ")}" if unknown.any?
          raise ArgumentError, "astryx_component_outline items need id:, label: and level:" if given[:id].blank? || given[:label].blank? || given[:level].blank?

          Entry.new(id: given[:id].to_s, label: given[:label].to_s, level: given[:level].to_i.clamp(1, 6))
        end
      end

      # One heading's row: its link, active when it is the active item.
      def item(entry)
        attrs = { "href" => "##{entry.id}", "data-level" => entry.level.to_s, "data-astryx-component-outline-id" => entry.id }
        attrs.merge!("data-active" => "", "aria-current" => "location") if entry.id == active_item_id
        dir = direction(entry.label)
        label = element_tag(:span, entry.label, **element_attributes(:label, dir ? { "dir" => dir } : {}))
        element_tag(:li, element_tag(:a, label, **element_attributes(:link, attrs)), **element_attributes(:item, { "role" => "listitem" }))
      end

      # The row the controller copies for each heading with from:.
      def template
        link = element_tag(:a, element_tag(:span, "", **element_attributes(:label)), **element_attributes(:link, { "data-level" => "2" }))
        row = element_tag(:li, link, **element_attributes(:item, { "role" => "listitem" }))
        element_tag(:template, row, **element_attributes(:template))
      end

      # A label cut with an ellipsis keeps its own start: text with no
      # right-to-left letter runs left to right, text all in right-to-left
      # letters right to left, and mixed text follows the page.
      def direction(text)
        return "ltr" unless text.match?(RTL)

        text.match?(LTR) ? nil : "rtl"
      end
    end
  end
end
