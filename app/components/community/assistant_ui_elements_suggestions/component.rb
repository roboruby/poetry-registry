# frozen_string_literal: true

module Community
  module AssistantUiElementsSuggestions
    # Suggested follow-up prompts as pills or a list. The one equal to
    # selected: reads as pressed. With suggestion_url: the buttons share one
    # form that POSTs the chosen text; a controller flips the pressed look at
    # once and puts the server's state back if the post fails.
    #
    # Adapted from @assistant-ui/elements-suggestions (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_suggestions(suggestions: ["Draft a reply"], selected: nil, suggestion_url: "/threads/t1/suggestions") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_suggestions

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      DELAY_STEP = 70

      AGENT_RULES = [
        "suggestions: is an array of strings, not {prompt:, title:, label:} hashes.",
        "suggestion_url: absent renders plain type=button buttons; present, one form POSTs name=suggestion with the chosen text.",
        "cycle: only lands on data-cycle; re-render the component to replay the entrance."
      ].freeze

      option :suggestions, ActiveModel::Type::Value.new, default: [], doc: "The suggestion strings, in order."
      option :selected, :string, default: nil, doc: "The suggestion shown as pressed, or nil."
      option :cycle, :integer, default: 0, doc: "Written to data-cycle; re-render to replay the entrance."
      option :suggestion_url, :string, default: nil, doc: "POST target for a pick; absent renders display-only buttons."
      style :variant, default: :pills, variants: %i[pills list], doc: "pills or list."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-suggestions", "The suggestions root"
      part "assistant-ui-elements-suggestions-suggestion", "One suggestion button"

      def list? = variant.to_s == "list"

      def items = Array(suggestions).map(&:to_s)


      def root_data
        data = { variant: variant.to_s, cycle: cycle }
        if suggestion_url.present?
          data[:controller] = "community--assistant-ui-elements-suggestions"
          data[:action] = "turbo:morph-element->community--assistant-ui-elements-suggestions#morphed"
        end
        data
      end

      def button_classes(text)
        class_names(SURFACES::PAPER, css(:suggestion), list? ? css(:suggestion_list) : css(:suggestion_pills))
      end

      def pressed(text) = (selected.to_s == text).to_s

      def delay(index) = "animation-delay: #{index * DELAY_STEP}ms"

      def root_extra
        extra = { id: id.presence, data: root_data }
        extra.compact
      end
    end
  end
end
