# frozen_string_literal: true

module Community
  module CultUiCodeBlock
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Package manager", tabs: [
          { label: "npm", code: "npm install @acme/ui", language: "bash" },
          { label: "pnpm", code: "pnpm add @acme/ui", language: "bash" },
          { label: "yarn", code: "yarn add @acme/ui", language: "bash" },
          { label: "bun", code: "bun add @acme/ui", language: "bash" }
        ])
      end

      def single
        render_component(code: "puts \"Hello, world!\"", language: "ruby")
      end
    end
  end
end
