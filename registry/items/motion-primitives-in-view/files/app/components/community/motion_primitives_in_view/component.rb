# frozen_string_literal: true

module Community
  module MotionPrimitivesInView
    # A wrapper that eases its content from a hidden look to its own style
    # when it scrolls into view, and back out when it leaves unless once: is
    # set. The server renders the content as it is and reads right without
    # JavaScript; the controller holds it hidden (data-hidden) only while it
    # is off screen, and a CSS transition does the rest. Reduced motion
    # holds nothing.
    #
    # Adapted from Motion-Primitives' in-view (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. effect: names
    # a hidden look; variants: and transition: take the original's own,
    # which the controller plays through poetry-motion's engine.
    #
    # @example A heading that slides up once
    #   <%= motion_primitives_in_view(effect: :slide_up, once: true) { tag.h2("Hello") } %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_in_view

      EFFECTS = %i[fade slide_up slide_down scale blur].freeze
      TAGS = %i[div section article span ul ol li p header footer].freeze
      MARGIN = /\A-?\d+(\.\d+)?(px|%)(\s+-?\d+(\.\d+)?(px|%)){0,3}\z/

      AGENT_RULES = [
        "An entrance for content already on the page: it never hides anything for good, and reads the same without it.",
        "effect: picks the hidden look (fade, slide_up, slide_down, scale, blur); once: keeps it shown after the first reveal.",
        "variants: { hidden:, visible: } and transition: take the original's motion values (opacity, x, y, scale, filter; " \
        "duration, ease, type: \"spring\") in place of effect: and duration:."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-in-view" do
            register
            value :once
            value :margin
            value :amount
            value :variants, from: :variants_json, if: -> { variants.present? }
            value :transition, from: :transition_json, if: -> { variants.present? && transition.present? }
          end
        end
      end

      option :effect, :symbol, default: :fade, doc: "The hidden look it eases from: fade, slide_up, slide_down, scale or blur."
      option :as, :symbol, default: :div, doc: "The element it renders as."
      option :once, :boolean, default: false, doc: "Stays shown after the first reveal instead of hiding again when it leaves."
      option :duration, :float, default: 0.5, doc: "Seconds the transition takes."
      option :margin, :string, default: "0px", doc: "The viewport margin for the in-view test, in px or %."
      option :amount, :float, default: 0.0, doc: "How much of it (0 to 1) must be visible to count as in view."
      option :variants, ActiveModel::Type::Value.new,
             doc: "The original's variants, { hidden: { opacity: 0, y: 100 }, visible: { opacity: 1, y: 0 } }: it starts " \
                  "hidden and runs to visible on entering, back on leaving. Replaces effect: and duration:."
      option :transition, ActiveModel::Type::Value.new,
             doc: "The original's transition for variants:, e.g. { duration: 0.3, ease: \"easeInOut\" } or " \
                  "{ type: \"spring\", bounce: 0.2 }; a variant's own transition: wins."

      validates :effect, inclusion: { in: EFFECTS }
      validates :as, inclusion: { in: TAGS }
      validates :duration, numericality: { greater_than_or_equal_to: 0 }
      validates :amount, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :margin, format: { with: MARGIN }
      validate :motion_shape

      part "motion-primitives-in-view", "The wrapper that eases in",
           states: { "data-hidden" => "while the controller holds it off screen",
                     "data-effect" => "always: the hidden look, or variants when variants: plays" },
           vars: { "--motion-primitives-in-view-duration" => "seconds the transition takes" }

      def root_attributes
        attributes = super
        attributes["data-effect"] = variants.present? ? "variants" : effect.to_s.tr("_", "-")
        attributes["style"] = [ "--motion-primitives-in-view-duration: #{format('%g', duration.to_f)}s", attributes["style"] ].compact_blank.join("; ")
        attributes
      end

      private

      def variants_json = camelized(variants).to_json

      def transition_json = camelized(transition).to_json

      # The original's keys, given in either case: rotate_x is rotateX.
      def camelized(value)
        case value
        when Hash then value.to_h { |key, inner| [ key.to_s.camelize(:lower), camelized(inner) ] }
        when Array then value.map { camelized(_1) }
        else value
        end
      end

      def motion_shape
        unless variants.nil? || (variants.is_a?(Hash) && variants.all? { |key, value| %w[hidden visible].include?(key.to_s) && value.is_a?(Hash) })
          errors.add(:variants, "must be a hash of hidden: and visible:, each a hash of motion values")
        end
        errors.add(:transition, "must be a hash") unless transition.nil? || transition.is_a?(Hash)
      end
    end
  end
end
