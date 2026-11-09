# frozen_string_literal: true

module Community
  module AssistantUiElementsModelPicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          models: [
            { id: "sonnet", name: "Claude Sonnet 4.5", family: "Anthropic", context: "200k", price: "$3 / $15", capabilities: %w[vision tools reasoning] },
            { id: "gpt", name: "GPT-5", family: "OpenAI", context: "400k", price: "$1.25 / $10", capabilities: %w[vision tools reasoning] }
          ],
          selected_id: "sonnet",
          select_url: "/chat/model"
        )
      end
    end
  end
end
