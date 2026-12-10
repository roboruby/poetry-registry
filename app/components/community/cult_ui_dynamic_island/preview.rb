# frozen_string_literal: true

module Community
  module CultUiDynamicIsland
    class Preview < Poetry::Core::Preview::Base
      def default
        island
      end

      def compact
        island(size: :compact)
      end

      def queued
        island(queue: [ [ :compact, 1000 ], [ :large, 1200 ] ])
      end

      private

      def island(**options)
        render_component(class: "h-auto py-8", **options) do |island|
          island.with_state(size: :compact, class: "flex h-full items-center justify-between px-4 text-white") do
            safe_join([ island.dynamic_description("Now playing", class: "text-sm"),
                        island.dynamic_title("3:12", class: "text-sm font-semibold") ])
          end
          island.with_state(size: :large, class: "flex h-full items-center justify-center text-white") do
            island.dynamic_title("Up next", class: "text-2xl font-black tracking-tighter")
          end
          island.with_fallback(class: "flex h-full items-center justify-center text-sm text-white") { "Idle" }
        end
      end
    end
  end
end
