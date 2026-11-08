# frozen_string_literal: true

module Community
  module ManifestPostCard
    class Preview < Poetry::Core::Preview::Base
      POST = {
        title: "Getting Started with Agentic UI Components",
        excerpt: "Learn how to build conversational interfaces with our comprehensive component library designed for AI-powered applications.",
        cover_image: "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800",
        author: { name: "Sarah Chen", avatar: "https://i.pravatar.cc/150?u=sarah" },
        published_at: "2024-01-15",
        read_time: "5 min read",
        tags: %w[Tutorial Components],
        category: "Tutorial"
      }.freeze

      def default = render_component(post: POST)
      def compact = render_component(post: POST, variant: :compact)
      def horizontal = render_component(post: POST, variant: :horizontal)
      def covered = render_component(post: POST, variant: :covered)
    end
  end
end
