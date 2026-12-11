# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Notification preferences", description: "Choose how you would like to be notified",
                         name: "channels", value: %w[email], dividers: true) do |list|
          safe_join([ list.item(label: "Email", value: "email", description: "Weekly digest every Monday"),
                      list.item(label: "Push notification", value: "push", description: "Instant alerts on your device"),
                      list.item(label: "SMS", value: "sms", description: "Standard messaging rates apply") ])
        end
      end

      def indeterminate
        render_component(label: "Include in export", dividers: true) do |list|
          safe_join([ list.item(label: "Select all", checked: :indeterminate),
                      list.item(label: "Transaction history", checked: true),
                      list.item(label: "Tax documents") ])
        end
      end

      def disabled_message
        render_component(label: "Sync settings", value: %w[contacts], disabled: true,
                         disabled_message: "Sync is managed by your administrator") do |list|
          safe_join([ list.item(label: "Contacts", value: "contacts"), list.item(label: "Calendar", value: "calendar") ])
        end
      end

      def required_error
        render_component(label: "Topics", name: "topics", value: [], required: true, status: :error,
                         status_message: "Choose at least one topic") do |list|
          safe_join([ list.item(label: "Design", value: "design"), list.item(label: "Engineering", value: "engineering") ])
        end
      end
    end
  end
end
