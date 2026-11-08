# frozen_string_literal: true

module Community
  module MagicuiHeroVideoDialog
    class Preview < Poetry::Core::Preview::Base
      VIDEO = "https://www.youtube.com/embed/qh3NGpYRG3I?si=4rb-zSdDkVK9qxxb"

      def default
        render_component(video_src: VIDEO, thumbnail_src: "https://startup-template-sage.vercel.app/hero-light.png",
                         thumbnail_alt: "Hero Video")
      end

      def from_bottom
        render_component(video_src: VIDEO, thumbnail_src: "https://startup-template-sage.vercel.app/hero-dark.png",
                         thumbnail_alt: "Hero Video", animation_style: :from_bottom)
      end

      def top_in_bottom_out
        render_component(video_src: VIDEO, thumbnail_src: "https://startup-template-sage.vercel.app/hero-light.png",
                         thumbnail_alt: "Hero Video", animation_style: :top_in_bottom_out)
      end
    end
  end
end
