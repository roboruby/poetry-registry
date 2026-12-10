# frozen_string_literal: true

module Community
  module AstryxComponentList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |list|
          safe_join([ list.item(label: "Notifications", description: "Manage your alerts"),
                      list.item(label: "Privacy", description: "Control your data"),
                      list.item(label: "Security", description: "Password and 2FA") ])
        end
      end

      def header_and_dividers
        render_component(header: "Account settings", dividers: true) do |list|
          safe_join([ list.item(label: "Profile", description: "Name, avatar, and bio", href: "#"),
                      list.item(label: "Notifications", description: "Email and push alerts", href: "#"),
                      list.item(label: "Security", description: "Password and two-factor auth", href: "#") ])
        end
      end

      def numbered
        render_component(list_style: :decimal, start: 3) do |list|
          safe_join([ list.item(label: "Install the package"), list.item(label: "Import components"),
                      list.item(label: "Start building") ])
        end
      end

      def tasks
        render_component(list_style: :disc) do |list|
          safe_join([ list.item(label: "Write the release notes", task: :checked),
                      list.item(label: "Tag the release", task: :unchecked) ])
        end
      end
    end
  end
end
