# frozen_string_literal: true

module Community
  module AstryxComponentField
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-email", label: "Email", description: "We will never share your email.", required: true) do |field|
          field.helpers.poetry_input(type: "email", name: "email", placeholder: "you@example.com", **field.control_attributes)
        end
      end

      def label_tooltip
        render_component(id: "preview-api-key", label: "API key", label_icon: :"lock-keyhole",
                         label_tooltip: "Your API key can be found in the developer settings") do |field|
          field.helpers.poetry_input(name: "api_key", **field.control_attributes)
        end
      end

      def attached_error
        render_component(id: "preview-username", label: "Username", status: :error, status_message: "This username is taken") do |field|
          field.helpers.poetry_input(name: "username", value: "ada", class: "bg-background", **field.control_attributes)
        end
      end

      def detached_warning
        render_component(id: "preview-bio", label: "Bio", optional: true, status: :warning, status_variant: :detached,
                         status_message: "Shown on your public profile") do |field|
          field.helpers.poetry_textarea(name: "bio", **field.control_attributes)
        end
      end
    end
  end
end
