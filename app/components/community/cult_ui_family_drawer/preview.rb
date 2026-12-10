# frozen_string_literal: true

module Community
  module CultUiFamilyDrawer
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |drawer|
          drawer.with_trigger { "Open Drawer" }
          drawer.with_view(:default) do
            safe_join([ drawer.title { "Menu" }, drawer.button(to: :settings) { "Settings" } ])
          end
          drawer.with_view(:settings) do
            safe_join([
              drawer.header(title: "Settings", description: "Configure your preferences."),
              drawer.secondary_button(to: :default) { "Back" }
            ])
          end
        end
      end
    end
  end
end
