# frozen_string_literal: true

module Community
  module SupabaseCurrentUserAvatarNextjs
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(name: "Ada Lovelace")
      def anonymous = render_component
    end
  end
end
