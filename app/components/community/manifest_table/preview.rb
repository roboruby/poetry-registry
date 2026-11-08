# frozen_string_literal: true

module Community
  module ManifestTable
    class Preview < Poetry::Core::Preview::Base
      COLUMNS = [
        { header: "Model", accessor: "model", sortable: true },
        { header: "Provider", accessor: "provider", sortable: true },
        { header: "Context Window", accessor: "contextWindow", sortable: true, align: "right" }
      ].freeze
      ROWS = [
        { model: "GPT-5", provider: "OpenAI", contextWindow: "128K" },
        { model: "Claude 3.5 Sonnet", provider: "Anthropic", contextWindow: "200K" },
        { model: "Gemini Pro", provider: "Google", contextWindow: "1M" },
        { model: "Llama 3", provider: "Meta", contextWindow: "128K" }
      ].freeze

      def default
        render_component
      end

      def single_select
        render_component(title: "Models", columns: COLUMNS, rows: ROWS, selectable: :single, actions: %w[copy], selected: 1)
      end

      def fullscreen
        render_component(title: "Models", columns: COLUMNS, rows: ROWS, selectable: :multi, actions: %w[download share],
                         display_mode: :fullscreen)
      end
    end
  end
end
