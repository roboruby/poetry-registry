# frozen_string_literal: true

module Community
  module CultUiMergingBubbles
    # Two round bubbles that run into each other, drawn as one dumbbell
    # outline on a muted fill, with an icon centred in each bubble and a
    # faint plus between them. One SVG in four sizes; the icons and the plus
    # sit by percentage of the width, so the whole bubble shrinks with its
    # container (max-w-full) and everything keeps its place. The icons are
    # the Next.js and Vercel marks (start_logo: and end_logo:) or any markup
    # given to the start_icon and end_icon slots, which wins. No JavaScript.
    #
    # Adapted from cult-ui's merging-bubbles (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The two logos
    #   <%= cult_ui_merging_bubbles(start_logo: :nextjs, end_logo: :vercel) %>
    #
    # @example Own icons in a small bubble, without the plus
    #   <%= cult_ui_merging_bubbles(size: :sm, show_plus: false) do |c| %>
    #     <% c.with_start_icon do %>
    #       <svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="7" fill="currentColor"/></svg>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_merging_bubbles

      AGENT_RULES = [
        "size: is :xs, :sm, :md (the default) or :lg; the bubble shrinks with its container, never wider than it.",
        "start_logo: and end_logo: take :nextjs or :vercel; the start_icon and end_icon slots take any SVG and win over them.",
        "A slot's SVG is stretched to fill its box; give it a viewBox."
      ].freeze

      SIZES = %i[xs sm md lg].freeze
      LOGOS = %i[nextjs vercel].freeze

      # width and height of the drawing in pixels, the classes that size the
      # icon box by percentage of the width, and the plus's font size.
      DIMENSIONS = {
        xs: { width: 160, height: 72, icon: "w-[15%]", plus: "text-[12px]" },
        sm: { width: 200, height: 88, icon: "w-[16%]", plus: "text-[16px]" },
        md: { width: 280, height: 124, icon: "w-[17.142857%]", plus: "text-[22px]" },
        lg: { width: 400, height: 176, icon: "w-[16%]", plus: "text-[28px]" }
      }.freeze

      PATH = "M88,168c-44.18,0-80-35.82-80-80S43.82,8,88,8c17.57,0,33.78,5.66,46.97,15.26,12.22,8.9,25.94,16.74,41.03,16.74h0c15.09,0,28.81-7.84,41.03-16.74C230.22,13.66,246.43,8,264,8c44.18,0,80,35.82,80,80s-35.82,80-80,80c-17.57,0-33.78-5.66-46.97-15.26-12.22-8.9-25.94-16.74-41.03-16.74h0c-15.09,0-28.81,7.84-41.03,16.74C121.78,162.34,105.57,168,88,168Z"

      option :size, :symbol, default: :md, doc: "xs 160 by 72 px, sm 200 by 88, md 280 by 124 or lg 400 by 176."
      option :show_plus, :boolean, default: true, doc: "The faint plus between the two bubbles."
      option :start_logo, :symbol, doc: "The left bubble's mark: :nextjs or :vercel. The start_icon slot wins."
      option :end_logo, :symbol, doc: "The right bubble's mark: :nextjs or :vercel. The end_icon slot wins."

      renders_one :start_icon, doc: "SVG markup for the left bubble, stretched to fill its box."
      renders_one :end_icon, doc: "SVG markup for the right bubble, stretched to fill its box."

      validates :size, inclusion: { in: SIZES }
      validates :start_logo, inclusion: { in: LOGOS }, allow_nil: true
      validates :end_logo, inclusion: { in: LOGOS }, allow_nil: true

      part "cult-ui-merging-bubbles", "The bubble"
      part "cult-ui-merging-bubbles-drawing", "The dumbbell outline"
      part "cult-ui-merging-bubbles-plus", "The plus between the bubbles"
      part "cult-ui-merging-bubbles-start-icon", "The left bubble's icon"
      part "cult-ui-merging-bubbles-end-icon", "The right bubble's icon"

      private

      def dimensions = DIMENSIONS.fetch(size)

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-merging-bubbles")

      def gradient_id(number) = "#{base_id}-next-gradient#{number}"
    end
  end
end
