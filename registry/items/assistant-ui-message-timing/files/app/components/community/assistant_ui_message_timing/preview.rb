# frozen_string_literal: true

module Community
  module AssistantUiMessageTiming
    class Preview < Poetry::Core::Preview::Base
      def full = render_component(timing: { first_token_time: 420, total_stream_time: 3180, tokens_per_second: 41.7, total_chunks: 128 }, open: true)
      def total_only = render_component(timing: { "total_stream_time" => 640, "total_chunks" => 9 })
    end
  end
end
