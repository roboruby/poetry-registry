# frozen_string_literal: true

module Community
  module CultUiDirectionAwareTabs
    # A dark pill of tabs over a panel that knows which way it is going. A
    # bubble sits behind the chosen tab and springs to the next one; the new
    # panel slides in from that side out of a blur while the old one slides
    # out the other way, and the box under the pill springs to the new
    # panel's height. Tab changes asked for while panels are passing are
    # ignored. Reduced motion swaps the panel and the bubble at once.
    #
    # The tabs are Poetry's Tabs (roles, the arrow keys, Home and End, the
    # panel shown without JavaScript), restyled under the root's class. The
    # pill keeps the original's greys in both schemes: its chosen tab is a
    # bubble drawn with a difference blend over the pill, a look the theme's
    # surfaces would not keep. A host passes its own through the root's
    # custom properties.
    #
    # Adapted from cult-ui's direction-aware-tabs (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example Three tabs
    #   <%= cult_ui_direction_aware_tabs(label: "Plans") do |tabs| %>
    #     <% tabs.with_tab("Monthly") do %>...<% end %>
    #     <% tabs.with_tab("Yearly") do %>...<% end %>
    #     <% tabs.with_tab("Lifetime") do %>...<% end %>
    #   <% end %>
    # @example Square corners and a lighter pill
    #   <%= cult_ui_direction_aware_tabs(rounded: "rounded-[8px]", rounded_inner: "rounded-[5px]",
    #         class: "[--cult-ui-direction-aware-tabs-list:oklch(37.1%_0_0)]") do |tabs| %>
    #     <% tabs.with_tab("Music") do %>...<% end %>
    #     <% tabs.with_tab("Podcasts") do %>...<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_direction_aware_tabs

      # One tab: the words on its trigger and its panel's block.
      Tab = Data.define(:label, :panel)

      AGENT_RULES = [
        "Declare each tab with with_tab(label) and its panel as the block; the first tab is shown at load.",
        "rounded: is a radius class for the pill; rounded_inner: one for the bubble, used only beside rounded:.",
        "The pill's colours are custom properties a class on the root sets: --cult-ui-direction-aware-tabs-list, " \
        "-bubble, -text, -text-hover and -text-active."
      ].freeze

      renders_many :tabs,
                   doc: "One tab: the label on its trigger, and its panel as the block.",
                   renders: lambda { |label, &block|
                     tab_defs << Tab.new(label: label.to_s, panel: block)
                     nil
                   }

      use_stimulus do
        on :root do
          controller :"community--cult-ui-direction-aware-tabs" do
            register
            action :change, on: "poetry:tabs:change"
            action :settle, on: :animationend
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :label, :string, doc: "The tab list's accessible name."
      option :rounded, :string, doc: "A radius class for the pill's corners; rounded-full when blank."
      option :rounded_inner, :string,
             doc: "A radius class for the bubble behind the chosen tab, used only when rounded: is given " \
                  "(the bubble is rounded-full otherwise)."

      part "cult-ui-direction-aware-tabs", "The box round the pill and the panels: it clips the passing panels and " \
                                           "springs to the new panel's height",
           states: {
             "data-direction" => { condition: "the way the last change went: forward to a later tab, backward to an " \
                                              "earlier one", values: %w[forward backward] }
           }
      part "cult-ui-direction-aware-tabs-bubble", "The bubble behind a tab, shown behind the chosen one"

      # Raises without a tab, as Poetry's Tabs does.
      # @api private
      def before_render
        raise ArgumentError, "CultUiDirectionAwareTabs requires at least one with_tab" unless tabs?
      end

      private

      def tab_defs
        @tab_defs ||= []
      end

      # The trigger's words over the bubble that shows behind the chosen tab.
      def trigger_title(tab)
        safe_join([ tag.span("", class: bubble_class, data: { slot: "cult-ui-direction-aware-tabs-bubble" },
                                 aria: { hidden: "true" }), tab.label ])
      end

      # Poetry's Tabs root holds the pill's radius, which the list takes from it.
      def tabs_class = rounded.presence || css(:rounded)

      def bubble_class = class_names(css(:bubble), rounded.present? ? rounded_inner : css(:rounded))
    end
  end
end
