# frozen_string_literal: true

module Community
  module MagicuiTextReveal
    # A tall section whose sentence sticks to the top of the viewport and
    # fills in word by word as the reader scrolls through it. Every word
    # sits over a faint copy of itself; the scroll progress through the
    # section (0 to 1) brings each word from clear to solid in turn. The
    # server renders the sentence fully revealed; the controller ties it
    # to the scroll, and reduced motion leaves it revealed.
    #
    # Adapted from Magic UI's text-reveal (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A statement between two sections
    #   <%= magicui_text_reveal(text: "Magic UI will change the way you design.") %>
    class Component < Poetry::Core::Component
      helper :magicui_text_reveal

      AGENT_RULES = [
        "text: is one sentence, plain; the section is twice the viewport tall so the reader has room to scroll it in.",
        "Pass class: to change the section's height (h-[300vh] reveals more slowly)."
      ].freeze

      use_behavior :scroll_value

      use_stimulus do
        on :root do
          controller :"community--magicui-text-reveal" do
            register
          end
        end
      end

      option :text, :string, required: true, doc: "The sentence that reveals, plain text."

      part "magicui-text-reveal", "The tall section the reader scrolls through",
           vars: { "--magicui-text-reveal-progress" => "how far the reader has scrolled through it, 0 to 1 (1 on the server)",
                   "--magicui-text-reveal-count" => "how many words the sentence has" }
      part "magicui-text-reveal-word", "One word: a faint copy under the copy that fills in",
           vars: { "--magicui-text-reveal-index" => "the word's place in the sentence, from 0" }

      def root_attributes
        super(style: "--magicui-text-reveal-count: #{words.size}")
      end

      private

      def words = @words ||= text.to_s.split
    end
  end
end
