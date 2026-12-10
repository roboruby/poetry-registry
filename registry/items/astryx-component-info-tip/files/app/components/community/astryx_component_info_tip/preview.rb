# frozen_string_literal: true

module Community
  module AstryxComponentInfoTip
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "About this metric") { "30-day rolling average, recomputed nightly." }
      def large = render_component(size: :lg) { "Only admins can change the owner." }
    end
  end
end
