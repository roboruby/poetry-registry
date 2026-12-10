# frozen_string_literal: true

module Community
  module AstryxComponentFormLayout
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(class: "w-full max-w-md") { |layout| fields(layout.helpers, "default", %w[Name Email]) }
      def horizontal = render_component(direction: :horizontal, class: "w-full max-w-md") { |layout| fields(layout.helpers, "horizontal", [ "First name", "Last name" ]) }
      def horizontal_labels = render_component(direction: :horizontal_labels, class: "w-full max-w-md") { |layout| fields(layout.helpers, "labels", [ "Display name", "Email" ]) }

      private

      def fields(view, prefix, labels)
        view.safe_join(labels.map do |label|
          id = "#{prefix}-#{label.parameterize}"
          view.poetry_field(id: id, label_text: label) { |field| view.poetry_input(name: id, **field.control_attributes) }
        end)
      end
    end
  end
end
