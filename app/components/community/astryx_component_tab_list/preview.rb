# frozen_string_literal: true

module Community
  module AstryxComponentTabList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: "home") do |list|
          safe_join([ list.tab(value: "home", label: "Home"), list.tab(value: "projects", label: "Projects"),
                      list.tab(value: "settings", label: "Settings") ])
        end
      end

      def fill_with_divider
        render_component(value: "home", layout: :fill, divider: true) do |list|
          safe_join([ list.tab(value: "home", label: "Home"), list.tab(value: "projects", label: "Projects"),
                      list.tab(value: "settings", label: "Settings") ])
        end
      end

      def with_icons
        render_component(value: "home") do |list|
          safe_join([ list.tab(value: "home", label: "Home", icon: :house),
                      list.tab(value: "settings", label: "Settings", icon: :settings),
                      list.tab(value: "archive", label: "Archive", icon: :archive, disabled: true) ])
        end
      end

      def with_menu
        render_component(value: "settings") do |list|
          safe_join([ list.tab(value: "overview", label: "Overview"), list.tab(value: "activity", label: "Activity"),
                      list.menu(label: "More", options: [ { value: "settings", label: "Settings" },
                                                          { value: "integrations", label: "Integrations" },
                                                          { value: "billing", label: "Billing" } ]) ])
        end
      end

      def tablist
        render_component(value: "general", role: "tablist", label: "Settings") do |list|
          safe_join([ list.tab(value: "general", label: "General"),
                      list.tab(value: "advanced", label: "Advanced") ])
        end
      end

      def controlled
        render_component(value: "overview", controlled: true, label: "Project pages") do |list|
          safe_join([ list.tab(value: "overview", label: "Overview"), list.tab(value: "activity", label: "Activity"),
                      list.tab(value: "files", label: "Files") ])
        end
      end
    end
  end
end
