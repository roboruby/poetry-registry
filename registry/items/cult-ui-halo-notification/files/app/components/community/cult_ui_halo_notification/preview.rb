# frozen_string_literal: true

module Community
  module CultUiHaloNotification
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(title: "Saved to workspace", description: "Your changes are synced.")

      def dismissible
        render_component(id: "preview-notification", title: "Saved to workspace", description: "Your changes are synced.",
                         dismissible: true) do |notification|
          notification.with_message(title: "Copied to clipboard", description: "Ready to paste.", rim_variant: :success)
          notification.with_message(title: "Connection lost", politeness: :alert, rim_variant: :destructive)
        end
      end

      def alert_from_top
        render_component(title: "Connection lost", description: "We will retry automatically.", politeness: :alert,
                         rim_variant: :destructive, slide_from: :top)
      end

      def solid = render_component(title: "Plan updated", translucent: false, rim_variant: :success)
      def closed = render_component(title: "Shown on --show", open: false)
    end
  end
end
