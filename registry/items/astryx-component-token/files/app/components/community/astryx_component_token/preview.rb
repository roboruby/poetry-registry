# frozen_string_literal: true

module Community
  module AstryxComponentToken
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Default")
      def removable = render_component(label: "Status: Open", color: :green, removable: true)
      def link = render_component(label: "Release notes", color: :blue, href: "#")
      def removable_link = render_component(label: "Design review", color: :purple, href: "#", removable: true)
      def clickable = render_component(label: "Bug", color: :red, commandfor: "bug-details", command: "toggle-popover")
      def disabled = render_component(label: "Archived", color: :gray, removable: true, disabled: true)
      def sizes = render_component(label: "Large", color: :teal, size: :lg)
    end
  end
end
