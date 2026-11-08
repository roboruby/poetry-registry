# frozen_string_literal: true

module Community
  module MotionPrimitivesMagnetic
    # A wrapper that pulls its content toward a fine pointer while the pointer
    # is within range of the content's center, by a share of the distance that
    # grows as the pointer comes closer, and springs it home when the pointer
    # leaves. The pull switches on while the pointer is over the content
    # (area: :self), over its parent (:parent) or anywhere on the page
    # (:global). The server renders the content at rest; touch and reduced
    # motion leave it there.
    #
    # Adapted from Motion-Primitives' magnetic (MIT, Copyright (c) 2024 ibelick),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example A pulled button
    #   <%= motion_primitives_magnetic(intensity: 0.6, range: 120) { poetry_button { "Hover me" } } %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_magnetic

      AREAS = %i[self parent global].freeze
      SPRINGS = %i[gentle snappy bouncy].freeze

      AGENT_RULES = [
        "Wrap one control or a small block; the pull is decoration and never the only cue that something is interactive.",
        "area: parent needs a parent element the pointer can enter, such as a card."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-magnetic", if: :animate do
            register
            value :intensity
            value :range
            value :area
            value :spring
          end
        end
      end

      option :intensity, :float, default: 0.6, doc: "How much of the pointer's distance the content follows."
      option :range, :integer, default: 100, doc: "How close, in pixels, the pointer must be to the content's center."
      option :area, :symbol, default: :self, doc: "What switches the pull on: self, parent or global."
      option :spring, :symbol, default: :bouncy, doc: "The spring the content follows: gentle, snappy or bouncy."
      option :animate, :boolean, default: true, doc: "Turns the pull off; the content renders the same at rest."

      validates :area, inclusion: { in: AREAS }
      validates :spring, inclusion: { in: SPRINGS }

      part "motion-primitives-magnetic", "The wrapper that moves with the pull",
           vars: { "--magnet-x" => "the pull along x, in pixels", "--magnet-y" => "the pull along y, in pixels" }

      # Content is required.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesMagnetic requires a content block" unless content?
      end
    end
  end
end
