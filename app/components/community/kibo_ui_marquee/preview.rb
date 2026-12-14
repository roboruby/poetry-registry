# frozen_string_literal: true

module Community
  module KiboUiMarquee
    class Preview < Poetry::Core::Preview::Base
      WORDS = %w[Design Build Ship Repeat Rest Again].freeze

      def default = words
      def without_fade = words(fade: false, pause_on_hover: false)
      def reverse = words(direction: :right)

      private

      def words(**options)
        render_component(label: "Words", **options) do |marquee|
          WORDS.each { |word| marquee.with_item { word } }
        end
      end
    end
  end
end
