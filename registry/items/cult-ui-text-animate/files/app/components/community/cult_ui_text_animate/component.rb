# frozen_string_literal: true

module Community
  module CultUiTextAnimate
    # A heading that plays its letters in when the page loads. The server
    # renders the finished heading: an h2 holding the text once, for screen
    # readers, and the letters as aria-hidden spans. type: picks how the
    # letters arrive: :fade_in and :fade_in_up rise out of nothing, :pop_in
    # scales in and rests a tenth larger, :shift_in_up, :whip_in_up and
    # :calm_in_up slide up from behind the heading's clip, and :roll_in and
    # :whip_in rise a word at a time. The motion is CSS keyframes, each
    # letter delayed by a custom property a small Stimulus controller
    # numbers on connect. Reduced motion, and a page with no JavaScript
    # after it has played, show the plain heading.
    #
    # A button anywhere replays it: data-cult-ui-text-animate-for: the id of
    # the heading, or of an element holding several, or a button with
    # commandfor: the heading's id and command: "--replay".
    #
    # Adapted from cult-ui's text-animate (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. As in the
    # original, class: styles the six letter-by-letter types; :roll_in and
    # :whip_in keep their own size.
    #
    # @example The default, letters sliding up
    #   <%= cult_ui_text_animate(text: "Whip In Up") %>
    # @example A word at a time, with a button that plays it again
    #   <%= cult_ui_text_animate(text: "Roll In", type: :roll_in, id: "intro") %>
    #   <%= poetry_button(type: "button", command: "--replay", commandfor: "intro") { "Replay" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_text_animate

      CONTROLLER = :"community--cult-ui-text-animate"
      TYPES = %i[fade_in fade_in_up pop_in shift_in_up roll_in whip_in whip_in_up calm_in_up].freeze
      # The types that group their letters by word.
      WORD_TYPES = %i[roll_in whip_in].freeze

      AGENT_RULES = [
        "text: is the heading's words and type: how the letters arrive; class: styles the six letter-by-letter " \
        "types and is ignored by :roll_in and :whip_in, as in the original.",
        "To replay, give the heading an id: and a button commandfor: that id with command: \"--replay\", or " \
        "data-cult-ui-text-animate-for: the id of the heading or of an element holding several."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :command, on: :command
          end
        end
      end

      option :text, :string, required: true, doc: "The heading's words."
      style :type, default: :whip_in_up, variants: TYPES,
                   doc: "How the letters arrive: fade_in, fade_in_up, pop_in, shift_in_up, roll_in, whip_in, " \
                        "whip_in_up or calm_in_up."

      part "cult-ui-text-animate", "The h2; data-type names the type, data-state is playing while the letters move"
      part "cult-ui-text-animate-text", "The words once, for screen readers"
      part "cult-ui-text-animate-word", "One word of a :roll_in or :whip_in heading, aria-hidden"
      part "cult-ui-text-animate-letter", "One letter, aria-hidden; a space is a no-break space"

      validates :type, inclusion: { in: TYPES }

      def call
        element_tag(:h2, **heading_attributes) do
          safe_join([ element_tag(:span, text, **element_attributes(:text)), *(words? ? words : letters) ])
        end
      end

      private

      def words? = WORD_TYPES.include?(type.to_sym)

      def heading_attributes
        attributes = root_attributes("data-type" => type.to_s, "data-state" => "playing")
        words? ? attributes.merge("class" => css) : attributes
      end

      def words
        text.split(" ").map do |word|
          element_tag(:span, **element_attributes(:word, { "aria-hidden" => "true" })) do
            safe_join(word.each_char.map { |char| letter(char, :word_letter) })
          end
        end
      end

      def letters
        text.each_char.map { |char| letter(char == " " ? " " : char, type.to_sym == :pop_in ? :pop_letter : nil) }
      end

      def letter(char, look)
        attributes = { "data-slot" => "#{root_slot}-letter", "aria-hidden" => "true" }
        attributes["class"] = css(look) if look
        element_tag(:span, char, **attributes)
      end
    end
  end
end
