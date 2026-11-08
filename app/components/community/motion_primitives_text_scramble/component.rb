# frozen_string_literal: true

module Community
  module MotionPrimitivesTextScramble
    # Text that scrambles through random characters and settles into its own
    # from the first letter to the last. The server renders the finished text
    # (spaces stay spaces); the controller runs the scramble in the browser on
    # load and whenever its scramble action is called.
    #
    # Adapted from motion-primitives' text-scramble (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A heading that scrambles in
    #   <%= motion_primitives_text_scramble(text: "Welcome back", as: :h2, class: "text-2xl font-semibold") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_scramble

      TAGS = %i[p span div h1 h2 h3 h4 h5 h6].freeze
      DEFAULT_CHARACTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

      AGENT_RULES = [
        "text: is the finished text; duration: is seconds for the whole run and speed: seconds between frames.",
        "trigger: false renders the text still; the scramble action on the controller runs it on demand."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-text-scramble" do
            register
            value :duration
            value :speed
            value :characters
            value :trigger
          end
        end
      end

      option :text, :string, required: true, doc: "The finished text."
      option :as, :symbol, default: :p, doc: "The tag: p, span, div or h1 to h6."
      option :duration, :float, default: 0.8, doc: "Seconds the whole scramble takes."
      option :speed, :float, default: 0.04, doc: "Seconds between frames."
      option :characters, :string, default: DEFAULT_CHARACTERS, doc: "The characters the scramble draws from."
      option :trigger, :boolean, default: true, doc: "Scramble when the page loads."

      validates :as, inclusion: { in: TAGS }

      part "motion-primitives-text-scramble", "The text element"
    end
  end
end
