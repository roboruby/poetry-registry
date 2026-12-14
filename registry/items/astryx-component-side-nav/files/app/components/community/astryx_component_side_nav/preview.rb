# frozen_string_literal: true

module Community
  module AstryxComponentSideNav
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |nav|
          nav.with_header { nav.heading(heading: "My App", href: "#") }
          safe_join([ nav.section(title: "Main") do
            safe_join([ nav.item(label: "Dashboard", icon: :house, href: "#", selected: true),
                        nav.item(label: "Projects", icon: :folder, href: "#") ])
          end ])
        end
      end

      def nested
        render_component do |nav|
          nav.item(label: "Settings", icon: :settings) do
            safe_join([ nav.item(label: "General", href: "#"), nav.item(label: "Security", href: "#") ])
          end
        end
      end

      def rail
        render_component(collapsible: true, collapsed: true) do |nav|
          safe_join([ nav.item(label: "Home", icon: :house, href: "#", selected: true),
                      nav.item(label: "Projects", icon: :folder, href: "#") ])
        end
      end

      def resizable
        render_component(collapsible: true, resizable: { default_width: 260, min_width: 200, max_width: 360 }) do |nav|
          safe_join([ nav.item(label: "Home", icon: :house, href: "#", selected: true),
                      nav.item(label: "Projects", icon: :folder, href: "#") ])
        end
      end

      def heading_links
        render_component(collapsible: true, button: false) do |nav|
          nav.with_header do
            nav.heading(heading: "Analytics", icon: :"layout-grid", href: "#", superheading: "Acme Corp",
                        superheading_href: "#", subheading: "Production", subheading_href: "#")
          end
          nav.with_footer_icons { nav.collapse_button(label: "Toggle navigation") { nav.helpers.poetry_icon(name: :"panel-left") } }
          nav.item(label: "Overview", icon: :house, href: "#", selected: true)
        end
      end
    end
  end
end
