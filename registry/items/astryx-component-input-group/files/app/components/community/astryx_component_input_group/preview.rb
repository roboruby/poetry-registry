# frozen_string_literal: true

module Community
  module AstryxComponentInputGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-price", label: "Price", input_label: "Amount") do |group|
          safe_join([ group.text("$"), group.helpers.poetry_input(name: "price", placeholder: "0.00", **group.input_attributes) ])
        end
      end

      def website
        render_component(id: "preview-website", label: "Website", input_label: "URL") do |group|
          safe_join([ group.text("https://"), group.helpers.poetry_input(name: "website", placeholder: "example", **group.input_attributes),
                      group.text(".com") ])
        end
      end

      def error
        render_component(id: "preview-amount", label: "Price", input_label: "Amount", status: :error, status_message: "Price is required") do |group|
          safe_join([ group.text("$"), group.helpers.poetry_input(name: "amount", placeholder: "0.00", **group.input_attributes) ])
        end
      end
    end
  end
end
