# frozen_string_literal: true

module Community
  module TerminalPrompt
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def deploying = render_component(prompt: "deploy $", label: "Deploying")
    end
  end
end
