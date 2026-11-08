# frozen_string_literal: true

module Community
  module AssistantUiModelSelector
    # The composer's model picker as the thread sends it: the merged
    # elements model selector with the runtime's keys. The original also
    # registers the chosen model and reasoning effort with assistant-ui's
    # model context so the next send carries them; in a Rails host the next
    # send is the composer form, so the selector's hidden inputs
    # (model_name and reasoning_effort) ride that form. Place it inside the
    # composer's form_with.
    #
    # Adapted from assistant-ui's model-selector (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Inside a composer form
    #   <%= form_with(url: messages_path) do %>
    #     <%= assistant_ui_model_selector(models: models, value: "gpt-5", effort: "high", variant: :ghost, size: :sm) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_model_selector

      AGENT_RULES = [
        "Render it inside the composer's form: the hidden inputs model_name and reasoning_effort ride the next send.",
        "models: are hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:}; see assistant_ui_elements_model_selector."
      ].freeze

      option :models, ActiveModel::Type::Value.new, default: [], doc: "The models offered: hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:}."
      option :value, :string, doc: "The chosen model's id; the first model when absent."
      option :effort, :string, doc: "The chosen reasoning effort id."
      option :searchable, :boolean, default: false, doc: "Shows a search box over the model list."
      option :variant, :symbol, default: :outline, doc: "The trigger's look: outline, ghost or muted."
      option :size, :symbol, default: :default, doc: "The trigger's size: default, sm or lg."
      option :align, :symbol, default: :start, doc: "The panel's alignment to the trigger: start, center or end."

      part "assistant-ui-model-selector", "The merged model selector's root, carrying the hidden model_name and reasoning_effort inputs"

      # The merged selector with the runtime's field names and no url:.
      # @api private
      def call
        helpers.assistant_ui_elements_model_selector(
          models:, value:, effort:, searchable:, variant:, size:, align:,
          name: "model_name", effort_name: "reasoning_effort", **html_attributes
        )
      end
    end
  end
end
