# frozen_string_literal: true

module Community
  module CultUiHaloTabs
    # Tabs with a gradient indicator that glides to the chosen tab: a two
    # pixel underline under a ruled list (variant: :underline), or a frosted
    # pill whose chosen tab sits on a lit capsule (variant: :pill). The tabs
    # are Poetry's Tabs (roles, the arrow keys, Home and End, the panel shown
    # without JavaScript); this item draws the list and the triggers, and one
    # indicator that a small controller places over the chosen trigger. Until
    # that controller has placed it, the chosen trigger draws the same look
    # itself, so the first paint already has a selection.
    #
    # Adapted from cult-ui's halo-tabs (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example Underline tabs
    #   <%= cult_ui_halo_tabs(label: "Account") do |tabs| %>
    #     <% tabs.with_tab("Overview") do %>Project summary.<% end %>
    #     <% tabs.with_tab("Usage") do %>API volume.<% end %>
    #     <% tabs.with_tab("Billing") do %>Invoices.<% end %>
    #   <% end %>
    # @example Pill tabs, the second one chosen
    #   <%= cult_ui_halo_tabs(variant: :pill, label: "View", default: "code") do |tabs| %>
    #     <% tabs.with_tab("Design", value: "design") do %>Tokens and spacing.<% end %>
    #     <% tabs.with_tab("Code", value: "code") do %>Props for each part.<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_tabs

      VARIANTS = %i[underline pill].freeze

      # One tab: the words on its trigger, its value, and its panel's block.
      Tab = Data.define(:label, :value, :disabled, :panel)

      AGENT_RULES = [
        "Declare each tab with with_tab(label, value:) and its panel as the block; value: defaults to the tab's " \
        "position and default: names the tab shown at load.",
        "variant: is :underline (a ruled list) or :pill (a frosted capsule); the gradient indicator is the " \
        "original's colours in both schemes."
      ].freeze

      renders_many :tabs,
                   doc: "One tab: the label on its trigger, an optional value: and disabled:, and its panel as " \
                        "the block.",
                   renders: lambda { |label, value: nil, disabled: false, &block|
                     tab_defs << Tab.new(label: label.to_s, value: (value || tab_defs.size).to_s,
                                         disabled: disabled, panel: block)
                     nil
                   }

      use_stimulus do
        on :root do
          controller :"community--cult-ui-halo-tabs" do
            register
            action :change, on: "poetry:tabs:change"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :variant, :symbol, default: :underline,
                                doc: "underline is a ruled list with a two pixel gradient line; pill is a frosted " \
                                     "capsule with a lit pill."
      option :label, :string, doc: "The tab list's accessible name."
      option :default, :string, doc: "The value of the tab shown at load; the first enabled tab when blank."

      validates :variant, inclusion: { in: VARIANTS }

      part "cult-ui-halo-tabs", "The root: Poetry's tabs and the indicator over them",
           states: {
             "data-variant" => { condition: "always - variant:", values: VARIANTS.map(&:to_s) },
             "data-placed" => "the controller has placed the indicator over the chosen trigger"
           }
      part "cult-ui-halo-tabs-indicator", "The gradient indicator, placed over the chosen trigger"
      part "cult-ui-halo-tabs-fill", "The pill's lit capsule (pill only)"
      part "cult-ui-halo-tabs-tint", "The pill's multiplied gradient (pill only)"
      part "cult-ui-halo-tabs-glow", "The pill's blurred glow strip (pill only)"

      # Raises without a tab, as Poetry's Tabs does.
      # @api private
      def before_render
        raise ArgumentError, "CultUiHaloTabs requires at least one with_tab" unless tabs?
      end

      def root_attributes
        super("data-variant" => variant.to_s)
      end

      private

      def tab_defs
        @tab_defs ||= []
      end

      def pill? = variant == :pill

      # The underline is Poetry's line list; the pill is its capsule.
      def tabs_variant = pill? ? :default : :line

      def indicator_attributes
        { class: css(:indicator), data: { slot: "cult-ui-halo-tabs-indicator" }, aria: { hidden: "true" } }
      end
    end
  end
end
