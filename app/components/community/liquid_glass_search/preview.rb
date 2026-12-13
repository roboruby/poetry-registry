# frozen_string_literal: true

module Community
  module LiquidGlassSearch
    class Preview < Poetry::Core::Preview::Base
      LAYERS = [
        { value: "apps", label: "Apps", icon: "layout-grid",
          items: [ { value: "calendar", label: "Calendar", keywords: [ "hijri" ] }, { value: "maps", label: "Maps" },
                   { value: "notes", label: "Notes" } ] },
        { value: "people", label: "People", icon: "users",
          items: [ { value: "muadh", label: "Muadh ibn Jabal", description: "Teacher of Yemen" } ] },
        { value: "actions", label: "Actions", icon: "zap",
          items: [ { value: "new-note", label: "New note", keywords: %w[create write] } ] }
      ].freeze

      def default = render_component(label: "Search", placeholder: "Search", layers: LAYERS)
      def one_layer = render_component(label: "Search apps", placeholder: "Search apps", layers: LAYERS.first(1))
      def opened_on_a_layer = render_component(label: "Search", placeholder: "Search", default_layer: "apps", layers: LAYERS)
      def quick = render_component(label: "Search", placeholder: "Search", tempo: :quick, layers: LAYERS)
      def arriving = render_component(label: "Search", placeholder: "Search", arrive: true, layers: LAYERS)

      def answered_by_the_server
        files = { value: "files", label: "Files", icon: "folder", url: "/search/files" }
        render_component(label: "Search", placeholder: "Search", layers: [ LAYERS.first, files ])
      end
    end
  end
end
