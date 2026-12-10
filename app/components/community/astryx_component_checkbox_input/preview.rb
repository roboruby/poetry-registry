# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxInput
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Subscribe", description: "Receive weekly updates", checked: true, name: "subscribed")
      def indeterminate = render_component(label: "Select all notifications", checked: :indeterminate)

      def disabled_message
        render_component(label: "Accept terms", checked: true, disabled: true, disabled_message: "Terms are managed by your administrator")
      end

      def error
        render_component(label: "I accept the terms", name: "terms", required: true, status: :error,
                         status_message: "You must accept the terms to continue")
      end
    end
  end
end
