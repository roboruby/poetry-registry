# frozen_string_literal: true

module Community
  module MagicuiAnimatedList
    class Preview < Poetry::Core::Preview::Base
      EVENTS = [ "Payment received", "User signed up", "New message", "New event" ].freeze

      def default = events_list
      def quick = events_list(delay: 400)

      private

      def events_list(**options)
        render_component(class: "w-full max-w-sm", **options) do |list|
          EVENTS.each do |event|
            list.with_item { tag.div(event, class: "rounded-xl border bg-card p-4 text-card-foreground shadow-sm") }
          end
        end
      end
    end
  end
end
