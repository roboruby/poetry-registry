# frozen_string_literal: true

module Community
  module AstryxComponentStatusDot
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(variant: :success, label: "Online")
      def warning = render_component(variant: :warning, label: "Away")
      def pulsing = render_component(variant: :error, label: "Live", pulsing: true)
      def with_tooltip = render_component(variant: :accent, label: "Syncing", tooltip: "Syncing your changes")
    end
  end
end
