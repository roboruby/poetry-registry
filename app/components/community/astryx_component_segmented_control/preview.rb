# frozen_string_literal: true

module Community
  module AstryxComponentSegmentedControl
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "View mode", value: "grid") do |control|
          control.item(value: "grid", label: "Grid")
          control.item(value: "list", label: "List")
          control.item(value: "table", label: "Table")
        end
      end

      def with_icons
        render_component(label: "View mode", value: "board") do |control|
          control.item(value: "board", label: "Board", icon: :"columns-3")
          control.item(value: "list", label: "List", icon: :menu)
          control.item(value: "chart", label: "Chart", icon: :"arrow-up-down", disabled: true)
        end
      end

      def icon_only
        render_component(label: "View mode", value: "grid", size: :sm) do |control|
          control.item(value: "grid", label: "Grid", icon: :"layout-grid", label_hidden: true)
          control.item(value: "list", label: "List", icon: :list, label_hidden: true)
        end
      end

      def fill
        render_component(label: "Time range", value: "weekly", layout: :fill) do |control|
          control.item(value: "daily", label: "Daily")
          control.item(value: "weekly", label: "Weekly")
          control.item(value: "monthly", label: "Monthly")
        end
      end

      def disabled
        render_component(label: "Chart range", value: "week", disabled: true,
                         disabled_message: "Ranges unlock once the report has loaded") do |control|
          control.item(value: "day", label: "Day")
          control.item(value: "week", label: "Week")
        end
      end
    end
  end
end
