# frozen_string_literal: true

module Community
  module LiquidGlassActionButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(pending_label: "Working", success_label: "Done") { "Run it" }

      def tinted
        render_component(size: :lg, material: :tinted, class: "bg-primary text-primary-foreground",
                         pending_label: "Deploying", success_label: "Deployed") { "Deploy" }
      end

      def small = render_component(size: :sm, success_label: "Saved") { "Save" }
      def own_icon = render_component(icon: :plus, pending_label: "Adding", success_label: "Added", reset_after: 2400) { "Add to cart" }
      def disabled = render_component(disabled: true) { "Not now" }
    end
  end
end
