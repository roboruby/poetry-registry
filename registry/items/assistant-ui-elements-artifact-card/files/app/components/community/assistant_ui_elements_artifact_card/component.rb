# frozen_string_literal: true

module Community
  module AssistantUiElementsArtifactCard
    # A generated document as a tangible object: a paper card with a
    # file-text tile, the title, and a meta line. While generating: is true
    # the tile pulses and "Writing · N words" shimmers; once the server
    # renders it finished, the meta line fades in. The card lifts a pixel
    # on hover and presses on click, and an arrow appears on hover. It is a
    # div, not a link.
    #
    # Adapted from assistant-ui's elements-artifact-card (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the paper surface, the mono
    # type and the shimmering label.
    #
    # @example A finished card
    #   <%= assistant_ui_elements_artifact_card(title: "Q3 launch plan", meta: "Document · 1,240 words · v3") %>
    # @example Still being written
    #   <%= assistant_ui_elements_artifact_card(title: "Q3 launch plan", meta: "", generating: true, words: 412) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_artifact_card

      AGENT_RULES = [
        "The server sets generating: and words:; replace the card by Turbo Stream when the document is done.",
        "The card is a div; put a link around it in the host if it should open the document."
      ].freeze

      option :title, :string, required: true, doc: "The document's title."
      option :meta, :string, default: "", doc: "The finished line under the title, such as \"Document · 1,240 words · v3\"."
      option :generating, :boolean, default: false, doc: "Shows the writing state: pulsing tile and a shimmering word count."
      option :words, :integer, default: 0, doc: "The word count shown while generating."

      part "assistant-ui-elements-artifact-card", "The card",
           states: { "data-status" => { condition: "always", values: %w[generating complete] } }

      def root_attributes
        super("data-status" => generating ? "generating" : "complete")
      end
    end
  end
end
