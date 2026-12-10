# frozen_string_literal: true

module Community
  module AstryxComponentItem
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Quarterly planning", description: "Agenda, notes, and action items")
      def link = render_component(label: "Customer research", description: "Interview notes from the latest study", href: "#")
      def selected = render_component(label: "design-spec.pdf", description: "Modified 2 hours ago", selected: true, button: true)
      def disabled = render_component(label: "Launch checklist", description: "Remaining tasks before release", href: "#", disabled: true)
    end
  end
end
