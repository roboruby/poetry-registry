# frozen_string_literal: true

module Community
  module CultUiFloatingPanel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(content_class: "w-56") do |panel|
          panel.with_trigger { "Quick Actions" }
          safe_join([
                      panel.body do
                        safe_join([ panel.button(stagger: 0) { "New File" }, panel.button(stagger: 1) { "Upload Image" } ])
                      end,
                      panel.footer { panel.close_button }
                    ])
        end
      end
    end
  end
end
