# frozen_string_literal: true

module Community
  module CultUiCutoutCard
    class Preview < Poetry::Core::Preview::Base
      SRC = "https://www.cult-ui.com/placeholders/apple-wallpaper.jpg"

      def default
        render_component(src: SRC, alt: "Mountain landscape", class: "w-full max-w-md") do |card|
          card.with_inset_label { "Featured" }
          card.with_pin { "New" }
          card.with_title { "Alpine Adventures" }
          card.with_description { "Discover breathtaking mountain landscapes and experience the serenity of nature." }
          card.with_action { embed(read_more) }
        end
      end

      def action_always_shown
        render_component(src: SRC, alt: "Mountain landscape", reveal_on_hover: false, class: "w-full max-w-md") do |card|
          card.with_title { "Alpine Adventures" }
          card.with_description { "The action shows without a hover." }
          card.with_action { embed(read_more) }
        end
      end

      def short_media
        render_component(src: SRC, media_class: "h-40", class: "w-full max-w-sm") do |card|
          card.with_pin { "New" }
          card.with_title { "A shorter image" }
        end
      end

      private

      def read_more = Poetry::Ui::Button::Component.new(class: "rounded-full shadow-md").with_content("Read More")
    end
  end
end
