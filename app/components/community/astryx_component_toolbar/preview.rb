# frozen_string_literal: true

module Community
  module AstryxComponentToolbar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Document toolbar", dividers: [ :bottom ]) do |toolbar|
          view = toolbar.helpers
          toolbar.with_start_content { view.poetry_button(variant: :ghost, size: :icon, label: "Back") { view.poetry_icon(name: :"arrow-left") } }
          toolbar.with_center_content { view.tag.h4("Title", class: "text-sm font-semibold") }
          toolbar.with_end_content do
            view.safe_join([ view.poetry_button(variant: :secondary) { "Discard" }, view.poetry_button { "Save" } ])
          end
          nil
        end
      end

      def small
        render_component(label: "User list actions", size: :sm) do |toolbar|
          view = toolbar.helpers
          toolbar.with_start_content { view.tag.h4("Users", class: "text-sm font-semibold") }
          toolbar.with_end_content { view.poetry_button(variant: :ghost, size: :"icon-sm", label: "Filter") { view.poetry_icon(name: :funnel) } }
          nil
        end
      end
    end
  end
end
