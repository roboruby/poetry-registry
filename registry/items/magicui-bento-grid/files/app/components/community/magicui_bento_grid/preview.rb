# frozen_string_literal: true

module Community
  module MagicuiBentoGrid
    class Preview < Poetry::Core::Preview::Base
      FEATURES = [
        { name: "Save your files", icon: :"file-text", class: "lg:col-span-1",
          description: "We automatically save your files as you type." },
        { name: "Notifications", icon: :bell, class: "lg:col-span-2",
          description: "Get notified when something happens." }
      ].freeze

      def default
        render_component do |grid|
          FEATURES.each do |feature|
            grid.with_card(href: "#", cta: "Learn more", **feature)
          end
        end
      end
    end
  end
end
