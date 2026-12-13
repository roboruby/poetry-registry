# frozen_string_literal: true

module Community
  module KiboUiCodeBlock
    class Preview < Poetry::Core::Preview::Base
      FILES = [
        { language: "jsx", filename: "MyComponent.jsx",
          code: "function MyComponent(props) {\n  return <h1>Hello, {props.name}!</h1>;\n}" },
        { language: "tsx", filename: "MyComponent.tsx",
          code: "function MyComponent(props: { name: string }) {\n  return <h1>Hello, {props.name}!</h1>;\n}" }
      ].freeze

      def default
        render_component(data: FILES)
      end

      def headless
        render_component(data: FILES, value: "tsx", header: false)
      end

      def diff
        render_component(data: [ { language: "ruby", filename: "total.rb",
                                   code: "total = items.sum(&:price) # [!code --]\n" \
                                         "total = items.sum { _1.price * _1.quantity } # [!code ++]" } ])
      end
    end
  end
end
