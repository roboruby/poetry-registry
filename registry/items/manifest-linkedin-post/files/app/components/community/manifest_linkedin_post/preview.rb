# frozen_string_literal: true

module Community
  module ManifestLinkedinPost
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
    end
  end
end
