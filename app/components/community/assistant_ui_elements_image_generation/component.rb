# frozen_string_literal: true

module Community
  module AssistantUiElementsImageGeneration
    # A square stand-in for an image being generated: a grid of pulsing dots
    # while generating: is true, then a blurred-in gradient picture, with the
    # size label, the prompt (or a shimmering "Generating") and an optional
    # regenerate button. Regenerate is a form posting to regenerate_url; on
    # submit a small controller flips the card to generating at once while
    # the request goes, and the host's next render (a Turbo Stream) replaces
    # it. Without regenerate_url there is no button.
    #
    # Adapted from @assistant-ui/elements-image-generation (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_image_generation(prompt: "A quiet harbour at dusk, in watercolour", generating: false, regenerate_url: "/images/7/regenerate") %>
    # @example
    #   <%= assistant_ui_elements_image_generation(prompt: "A quiet harbour at dusk, in watercolour", generating: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_image_generation

      CONTROLLER = :"community--assistant-ui-elements-image-generation"
      DOTS = (0...64).to_a.freeze

      AGENT_RULES = [
        "generating: true shows the pulsing dots and a shimmering Generating label; false shows the picture and the prompt.",
        "Regenerate is a form_with to regenerate_url:; without it no button renders.",
        "The root's data-generating is the state; the server sets it and the controller flips it on submit."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :regenerable?
            action :start, on: "submit", if: :regenerable?
            action :morphed, on: "turbo:morph-element", if: :regenerable?
          end
        end
        on :regenerate do
          controller(CONTROLLER) { target :regenerate }
        end
      end

      option :prompt, :string, required: true, doc: "The prompt, shown under the picture when done."
      option :generating, :boolean, default: false, doc: "Show the pulsing dots and the Generating label."
      option :regenerate_url, :string, doc: "The URL the regenerate form posts to; without it no button."

      part "assistant-ui-elements-image-generation", "The root",
           states: { "data-generating" => { condition: "generating", values: %w[true false] } }
      part "assistant-ui-elements-image-generation-frame", "The square frame"
      part "assistant-ui-elements-image-generation-dots", "The dot grid"
      part "assistant-ui-elements-image-generation-dot", "One dot"
      part "assistant-ui-elements-image-generation-art", "The stand-in picture"
      part "assistant-ui-elements-image-generation-size", "The size label"
      part "assistant-ui-elements-image-generation-prompt", "The prompt and Generating label"
      part "assistant-ui-elements-image-generation-regenerate", "The regenerate button"

      def root_attributes
        super({ "data-generating" => generating ? "true" : "false" })
      end

      private

      def regenerable? = regenerate_url.present?

      def dot_style(dot) = "animation-delay: #{((dot / 8) + (dot % 8)) * 90}ms"
    end
  end
end
