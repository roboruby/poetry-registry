# frozen_string_literal: true

module Community
  module MotionPrimitivesTilt
    # A wrapper that leans its content in 3D toward a fine pointer, by up to
    # rotation_factor degrees on each axis, and springs it back flat when the
    # pointer leaves. reverse: flips the lean. The lean is Poetry's own tilt
    # card motion; the server renders the content flat, and touch, coarse
    # pointers and reduced motion leave it that way.
    #
    # Adapted from Motion-Primitives' tilt (MIT, Copyright (c) 2024 ibelick),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example A tilting card
    #   <%= motion_primitives_tilt(rotation_factor: 8, reverse: true) do %>
    #     <div class="rounded-xl border bg-card p-4">...</div>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_tilt

      SPRINGS = %i[gentle snappy bouncy].freeze

      AGENT_RULES = [
        "Never put a popover, menu, select, combobox, tooltip or hover card trigger inside a tilt: " \
        "the tilted layer becomes the containing block for their fixed-position panels.",
        "The lean is decoration: nothing inside may depend on it, and the content reads the same flat."
      ].freeze

      requires_content "the surface that tilts, a card most often"

      option :rotation_factor, :integer, default: 15, doc: "The largest lean on each axis, in degrees (1 to 30)."
      option :reverse, :boolean, default: false, doc: "Leans the other way: toward the pointer instead of away."
      option :spring, :symbol, default: :bouncy, doc: "The spring the lean follows: gentle, snappy or bouncy."
      option :animate, :boolean, default: true, doc: "Turns the lean off; the content renders the same flat."

      validates :spring, inclusion: { in: SPRINGS }

      part "motion-primitives-tilt", "The wrapper; data-reverse flips the lean of the tilt card inside",
           states: { "data-reverse" => "the lean is reversed" }

      def before_render
        ensure_content!
      end

      def call
        tag.div(**root_attributes, "data-reverse" => (reverse ? "true" : nil)) do
          render(Poetry::Motion::TiltCard::Component.new(max: rotation_factor, spring:, animate:)) { content }
        end
      end
    end
  end
end
