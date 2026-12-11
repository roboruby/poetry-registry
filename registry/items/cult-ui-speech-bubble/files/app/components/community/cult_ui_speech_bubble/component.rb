# frozen_string_literal: true

module Community
  module CultUiSpeechBubble
    # A speech bubble: a pill in the foreground colour holding a line of
    # text, a small curved tail at its lower right edge that turns down to
    # the right, and a pulsing block after the text like a cursor waiting
    # for the next letter. The block is the text. The cursor shows from the
    # medium breakpoint up and stops pulsing under reduced motion (the
    # visitor's setting, or data-motion="reduce" on the html element, unless
    # data-motion="full").
    #
    # Adapted from cult-ui's speech-bubble (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A bubble with the cursor, and one without
    #   <%= cult_ui_speech_bubble { "Hello, how are you?" } %>
    #   <%= cult_ui_speech_bubble(show_cursor: false) { "No cursor variant" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_speech_bubble

      TAIL_PATH = "M44 0H0V0C0 24.8528 20.1472 45 45 45H53V45C47.1396 36.535 44 26.4842 44 16.1886V0Z"

      AGENT_RULES = [
        "The block is the bubble's words, kept short; it renders inside an h1, so a page with its own h1 passes it no heading.",
        "show_cursor: false drops the pulsing block after the text."
      ].freeze

      option :show_cursor, :boolean, default: true, doc: "The pulsing block after the text."

      part "cult-ui-speech-bubble", "The bubble's outer box, with the right margin that leaves room for the tail"
      part "cult-ui-speech-bubble-body", "The pill, in the foreground colour"
      part "cult-ui-speech-bubble-tail", "The curved tail at the pill's lower right edge; hidden from assistive technology"
      part "cult-ui-speech-bubble-text", "The words, in the page's background colour"
      part "cult-ui-speech-bubble-cursor", "The pulsing block after the words, from the medium breakpoint up"

      # The tail: an SVG with one path in the foreground colour.
      # @api private
      def tail
        attrs = { "aria-hidden" => "true", "focusable" => "false", "fill" => "none", "width" => 53, "height" => 45,
                  "viewBox" => "0 0 53 45", "xmlns" => "http://www.w3.org/2000/svg" }
        element_tag(:svg, element_tag(:path, "", **element_attributes(:tail_path, { "d" => TAIL_PATH })),
                    **element_attributes(:tail, attrs))
      end
    end
  end
end
