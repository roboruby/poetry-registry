# frozen_string_literal: true

module Community
  module AstryxComponentSwitch
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Enable notifications", checked: true, name: "notifications")
      def description = render_component(label: "Dark mode", description: "Switch to a darker color scheme.")
      def spread = render_component(label: "Auto-save", label_position: :start, label_spacing: :spread, width: 300)

      def disabled_message
        render_component(label: "Enable notifications", disabled: true, disabled_message: "Notifications are turned off org-wide")
      end

      def error
        render_component(label: "Accept terms and conditions", required: true, status: :error,
                         status_message: "You must accept the terms to continue")
      end
    end
  end
end
