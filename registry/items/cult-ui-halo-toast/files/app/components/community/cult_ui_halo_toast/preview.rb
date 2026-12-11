# frozen_string_literal: true

module Community
  module CultUiHaloToast
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(title: "Saved to workspace", description: "Your changes are synced.", duration: 0)
      end

      def without_close
        render_component(title: "Copied to clipboard", description: "Ready to paste.", close_button: false, duration: 0)
      end

      def success
        render_component(title: "Saved to workspace", description: "Your changes are synced.", rim_variant: :success,
                         duration: 0)
      end

      def alert
        render_component(title: "Something went wrong", description: "Try again.", politeness: :alert,
                         rim_variant: :destructive, duration: 0)
      end

      def solid = render_component(title: "Plan updated", translucent: false, duration: 0)
    end
  end
end
