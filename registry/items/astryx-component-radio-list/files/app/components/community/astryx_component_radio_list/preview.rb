# frozen_string_literal: true

module Community
  module AstryxComponentRadioList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Shipping method", name: "shipping", value: "standard") do |list|
          safe_join([ list.item(label: "Standard", value: "standard", description: "5-7 business days"),
                      list.item(label: "Express", value: "express", description: "2-3 business days"),
                      list.item(label: "Same day", value: "sameday", description: "Not available in your area", disabled: true) ])
        end
      end

      def horizontal
        render_component(label: "Size", orientation: :horizontal, value: "md") do |list|
          safe_join([ list.item(label: "Small", value: "sm"), list.item(label: "Medium", value: "md"),
                      list.item(label: "Large", value: "lg") ])
        end
      end

      def disabled_message
        render_component(label: "Plan", value: "pro", disabled: true, disabled_message: "Plans are managed by your administrator") do |list|
          safe_join([ list.item(label: "Free", value: "free"), list.item(label: "Pro", value: "pro") ])
        end
      end

      def required_error
        render_component(label: "Notification preference", required: true, status: :error,
                         status_message: "Please select a notification method") do |list|
          safe_join([ list.item(label: "Email", value: "email"), list.item(label: "SMS", value: "sms") ])
        end
      end
    end
  end
end
