# frozen_string_literal: true

module Community
  module AstryxComponentButtonGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Clipboard actions") do
          embed(button("Copy")) + embed(button("Cut")) + embed(button("Paste"))
        end
      end

      def vertical
        render_component(label: "Zoom controls", orientation: :vertical, elevation: :med) do
          embed(button("Zoom in")) + embed(button("Reset")) + embed(button("Zoom out"))
        end
      end

      def disabled
        render_component(label: "Text editing actions", disabled: true) do
          embed(button("Copy")) + embed(button("Cut")) + embed(button("Paste"))
        end
      end

      private

      def button(text) = Poetry::Ui::Button::Component.new(variant: :secondary).with_content(text)
    end
  end
end
