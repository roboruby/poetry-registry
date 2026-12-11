# frozen_string_literal: true

module Community
  module CultUiMergingBubbles
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(start_logo: :nextjs, end_logo: :vercel)
      def small = render_component(size: :sm, start_logo: :nextjs, end_logo: :vercel)
      def large = render_component(size: :lg, start_logo: :nextjs, end_logo: :vercel)
      def without_plus = render_component(show_plus: false, start_logo: :vercel, end_logo: :nextjs)
    end
  end
end
