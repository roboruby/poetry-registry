# frozen_string_literal: true

module Community
  module AstryxComponentTreeList
    class Preview < Poetry::Core::Preview::Base
      FILES = [
        { id: "src", label: "src", expanded: true, children: [
          { id: "components", label: "components", children: [
            { id: "button", label: "Button.tsx", button: true },
            { id: "card", label: "Card.tsx", button: true }
          ] },
          { id: "app", label: "App.tsx", button: true },
          { id: "index", label: "index.tsx", button: true }
        ] },
        { id: "public", label: "public", children: [ { id: "favicon", label: "favicon.ico", button: true } ] },
        { id: "readme", label: "README.md", button: true }
      ].freeze

      def default = render_component(label: "Files", items: FILES)
      def no_guides = render_component(label: "Files", items: FILES, variant: :no_guides)

      def header_and_states
        render_component(header: "Workspace", density: :compact, items: [
          { id: "docs", label: "Docs", description: "Guides and references", expanded: true, children: [
            { id: "intro", label: "Introduction", href: "#intro", selected: true },
            { id: "drafts", label: "Drafts", description: "Not yet published", disabled: true, button: true }
          ] }
        ])
      end
    end
  end
end
