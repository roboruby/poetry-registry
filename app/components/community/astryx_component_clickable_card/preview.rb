# frozen_string_literal: true

module Community
  module AstryxComponentClickableCard
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Settings", href: "#", class: "w-80") { "Manage your preferences" }
      def elevated = render_component(label: "Open report", href: "#", elevation: :med, class: "w-80") { "Quarterly report" }
      def action = render_component(label: "Open modal", class: "w-80") { "Click anywhere to open" }
      def disabled = render_component(label: "Settings", href: "#", disabled: true, class: "w-80") { "Settings" }
    end
  end
end
