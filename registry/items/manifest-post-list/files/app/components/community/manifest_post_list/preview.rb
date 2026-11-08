# frozen_string_literal: true

module Community
  module ManifestPostList
    class Preview < Poetry::Core::Preview::Base
      POSTS = [
        { title: "Getting Started with Agentic UI Components", excerpt: "Learn how to build conversational interfaces with our comprehensive component library designed for AI-powered applications.",
          cover_image: "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800", author: { name: "Sarah Chen", avatar: "https://i.pravatar.cc/150?u=sarah" },
          published_at: "2024-01-15", read_time: "5 min read", tags: %w[Tutorial Components AI], category: "Tutorial" },
        { title: "Designing for Conversational Interfaces with Manifest UI", excerpt: "Best practices for creating intuitive UI components that work within chat environments.",
          cover_image: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800", author: { name: "Alex Rivera", avatar: "https://i.pravatar.cc/150?u=alex" },
          published_at: "2024-01-12", read_time: "8 min read", tags: %w[Design UX], category: "Design" },
        { title: "MCP Integration Patterns", excerpt: "How to leverage Model Context Protocol for seamless backend communication in your agentic applications.",
          cover_image: "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800", author: { name: "Jordan Kim", avatar: "https://i.pravatar.cc/150?u=jordan" },
          published_at: "2024-01-10", read_time: "12 min read", tags: %w[MCP Backend Integration], category: "Development" },
        { title: "Building Payment Flows in Chat", excerpt: "A complete guide to implementing secure, user-friendly payment experiences within conversational interfaces.",
          cover_image: "https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=800", author: { name: "Morgan Lee", avatar: "https://i.pravatar.cc/150?u=morgan" },
          published_at: "2024-01-08", read_time: "10 min read", tags: %w[Payments Security], category: "Tutorial" }
      ].freeze

      def default = render_component(posts: POSTS)
      def grid = render_component(posts: POSTS, variant: :grid)
      def carousel = render_component(posts: POSTS, variant: :carousel)
      def fullwidth = render_component(posts: POSTS, variant: :fullwidth, columns: 3)
    end
  end
end
