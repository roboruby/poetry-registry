# frozen_string_literal: true

module Community
  module AstryxComponentStepper
    class Preview < Poetry::Core::Preview::Base
      CHECKOUT = %w[Cart Shipping Payment Review Confirm].freeze

      def default
        render_component(active_step: 2, clickable: true) do |stepper|
          CHECKOUT.each { stepper.step(label: it) }
        end
      end

      def vertical
        render_component(active_step: 1, orientation: :vertical, clickable: true) do |stepper|
          stepper.step(label: "Account", description: "Your sign-in details")
          stepper.step(label: "Billing address", description: "Used for invoices", optional: true) do
            stepper.helpers.poetry_button(size: :sm) { "Save address" }
          end
          stepper.step(label: "Payment", status: :error, description: "Card declined")
          stepper.step(label: "Review", disabled: true)
        end
      end

      def on_track
        render_component(active_step: 2, indicator_position: :on_track, clickable: true) do |stepper|
          %w[Workspace Team Integrations Import Launch].each { stepper.step(label: it, indicator: :number) }
        end
      end

      def on_track_vertical
        render_component(active_step: 1, orientation: :vertical, indicator_position: :on_track) do |stepper|
          stepper.step(label: "Create workspace", description: "Name it")
          stepper.step(label: "Invite team members", description: "Add collaborators by email") do
            stepper.helpers.poetry_button(size: :sm) { "Send invites" }
          end
          stepper.step(label: "Launch", icon: :rocket)
        end
      end

      def statuses
        render_component(active_step: 3, orientation: :vertical) do |stepper|
          stepper.step(label: "Email verified", status: :success)
          stepper.step(label: "Phone verified", status: :warning)
          stepper.step(label: "Identity document", status: :error)
          stepper.step(label: "Address verification", status: :accent)
          stepper.step(label: "Background check", indicator: :none, optional: true)
        end
      end

      def links
        render_component(active_step: 1, minimum_step_width: 200) do |stepper|
          stepper.step(label: "Details", href: "#details")
          stepper.step(label: "Plan", href: "#plan")
          stepper.step(label: "Confirm", href: "#confirm")
        end
      end
    end
  end
end
