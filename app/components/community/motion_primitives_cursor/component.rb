# frozen_string_literal: true

module Community
  module MotionPrimitivesCursor
    # A custom cursor: whatever the content block holds follows the mouse
    # in place of the system cursor. By default it covers the whole page
    # and the server renders it at the centre of the viewport, where the
    # original starts it. With attach_to_parent: true it covers only its
    # parent element and the server renders it hidden, since no mouse is
    # over anything until the browser says so. spring: makes it trail the
    # mouse on a poetry-motion spring instead of following it exactly, and
    # presence: fades or scales the content in and out as it appears.
    # Each move dispatches community--motion-primitives-cursor:move with
    # the position, where the original takes an onPositionChange callback.
    #
    # Adapted from motion-primitives/cursor (MIT, Copyright (c) 2024 ibelick),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example A cursor over one card
    #   <div class="relative">
    #     <%= poetry_card { "Hover me" } %>
    #     <%= motion_primitives_cursor(attach_to_parent: true) { poetry_icon(name: :"mouse-pointer-2") } %>
    #   </div>
    # @example A trailing bubble that scales in
    #   <%= motion_primitives_cursor(attach_to_parent: true, spring: :gentle, presence: :scale) do %>
    #     <span class="flex size-12 items-center justify-center rounded-full bg-background/40 backdrop-blur">+</span>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_cursor

      SPRINGS = %i[gentle snappy bouncy].freeze
      PRESENCES = %i[none fade scale].freeze

      AGENT_RULES = [
        "Give it a content block: the cursor is whatever the block holds.",
        "With attach_to_parent: true, place it as a child of the element it covers; without it, render it once per page.",
        "The cursor is decoration (aria-hidden): never put information or controls in it.",
        "Listen for community--motion-primitives-cursor:move (detail x, y) where the original passed onPositionChange."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-cursor" do
            register
            value :attach, from: :attach_to_parent
            value :spring, from: :spring_token
          end
        end
      end

      option :attach_to_parent, :boolean, default: false,
                                          doc: "Covers only the parent element, showing while the mouse is over it."
      option :spring, :symbol, doc: "Trails the mouse on a spring (gentle, snappy or bouncy); unset follows it exactly."
      option :presence, :symbol, default: :none, doc: "How the content appears and leaves: none, fade or scale."

      validates :spring, inclusion: { in: SPRINGS }, allow_nil: true
      validates :presence, inclusion: { in: PRESENCES }

      part "motion-primitives-cursor", "The fixed, click-through layer centred on the mouse",
           states: { "data-visible" => "the cursor shows: always page-wide, while the mouse is over the parent when attached" },
           vars: { "--cursor-x" => "the mouse's x in the viewport (the centre until it moves)",
                   "--cursor-y" => "the mouse's y in the viewport (the centre until it moves)" }
      part "motion-primitives-cursor-content", "The content, which appears and leaves as presence: says"

      def spring_token = spring.to_s

      def root_attributes
        super("aria-hidden" => "true", "data-presence" => presence.to_s,
              "data-visible" => (attach_to_parent ? nil : ""))
      end
    end
  end
end
