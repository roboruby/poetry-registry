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
    # ibelick), https://github.com/ibelick/motion-primitives. The original
    # takes arbitrary motion variants; the hidden looks here are presets.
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
        "effect: picks the hidden look (fade, slide_up, slide_down, scale, blur); once: keeps it shown after the first reveal."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-in-view" do
            register
            value :once
            value :margin
            value :amount
          end
        end
      end

      option :effect, :symbol, default: :fade, doc: "The hidden look it eases from: fade, slide_up, slide_down, scale or blur."
      option :as, :symbol, default: :div, doc: "The element it renders as."
      option :once, :boolean, default: false, doc: "Stays shown after the first reveal instead of hiding again when it leaves."
      option :duration, :float, default: 0.5, doc: "Seconds the transition takes."
      option :margin, :string, default: "0px", doc: "The viewport margin for the in-view test, in px or %."
      option :amount, :float, default: 0.0, doc: "How much of it (0 to 1) must be visible to count as in view."

      validates :effect, inclusion: { in: EFFECTS }
      validates :as, inclusion: { in: TAGS }
      validates :duration, numericality: { greater_than_or_equal_to: 0 }
      validates :amount, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :margin, format: { with: MARGIN }

      part "motion-primitives-in-view", "The wrapper that eases in",
           states: { "data-hidden" => "while the controller holds it off screen",
                     "data-effect" => "always: the hidden look" },
           vars: { "--motion-primitives-in-view-duration" => "seconds the transition takes" }

      def root_attributes
        attributes = super
        attributes["data-effect"] = effect.to_s.tr("_", "-")
        attributes["style"] = [ "--motion-primitives-in-view-duration: #{format('%g', duration.to_f)}s", attributes["style"] ].compact_blank.join("; ")
        attributes
      end
    end
  end
end
