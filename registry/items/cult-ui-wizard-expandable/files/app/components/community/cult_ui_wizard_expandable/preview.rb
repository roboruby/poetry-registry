# frozen_string_literal: true

module Community
  module CultUiWizardExpandable
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(badge: "SIGN UP") do |wizard|
          wizard.with_step(value: "account", title: "Account",
                           description: "Your sign-in details.") { "Full name and email" }
          wizard.with_step(value: "review", title: "Review",
                           description: "Confirm your answers before finishing.") { "Your answers" }
        end
      end

      def opened
        render_component(active: "review", label: "Sign-up steps", validate_back: true, back_label: "Previous",
                         next_label: "Continue", complete_label: "Done") do |wizard|
          wizard.with_step(value: "account", title: "Account") { "Full name and email" }
          wizard.with_step(value: "review", title: "Review") { "Your answers" }
        end
      end

      def without_navigation
        render_component(active: "account", navigation: false) do |wizard|
          wizard.with_step(value: "account", title: "Account") { "Full name and email" }
        end
      end
    end
  end
end
