# frozen_string_literal: true

module Community
  module CultUiCopyButton
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: "npx shadcn@latest add copy-button")
      end

      def outline
        render_component(value: "gem install poetry-ui", variant: :outline)
      end
    end
  end
end
