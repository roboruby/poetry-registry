# frozen_string_literal: true

module Community
  module AssistantUiElementsDataTable
    class Preview < Poetry::Core::Preview::Base
      COLUMNS = [
        { key: :model, label: "Model", priority: "primary" },
        { key: :tokens, label: "Tokens", format: { kind: "number", compact: true } },
        { key: :cost, label: "Cost", format: { kind: "currency", currency: "USD", decimals: 2 } },
        { key: :status, label: "Status", format: { kind: "badge", tones: { "Shipped" => "success", "Failing" => "danger" } } }
      ].freeze

      ROWS = [
        { model: "opus-5.5", tokens: 1_284_000, cost: 18.42, status: "Shipped" },
        { model: "haiku-5", tokens: 610_200, cost: 1.83, status: "Draft" },
        { model: "llama-70b-local", tokens: nil, cost: 0, status: "Failing" }
      ].freeze

      def default
        render_component(columns: COLUMNS, rows: ROWS, caption: "Eval runs")
      end

      def sorted
        render_component(columns: COLUMNS, rows: ROWS, sort: { key: :cost, direction: "desc" })
      end

      def empty
        render_component(columns: COLUMNS, rows: [], empty_message: "No runs yet")
      end
    end
  end
end
