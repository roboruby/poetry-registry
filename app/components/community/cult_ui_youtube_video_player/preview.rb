# frozen_string_literal: true

module Community
  module CultUiYoutubeVideoPlayer
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(video_id: "dQw4w9WgXcQ", title: "Using Video ID")
      end

      def from_a_short_address
        render_component(video_id: "https://youtu.be/dQw4w9WgXcQ", title: "Using Short YouTube URL")
      end

      def custom_thumbnail
        render_component(video_id: "jNQXAC9IVRw", title: "Me at the zoo - First YouTube Video",
                         thumbnail_src: "https://images.unsplash.com/photo-1611162617474-5b21e879e113?w=800&h=450&fit=crop&crop=center")
      end

      def custom_styling
        render_component(video_id: "kJQP7kiw5Fk", title: "Despacito - Luis Fonsi ft. Daddy Yankee",
                         container_class: "border-2 border-primary rounded-2xl shadow-2xl",
                         thumbnail_image_class: "opacity-90 saturate-150",
                         play_button_class: "bg-primary/20 border-border/20 hover:bg-primary/30",
                         play_icon_class: "text-secondary fill-secondary", title_class: "text-secondary font-bold",
                         controls_class: "right-4 top-4",
                         expand_button_class: "bg-secondary/20 hover:bg-secondary/30 border-secondary text-secondary")
      end
    end
  end
end
