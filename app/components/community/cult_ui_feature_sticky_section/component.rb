# frozen_string_literal: true

module Community
  module CultUiFeatureStickySection
    # A row with a sticky list of section triggers beside a column of
    # panels. The trigger of the section in view is marked active (a
    # primary pill, data-state="active" and aria-current), scrolling the
    # page moves the mark to the panel most in view, and a click on a
    # trigger marks its section at once and scrolls its panel to the top of
    # the window. The server renders the active trigger from value:; the
    # controller keeps it current as the page scrolls and dispatches
    # community--cult-ui-feature-sticky-section:change with the index.
    #
    # Adapted from cult-ui's feature-sticky-section (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a set of parts (root, list, item, trigger, content, panel) a page
    # lays out itself; this is one component with a section slot that draws
    # the arrangement its demo builds.
    #
    # @example Three sections, the second active on load
    #   <%= cult_ui_feature_sticky_section(value: 1) do |sticky| %>
    #     <% sticky.with_section(title: "Overview") { "The first section." } %>
    #     <% sticky.with_section(title: "Details") { "The second section." } %>
    #     <% sticky.with_section(title: "Summary") { "The third section." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_feature_sticky_section

      IDENTIFIER = "community--cult-ui-feature-sticky-section"

      AGENT_RULES = [
        "Sections via with_section(title:) { body }; the title names the trigger and heads the panel, the block is the panel's content.",
        "value: is the index of the section marked active on load (0 by default); the controller moves it as the page scrolls.",
        "Panels are at least 50vh tall. Set the custom property --cult-ui-feature-sticky-section-panel-min-height " \
        "(for example with a class [--cult-ui-feature-sticky-section-panel-min-height:400px]) where the page has no viewport height to measure, as in a frame.",
        "Listen for community--cult-ui-feature-sticky-section:change (detail.index) to follow the active section."
      ].freeze

      REQUIRED_SLOTS = { section: "at least one section" }.freeze

      renders_many :sections,
                   doc: "One section: title: (the trigger's words and the panel's heading); the block is the panel's content; " \
                        "class: lands on the panel.",
                   renders: lambda { |title:, **attrs, &block|
                     entries << { title: title, attrs: attrs, body: block }
                     nil
                   }

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :value, from: :active_index
          end
        end
        on :trigger do
          controller(IDENTIFIER.to_sym) do
            target :trigger
            action :show, on: :click
          end
        end
        on :panel do
          controller(IDENTIFIER.to_sym) { target :panel }
        end
      end

      option :value, :integer, default: 0, doc: "The index of the section marked active on load."

      part "cult-ui-feature-sticky-section", "The row: the list's column and the panels' column",
           vars: { "--cult-ui-feature-sticky-section-panel-min-height" => "the panels' minimum height, 50vh by default" }
      part "cult-ui-feature-sticky-section-aside", "The column holding the sticky list"
      part "cult-ui-feature-sticky-section-list", "The sticky list of triggers"
      part "cult-ui-feature-sticky-section-item", "One list item",
           states: { "data-state" => { condition: "always", values: %w[active inactive] } }
      part "cult-ui-feature-sticky-section-trigger", "The button that scrolls to a panel; aria-current is true on the active one",
           states: { "data-state" => { condition: "always", values: %w[active inactive] } }
      part "cult-ui-feature-sticky-section-content", "The column of panels"
      part "cult-ui-feature-sticky-section-panel", "One section's card",
           states: { "data-index" => "the section's index" }
      part "cult-ui-feature-sticky-section-title", "The panel's heading"
      part "cult-ui-feature-sticky-section-body", "The panel's content, in muted text"

      # Enforces at least one section.
      # @api private
      def before_render
        raise ArgumentError, "CultUiFeatureStickySection requires at least one with_section" unless sections?
      end

      # The index the server marks active: value:, kept inside the sections.
      # @api private
      def active_index
        value.to_i.clamp(0, [ entries.size - 1, 0 ].max)
      end

      # The list of triggers.
      # @api private
      def trigger_list
        element_tag(:ul, **element_attributes(:list)) do
          safe_join(entries.each_with_index.map { |entry, index| trigger_item(entry, index) })
        end
      end

      # The column of panels.
      # @api private
      def panel_column
        element_tag(:div, **element_attributes(:content)) do
          safe_join(entries.each_with_index.map { |entry, index| panel_tag(entry, index) })
        end
      end

      private

      # The sections in declaration order.
      def entries
        @entries ||= []
      end

      def state(index) = index == active_index ? "active" : "inactive"

      def trigger_item(entry, index)
        element_tag(:li, **element_attributes(:item, { "data-state" => state(index) })) do
          button = { "type" => "button", "data-state" => state(index), "data-index" => index.to_s,
                     "aria-current" => (index == active_index ? "true" : nil) }.compact
          element_tag(:button, entry[:title], **element_attributes(:trigger, button))
        end
      end

      def panel_tag(entry, index)
        attrs = entry[:attrs].transform_keys(&:to_s)
        classes = [ css(:panel), attrs.delete("class") ].compact.join(" ")
        element_tag(:div, **element_attributes(:panel, attrs.merge("data-index" => index.to_s, "class" => classes))) do
          safe_join([
            element_tag(:h3, entry[:title], **element_attributes(:title)),
            element_tag(:div, **element_attributes(:body)) { entry[:body] ? capture(&entry[:body]) : "" }
          ])
        end
      end
    end
  end
end
