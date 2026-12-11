# frozen_string_literal: true

module Community
  module CultUiHaloSelect
    class Preview < Poetry::Core::Preview::Base
      ENVIRONMENTS = [
        { value: "prod", label: "Production" },
        { value: "staging", label: "Staging" },
        { value: "dev", label: "Development" },
        { value: "preview", label: "Preview", disabled: true },
        { value: "edge", label: "Edge" }
      ].freeze

      def default
        render_component(items: ENVIRONMENTS, placeholder: "Choose environment", "aria-label": "Environment")
      end

      def translucent
        render_component(items: ENVIRONMENTS, placeholder: "Choose environment", translucent: true,
                         "aria-label": "Environment")
      end

      def chosen
        render_component(items: ENVIRONMENTS, value: "staging", translucent: true, "aria-label": "Environment")
      end

      def loading
        render_component(items: ENVIRONMENTS, placeholder: "Choose environment", loading: true,
                         "aria-label": "Environment")
      end

      def disabled
        render_component(items: ENVIRONMENTS, value: "prod", disabled: true, "aria-label": "Environment")
      end

      def empty
        render_component(items: [], placeholder: "No data", "aria-label": "Data source")
      end
    end
  end
end
