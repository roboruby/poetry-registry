# frozen_string_literal: true

module Community
  module AssistantUiElementsToolCall
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Read file", active_label: "Reading file", query: "app/models/order.rb",
                         request_text: '{"path": "app/models/order.rb"}',
                         result: "class Order < ApplicationRecord with 4 associations and 2 scopes (48 lines)", open: true)
      end

      def running
        render_component(label: "Searched the docs", active_label: "Searching the docs", query: "turbo_stream broadcast",
                         request_text: '{"query": "turbo_stream broadcast"}', result: "", running: true)
      end
    end
  end
end
