# frozen_string_literal: true

module Community
  module CultUiGradientButtonGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def own_items
        render_component(label: "Mail", active: "sent", items: [
          { id: "inbox", label: "Inbox", icon: :inbox },
          { id: "sent", label: "Sent", icon: :send },
          { id: "archive", label: "Archive", icon: :archive }
        ])
      end
    end
  end
end
