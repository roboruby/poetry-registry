# frozen_string_literal: true

module Community
  module CultUiIllustrationGlobeVercel
    class Preview < Poetry::Core::Preview::Base
      def default = render_component

      def deploying = render_component(status: :deploying, accent_color: "#3B82F6")

      def failed = render_component(status: :error)

      def icons
        render_component(nodes: Component::DEFAULT_NODES.zip(%i[server database cloud shield globe zap]).map do |node, icon|
          node.merge(icon: icon)
        end)
      end

      # With an id, the page's controls can change it: the values they
      # change are on the root.
      def tunable
        render_component(id: "globe-preview", accent_color: "var(--chart-1)", duration: 6,
                         nodes: [ { id: "a", trajectory: [ [ 2, 0 ], [ 2, 1 ], [ 2, 2 ] ], icon: :triangle },
                                  { id: "b", trajectory: [ [ -1, 0 ], [ -1, 1 ] ],
                                    icon: { d: "M4 4h16v16H4z", view_box: "0 0 24 24" } } ])
      end
    end
  end
end
