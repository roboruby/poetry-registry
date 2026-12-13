# frozen_string_literal: true

module Community
  module LiquidGlassAccordion
    class Preview < Poetry::Core::Preview::Base
      PILLARS = [
        [ "salah", "Salah", "Five prayers a day, facing the Kaaba." ],
        [ "sawm", "Sawm", "The fast of Ramadan, from dawn until sunset." ],
        [ "hajj", "Hajj", "The pilgrimage to Mecca, once in a lifetime." ]
      ].freeze
      QUESTIONS = [
        [ "hours", "When does the fast begin and end?", "From dawn until sunset." ],
        [ "fitr", "What is zakat al-fitr?", "A charity given before the Eid prayer." ]
      ].freeze

      def default
        render_component(open: "salah") do |accordion|
          accordion.with_previous_button
          accordion.with_next_button
          PILLARS.each { |value, title, body| accordion.with_item(value: value, title: title) { body } }
          accordion.with_close_button
        end
      end

      def quick
        render_component(tempo: :quick) do |accordion|
          PILLARS.each { |value, title, body| accordion.with_item(value: value, title: title) { body } }
        end
      end

      def tiles
        render_component(variant: :tiles, open: "hours", class: "max-w-md") do |accordion|
          QUESTIONS.each { |value, title, body| accordion.with_item(value: value, title: title) { body } }
        end
      end

      def tiles_multiple
        render_component(variant: :tiles, multiple: true, bounce: false, class: "max-w-md") do |accordion|
          QUESTIONS.each { |value, title, body| accordion.with_item(value: value, title: title) { body } }
        end
      end
    end
  end
end
