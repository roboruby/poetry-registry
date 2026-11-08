# frozen_string_literal: true

module Community
  module MagicuiFileTree
    class Preview < Poetry::Core::Preview::Base
      ELEMENTS = [
        { id: "1", name: "src", children: [
          { id: "2", name: "app", children: [ { id: "3", name: "layout.tsx" }, { id: "4", name: "page.tsx" } ] },
          { id: "5", name: "components", children: [
            { id: "6", name: "header.tsx" },
            { id: "7", name: "ui", children: [ { id: "8", name: "button.tsx" } ] },
            { id: "9", name: "footer.tsx" }
          ] },
          { id: "10", name: "lib", children: [ { id: "11", name: "utils.ts" } ] }
        ] }
      ].freeze

      def default
        render_component(elements: ELEMENTS, initial_selected_id: "7", initial_expanded_items: %w[1 2 5 7 10])
      end
    end
  end
end
