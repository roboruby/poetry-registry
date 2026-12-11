# frozen_string_literal: true

module Community
  module AstryxComponentProgressBar
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 60, label: "Progress", class: "w-72")
      def value_label = render_component(value: 75, label: "Storage used", value_label: true, class: "w-72")

      def custom_format
        render_component(value: 3.2, max: 5, label: "Disk usage", value_label: true,
                         value_format: "%{value} GB / %{max} GB", class: "w-72")
      end

      def success = render_component(value: 80, label: "Positive", variant: :success, value_label: true, class: "w-72")
      def indeterminate = render_component(indeterminate: true, label: "Loading...", class: "w-72")

      def marks
        render_component(value: 60, label: "Quota", value_label: true, class: "w-72",
                         marks: [ { value: 40, label: "Minimum" }, { value: 80, label: "Target" } ])
      end

      def disabled = render_component(value: 40, label: "Paused", disabled: true, value_label: true, class: "w-72")
    end
  end
end
