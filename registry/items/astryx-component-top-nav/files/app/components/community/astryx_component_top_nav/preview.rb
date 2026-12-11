# frozen_string_literal: true

module Community
  module AstryxComponentTopNav
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Main navigation") do |nav|
          nav.with_heading(heading: "My App") { nav.helpers.poetry_icon(name: :box) }
          nav.with_start_content do
            safe_join([ nav.item(label: "Home", href: "#", selected: true), nav.item(label: "Products", href: "#"),
                        nav.item(label: "About", href: "#") ])
          end
          nav.with_end_content { nav.helpers.poetry_button(variant: :ghost, size: :icon, label: "Search") { nav.helpers.poetry_icon(name: :search) } }
          nil
        end
      end

      def heading_menu
        render_component(label: "Platform navigation") do |nav|
          nav.with_heading(heading: "Acme Platform") { nav.helpers.poetry_icon(name: :"layout-grid") }
          nav.with_heading_menu(size: :lg) do |menu|
            menu.with_item(href: "#") { "Dashboard" }
            menu.with_item(href: "#") { "Settings" }
          end
          nil
        end
      end

      def centered
        render_component(label: "Main navigation") do |nav|
          nav.with_heading(heading: "My App", heading_href: "#")
          nav.with_center_content do
            safe_join([ nav.item(label: "Home", href: "#", selected: true), nav.item(label: "Products", href: "#") ])
          end
          nil
        end
      end
    end
  end
end
