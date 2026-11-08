# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedBackground
    class Preview < Poetry::Core::Preview::Base
      TABS = %w[Home About Services Contact].freeze

      def default = tabs
      def hover = tabs(hover: true, default_value: nil)

      private

      def tabs(**options)
        render_component(default_value: "Home", class: "flex gap-1",
                         background_class: "rounded-lg bg-muted", **options) do |row|
          TABS.each do |tab|
            row.with_item(id: tab, class: "px-2 py-0.5 text-muted-foreground data-[checked=true]:text-foreground") { tab }
          end
        end
      end
    end
  end
end
