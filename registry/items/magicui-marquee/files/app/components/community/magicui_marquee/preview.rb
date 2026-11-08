# frozen_string_literal: true

module Community
  module MagicuiMarquee
    class Preview < Poetry::Core::Preview::Base
      NAMES = %w[Jack Jill John Jane Jenny James].freeze

      def default = names
      def reverse = names(reverse: true, pause_on_hover: true)
      def vertical = names(vertical: true, class: "h-64")

      private

      def names(**options)
        render_component(label: "Names", **options) do
          safe_join(NAMES.map { |name| tag.div(name, class: "rounded-xl border bg-card px-4 py-2 text-card-foreground") })
        end
      end
    end
  end
end
