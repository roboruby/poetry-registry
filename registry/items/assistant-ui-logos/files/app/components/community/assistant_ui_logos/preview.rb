# frozen_string_literal: true

module Community
  module AssistantUiLogos
    class Preview < Poetry::Core::Preview::Base
      def claude = render_component(provider: :claude, class: "size-6")
      def openai = render_component(provider: :openai, class: "size-6")
      def gemini = render_component(provider: :gemini, class: "size-6")
    end
  end
end
