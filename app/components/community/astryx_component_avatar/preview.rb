# frozen_string_literal: true

module Community
  module AstryxComponentAvatar
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(name: "Ana Thomas", size: :xl, status: :success, status_label: "Online")
      def initials = render_component(name: "Dr. Sarah Connor", size: :lg)
      def no_name = render_component(size: :lg)
      def rounded = render_component(name: "Ben Okafor", size: :lg, shape: :rounded, status: :neutral, status_label: "Away")
      def link = render_component(name: "Itai Jordaan", size: :lg, href: "#")
    end
  end
end
