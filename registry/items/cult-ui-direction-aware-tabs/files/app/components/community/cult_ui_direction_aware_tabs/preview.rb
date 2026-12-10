# frozen_string_literal: true

module Community
  module CultUiDirectionAwareTabs
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Plans") do |tabs|
          tabs.with_tab("Monthly") { "Billed every month, cancel at any time." }
          tabs.with_tab("Yearly") { "Two months free when billed once a year." }
          tabs.with_tab("Lifetime") { "One payment, every update for good." }
        end
      end

      def rounded
        render_component(label: "Library", rounded: "rounded-[8px]", rounded_inner: "rounded-[5px]") do |tabs|
          tabs.with_tab("Music") { "Albums, playlists and stations." }
          tabs.with_tab("Podcasts") { "Shows you follow, newest first." }
        end
      end
    end
  end
end
