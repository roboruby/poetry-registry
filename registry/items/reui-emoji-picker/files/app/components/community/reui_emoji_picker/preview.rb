# frozen_string_literal: true

module Community
  module ReuiEmojiPicker
    class Preview < Poetry::Core::Preview::Base
      # A square tile with a word on it, as a custom emoji's image.
      TILE = "data:image/svg+xml,#{ERB::Util.url_encode('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">' \
                                                       '<rect width="64" height="64" rx="16" fill="gray"/></svg>')}".freeze

      def default
        render_component
      end

      def inline
        render_component(value: "🎉", name: "emoji", required: true, size: :sm, columns: 10) { |picker| picker.panel }
      end

      def custom
        render_component(id: "preview-team-picker", controlled: true, insert_into: "preview-field", label: "Add emoji",
                         custom_emojis: [ { id: "shipit", label: "Ship it", src: TILE, shortcodes: %w[shipit ship], category: "team" } ],
                         custom_categories: [ { id: "team", label: "Team", icon: "rocket" } ], sections: %w[team recent smileys],
                         recent_storage_key: nil, skin_tone_storage_key: nil, default_skin_tone: 3, recent_mode: :recent,
                         recent_limit: 8, recent: [ { id: "1F44D", count: 2 } ], locale: "en", shortcodes: %w[github cldr],
                         emoji_version: 15, columns: :auto, size: :lg, close_on_select: false, disabled: false) do |picker|
          safe_join([ picker.trigger(variant: :ghost, size: :"icon-sm"), picker.popup(side: :top, align: :end) ])
        end
      end
    end
  end
end
