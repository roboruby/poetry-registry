# frozen_string_literal: true

module Community
  module MotionPrimitivesToolbarExpandable
    # A row of icon buttons whose panel grows up out of the toolbar:
    # pressing a button opens the panel on that button's content, pressing
    # another swaps the content while the panel eases to its new height,
    # and pressing the same button again, Escape or a press outside shrinks
    # it shut. The panel is exactly as wide as the button row. The server
    # renders the closed toolbar (or, with active:, the panel open on one
    # item); the controller runs the height change as a CSS transition and
    # reduced motion opens and closes at once.
    #
    # Adapted from motion-primitives/toolbar-expandable (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives. The React
    # version hard-codes four items and measures the content with
    # react-use-measure under a motion spring; here each item is a with_item
    # slot (label:, icon:, and its panel as the block), the menu's measured
    # width is a w-0 min-w-full panel, and the spring is a 250 ms height
    # transition.
    #
    # @example A profile and inbox toolbar
    #   <%= motion_primitives_toolbar_expandable do |toolbar| %>
    #     <% toolbar.with_item(label: "User", icon: :user) do %>
    #       <span>Ibelick</span>
    #     <% end %>
    #     <% toolbar.with_item(label: "Messages", icon: :"message-circle") do %>
    #       You have 3 new messages.
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_toolbar_expandable

      CONTROLLER = :"community--motion-primitives-toolbar-expandable"

      AGENT_RULES = [
        "Each with_item takes label: (the button's accessible name), icon: (a lucide name) and a block, the panel " \
        "shown above the toolbar while that button is active.",
        "active: names the item (its label) the server renders open; the toolbar is closed otherwise.",
        "Position the toolbar with class: (absolute bottom-8, fixed, ...); the panel always matches the button row's width."
      ].freeze

      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      renders_many :items,
                   doc: "One toolbar button: label: (its accessible name), icon: (a lucide name); the block is the " \
                        "panel it opens.",
                   renders: lambda { |label:, icon:, &block|
                     entries << { label: label, icon: icon, body: block }
                     nil
                   }

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :panel do
          controller(CONTROLLER) { target :panel }
        end
        on :inner do
          controller(CONTROLLER) { target :inner }
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
        on :trigger do
          controller CONTROLLER do
            target :trigger
            action :toggle, on: :click
          end
        end
      end

      option :active, :string, doc: "The label of the item rendered open; blank renders the toolbar closed."

      part "motion-primitives-toolbar-expandable", "The bordered toolbar: the panel above, the button row below",
           states: { "data-open" => "a panel is showing", "data-closed" => "only the buttons show" }
      part "motion-primitives-toolbar-expandable-panel", "The clipping panel whose height eases open and shut",
           states: { "data-ending-style" => "shrinking shut (fades out)" }
      part "motion-primitives-toolbar-expandable-inner", "The padded box the panel measures"
      part "motion-primitives-toolbar-expandable-content", "One item's panel content; only the active one shows"
      part "motion-primitives-toolbar-expandable-menu", "The row of icon buttons"
      # The icon buttons keep Poetry Button's own data-slot (button), aria-expanded while their panel shows.

      def before_render
        raise ArgumentError, "MotionPrimitivesToolbarExpandable requires at least one with_item" unless items?
      end

      def root_attributes = super({ "data-#{open? ? 'open' : 'closed'}" => "" })

      private

      def entries = @entries ||= []
      def open? = entries.any? { |entry| active?(entry) }
      def active?(entry) = active.present? && entry[:label].to_s == active.to_s
      def instance_id = @instance_id ||= poetry_instance_id("motion-primitives-toolbar-expandable")
      def content_id(index) = "#{instance_id}-content-#{index}"

      def panel_attributes
        attributes = {}
        attributes["hidden"] = true unless open?
        element_attributes(:panel, attributes)
      end

      def content_attributes(entry, index)
        attributes = { "id" => content_id(index), "role" => "region", "aria-label" => entry[:label] }
        attributes["hidden"] = true unless active?(entry)
        element_attributes(:content, attributes)
      end

      def entry_body(entry) = entry[:body] ? capture(&entry[:body]) : ""

      # The icon button, a ghost Poetry Button wired to toggle its panel.
      def trigger_button(entry, index)
        wiring = stimulus_attributes_for(:trigger).merge(
          "aria-expanded" => active?(entry).to_s, "aria-controls" => content_id(index)
        )
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :icon, label: entry[:label],
                                                 class: css(:trigger), **wiring)) do
          helpers.poetry_icon(name: entry[:icon].to_sym, class: css(:icon))
        end
      end
    end
  end
end
