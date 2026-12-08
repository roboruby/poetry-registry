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
    # variants: and transition: take the original's own presence (the
    # engine runs the content from initial to animate, and to exit as it
    # leaves), and spring_config: the original's springConfig, which the
    # server turns into the spring's stiffness, damping and mass.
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
        "Listen for community--motion-primitives-cursor:move (detail x, y) where the original passed onPositionChange.",
        "variants: { initial:, animate:, exit: } with transition:, and spring_config: { stiffness:, damping: } or " \
        "{ bounce:, duration: }, take the original's own motion values in place of presence: and spring:."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-cursor" do
            register
            value :attach, from: :attach_to_parent
            value :spring, from: :spring_token
            value :variants, from: :variants_json, if: -> { variants.present? }
            value :transition, from: :transition_json, if: -> { variants.present? && transition.present? }
          end
        end
      end

      option :attach_to_parent, :boolean, default: false,
                                          doc: "Covers only the parent element, showing while the mouse is over it."
      option :spring, :symbol, doc: "Trails the mouse on a spring (gentle, snappy or bouncy); unset follows it exactly."
      option :presence, :symbol, default: :none, doc: "How the content appears and leaves: none, fade or scale."
      option :variants, ActiveModel::Type::Value.new,
             doc: "The original's presence variants, { initial: { scale: 0.3, opacity: 0 }, animate: { scale: 1, opacity: 1 }, " \
                  "exit: { scale: 0.3, opacity: 0 } }, in its keys (height: \"auto\" too). Replaces presence:."
      option :transition, ActiveModel::Type::Value.new,
             doc: "The original's transition for variants:, e.g. { ease: \"easeInOut\", duration: 0.15 } or " \
                  "{ type: \"spring\", duration: 0.3, bounce: 0.1 }."
      option :spring_config, ActiveModel::Type::Value.new,
             doc: "The original's springConfig for following the mouse: { stiffness:, damping:, mass: } or " \
                  "{ bounce:, duration: } (0.8 s when left out). Replaces spring:."

      validates :spring, inclusion: { in: SPRINGS }, allow_nil: true
      validates :presence, inclusion: { in: PRESENCES }
      validate :motion_shape

      part "motion-primitives-cursor", "The fixed, click-through layer centred on the mouse",
           states: { "data-visible" => "the cursor shows: always page-wide, while the mouse is over the parent when attached",
                     "data-gone" => "with variants:, the content has run its exit and is hidden" },
           vars: { "--cursor-x" => "the mouse's x in the viewport (the centre until it moves)",
                   "--cursor-y" => "the mouse's y in the viewport (the centre until it moves)" }
      part "motion-primitives-cursor-content", "The content, which appears and leaves as presence: says"

      # The spring's token, or spring_config:'s own numbers as "stiffness damping mass".
      def spring_token
        return spring.to_s if spring_config.blank?

        config = camelized(spring_config)
        mass = config.fetch("mass", 1).to_f
        if %w[stiffness damping mass].any? { config.key?(_1) }
          [ config.fetch("stiffness", 100), config.fetch("damping", 10), mass ].map { _1.to_f.round(4) }.join(" ")
        else
          stiffness, damping = find_spring(config.fetch("duration", 0.8).to_f, config.fetch("bounce", 0.3).to_f)
          [ stiffness, damping, 1.0 ].map { _1.round(4) }.join(" ")
        end
      end

      def root_attributes
        super("aria-hidden" => "true", "data-presence" => variants.present? ? "variants" : presence.to_s,
              "data-visible" => (attach_to_parent ? nil : ""), "data-gone" => (attach_to_parent && variants.present? ? "" : nil))
      end

      private

      def variants_json = camelized(variants).to_json

      def transition_json = camelized(transition).to_json

      # The original's keys, given in either case: visual_duration is visualDuration.
      def camelized(value)
        case value
        when Hash then value.to_h { |key, inner| [ key.to_s.camelize(:lower), camelized(inner) ] }
        when Array then value.map { camelized(_1) }
        else value
        end
      end

      # Stiffness and damping for a spring that settles in duration seconds
      # with this bounce, found as the original's spring finds them: a few
      # Newton steps on the envelope of its swing.
      def find_spring(duration, bounce)
        ratio = (1 - bounce).clamp(0.05, 1.0)
        duration = duration.clamp(0.01, 10.0)
        safe = 0.001
        if ratio < 1
          root = Math.sqrt(1 - ratio**2)
          envelope = ->(f) { safe - (ratio / root) * Math.exp(-f * ratio * duration) }
          slope = lambda do |f|
            factor = -envelope.(f) + safe > 0 ? -1 : 1
            factor * (-(ratio**2) * f**2 * duration * Math.exp(-f * ratio * duration)) / (f**2 * root)
          end
        else
          envelope = ->(f) { -safe + Math.exp(-f * duration) * (f * duration + 1) }
          slope = ->(f) { Math.exp(-f * duration) * -f * duration**2 }
        end
        frequency = 5 / duration
        11.times { frequency -= envelope.(frequency) / slope.(frequency) }
        return [ 100.0, 10.0 ] unless frequency.finite? && frequency.positive?

        stiffness = frequency**2
        [ stiffness, ratio * 2 * Math.sqrt(stiffness) ]
      end

      def motion_shape
        unless variants.nil? || (variants.is_a?(Hash) && variants.all? { |key, value| %w[initial animate exit].include?(key.to_s) && value.is_a?(Hash) })
          errors.add(:variants, "must be a hash of initial:, animate: and exit:, each a hash of motion values")
        end
        errors.add(:transition, "must be a hash") unless transition.nil? || transition.is_a?(Hash)
        errors.add(:spring_config, "must be a hash") unless spring_config.nil? || spring_config.is_a?(Hash)
      end
    end
  end
end
