# frozen_string_literal: true

module Community
  module CultUiIllustrationCursor
    # A collaborator's cursor: an arrow in the person's colour with their
    # name on a pill after it, drifting gently as if the person were
    # holding the mouse. The arrow points the other way when side: is
    # :right. With delay: the cursor comes in after a short wait, from
    # blurred and transparent to sharp, and starts drifting then. The
    # drift pauses off screen and in a hidden tab, and rests under reduced
    # motion.
    #
    # Adapted from cult-ui's illustration-cursor (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The drift
    # runs on elapsed time, so it moves at the same speed on any screen.
    #
    # @example A cursor placed inside a relative box
    #   <%= cult_ui_illustration_cursor(name: "Jane", color: "#059669", side: :right, class: "left-1/2 top-1/2") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_illustration_cursor

      AGENT_RULES = [
        "name: is required and is the label; color: is any CSS colour and paints the arrow and the pill.",
        "The root is absolutely positioned and ignores the pointer: place it with class: (left, top, bottom) inside a relative box.",
        "side: :right turns the arrow to face the other way and puts the pill after it on that side."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-illustration-cursor" do
            register
          end
        end
        on :float do
          controller(:"community--cult-ui-illustration-cursor") { target :float }
        end
      end

      option :name, :string, doc: "The person's name, written on the pill."
      option :color, :string, default: "#2563eb", doc: "The arrow's and the pill's colour, any CSS colour."
      option :side, :string, default: "left", doc: "Which way the arrow faces: left, or right (mirrored)."
      option :delay, :boolean, default: false, doc: "Bring the cursor in 800 ms after the page loads, from blurred and transparent."

      validates :name, presence: true
      validates :side, inclusion: { in: %w[left right] }

      part "cult-ui-illustration-cursor", "The cursor, absolutely positioned and ignoring the pointer"
      part "cult-ui-illustration-cursor-float", "The arrow and the pill, which drift and fade in"
      part "cult-ui-illustration-cursor-glyph", "The arrow, hidden from assistive technology"
      part "cult-ui-illustration-cursor-label", "The pill holding the name"

      private

      def float_attributes = delay ? { "data-delayed" => "" } : {}

      def root_style = "--cult-ui-illustration-cursor-color: #{color}"
    end
  end
end
