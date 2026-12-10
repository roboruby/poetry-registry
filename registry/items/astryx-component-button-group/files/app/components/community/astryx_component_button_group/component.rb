# frozen_string_literal: true

module Community
  module AstryxComponentButtonGroup
    # Related buttons joined into one control: Poetry's button group, named
    # by label: (role="group" with that aria-label), its members' inner
    # corners squared, a hairline between them and the outer corners
    # rounded, in a row or a column. The group is one Tab stop: Tab lands on
    # one member, the arrow keys along its orientation move between the
    # members and wrap (Left and Right swap under dir="rtl"), Home and End
    # go to the ends, and the arrows skip a disabled member. elevation:
    # raises the whole group on one shadow. disabled: true dims every member
    # and stops it acting, while the group keeps its Tab stop so a keyboard
    # still finds it.
    #
    # The members go in the block: poetry_button, or poetry_tooltip with a
    # button as its trigger. Each button takes its own variant and size.
    #
    # Adapted from Astryx's ButtonGroup (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/ButtonGroup/ButtonGroup.tsx at v0.7.22, with the
    # grouped button's corners and dividers from Button/Button.tsx and
    # privateAttributes/tooltipDescription.stylex.ts and its focus order
    # from hooks/useListFocus.ts.
    #
    # @example Clipboard actions
    #   <%= astryx_component_button_group(label: "Clipboard actions") do %>
    #     <%= poetry_button(variant: :secondary) { "Copy" } %>
    #     <%= poetry_button(variant: :secondary) { "Cut" } %>
    #     <%= poetry_button(variant: :secondary) { "Paste" } %>
    #   <% end %>
    # @example A split button
    #   <%= astryx_component_button_group(label: "Save options") do %>
    #     <%= poetry_button { "Save" } %>
    #     <%= poetry_button(size: :icon, label: "More ways to save") { poetry_icon(name: :"chevron-down") } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_button_group

      ORIENTATIONS = %i[horizontal vertical].freeze
      ELEVATIONS = %i[none low med high].freeze

      AGENT_RULES = [
        "Members go in the block: poetry_button, or poetry_tooltip with a button as its trigger; never nest a group.",
        "label: names the group for what its buttons act on (\"Clipboard actions\"); it is required.",
        "Give every member the same variant (:secondary for the original's default look) and the same size: " \
        "the group cannot set a size on its buttons."
      ].freeze

      requires_content "its buttons: poetry_button, or poetry_tooltip with a button as its trigger"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-button-group" do
            register
            action :keydown, on: :keydown
            action :repair, on: :focusin
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      option :label, :string, required: true, doc: "The group's accessible name: what its buttons act on."
      option :orientation, :symbol, default: :horizontal, doc: "A row (:horizontal) or a column (:vertical)."
      option :elevation, :symbol, default: :none, doc: "A shadow under the whole group: :none, :low, :med or :high."
      option :disabled, :boolean, default: false,
                                  doc: "Dims every member and stops it acting; the group keeps its one Tab stop."

      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :elevation, inclusion: { in: ELEVATIONS }

      part "astryx-component-button-group", "Poetry's role=group button group, named by label:, " \
                                            "with aria-disabled=\"true\" while it is disabled",
           states: {
             "data-orientation" => { condition: "the join axis", values: ORIENTATIONS.map(&:to_s) },
             "data-elevation" => { condition: "the group's shadow", values: ELEVATIONS.map(&:to_s) }
           }

      # Raises without members.
      # @api private
      def before_render
        ensure_content!
      end

      # Poetry's button group as the root, around the block's buttons.
      # @api private
      def call
        render(Poetry::Ui::ButtonGroup::Component.new(**group_options)) { content }
      end

      # The root's attributes: the name, the shadow and the disabled state
      # under the caller's own.
      def root_attributes
        own = { "aria-label" => label, "data-elevation" => elevation.to_s }
        own["aria-disabled"] = "true" if disabled
        super(own)
      end

      private

      # Poetry's group takes this component's identity, slot, classes,
      # wiring and the host's attributes, and the orientation.
      def group_options
        attrs = root_attributes.except("data-component").transform_keys(&:to_sym)
        { orientation:, identity: self.class.component_title, **attrs }
      end
    end
  end
end
