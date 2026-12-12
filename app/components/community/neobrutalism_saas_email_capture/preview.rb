# frozen_string_literal: true

module Community
  module NeobrutalismSaasEmailCapture
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(url: "#")
      def submitted = render_component(url: "#", submitted: true)
    end
  end
end
