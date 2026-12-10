# frozen_string_literal: true

module Community
  module CultUiAgentSuggestCardStack
    # A fixed-size illustration of an agent's suggestions, drawn as one SVG
    # (444 by 178 units): a header card behind (badge, title, number) and a
    # front card over it with two suggestion rows (logo, title, "bot" badge,
    # a progress bar that is green, red or both) and a commit button. Only
    # the first two suggestions are drawn; the rest are ignored. Every
    # colour is an option; the defaults follow the theme, with the item's own
    # green for the badge and the bars and its own red for failures. The
    # drawing scales down to fit a narrow container.
    #
    # Adapted from cult-ui's agent-suggest-card-stack (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The demo's three suggestions
    #   <%= cult_ui_agent_suggest_card_stack(header_title: "Suggestions", header_badge: "3", commit_button_text: "Apply", suggestions: [{ title: "Update auth config", progress: 100, status: "success" }, { title: "Fix type errors", progress: 65, status: "mixed", mixed_progress: { success: 2, error: 1 } }]) %>
    # @example Another logo, given as SVG at 16 by 16 units
    #   <%= cult_ui_agent_suggest_card_stack { tag.circle(cx: 8, cy: 8, r: 8, fill: "currentColor") } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_agent_suggest_card_stack

      GREEN = "#388e4a"
      RED = "#c63d3d"
      DEFAULT_SUGGESTIONS = [
        { title: "Vercel", progress: 8, status: "success" },
        { title: "Vercel", progress: 8, status: "mixed", mixed_progress: { success: 92, error: 8 } }
      ].freeze

      AGENT_RULES = [
        "suggestions: is an array of {title:, progress:, status:, mixed_progress:} hashes; only the first two are drawn.",
        "status: is success, error or mixed; the first row is always drawn green, and a mixed row reads mixed_progress: {success:, error:}.",
        "Colour options take any CSS colour, including var(--token) and color-mix(); the defaults follow the theme.",
        "The logo is the content block, as SVG markup at 16 by 16 units; with none the item draws its own glyph."
      ].freeze

      option :width, :integer, default: 444, doc: "The drawing's width in pixels; it still shrinks to fit its container."
      option :height, :integer, default: 178, doc: "The drawing's height in pixels."
      option :header_title, :string, default: "Adding a #5347", doc: "The title on the back card."
      option :header_badge, :string, default: "Open", doc: "The badge on the back card."
      option :suggestions, ActiveModel::Type::Value.new, default: DEFAULT_SUGGESTIONS,
                                                          doc: "Two rows as {title:, progress:, status:, mixed_progress:} hashes; progress is 0 to 100."
      option :commit_button_text, :string, default: "Commit to main", doc: "The commit button's label."
      option :background_color, :string, default: "transparent", doc: "The fill behind both cards."
      option :card_fill, :string, default: "var(--card)", doc: "The cards' fill."
      option :card_stroke, :string, default: "var(--border)", doc: "The cards' outline."
      option :border_color, :string, doc: "Replaces card_stroke when given."
      option :text_color, :string, default: "var(--foreground)", doc: "Titles and the default logo."
      option :muted_text_color, :string, default: "var(--muted-foreground)", doc: "The number on the back card."
      option :badge_color, :string, default: GREEN, doc: "The back card's badge."
      option :badge_text_color, :string, default: "var(--primary-foreground)", doc: "The badge's text."
      option :bot_badge_color, :string, default: "var(--muted)", doc: "The disc behind the eye icon."
      option :bot_badge_text_color, :string, default: "var(--muted-foreground)", doc: "The bot badges' text."
      option :bot_badge_stroke_color, :string, default: "var(--border)", doc: "The bot badges' outline."
      option :eye_icon_color, :string, default: "var(--muted-foreground)", doc: "The eye icon."
      option :progress_bar_background, :string, default: "color-mix(in oklab, var(--muted) 85%, #{GREEN} 15%)", doc: "The bars' track."
      option :progress_bar_stroke_color, :string, default: "var(--border)", doc: "The bars' outline."
      option :mixed_progress_separator_color, :string, default: "color-mix(in oklab, var(--foreground) 12%, transparent)",
                                                       doc: "The line between the halves of a mixed bar."
      option :success_color, :string, default: "color-mix(in oklab, #{GREEN} 50%, var(--muted))", doc: "The success part of a bar."
      option :error_color, :string, default: "color-mix(in oklab, #{RED} 50%, var(--muted))", doc: "The error part of a bar."
      option :commit_button_fill, :string, default: "var(--muted)", doc: "The commit button's fill."
      option :commit_button_stroke, :string, default: "var(--border)", doc: "The commit button's outline."
      option :commit_button_text_color, :string, default: "var(--foreground)", doc: "The commit button's text."

      part "cult-ui-agent-suggest-card-stack", "The SVG drawing, a labelled image"
      part "cult-ui-agent-suggest-card-stack-header-card", "The back card with the badge, title and number"
      part "cult-ui-agent-suggest-card-stack-main-card", "The front card holding both rows and the button"
      part "cult-ui-agent-suggest-card-stack-row-primary", "The first suggestion's logo, title and bot badge"
      part "cult-ui-agent-suggest-card-stack-progress-primary", "The first suggestion's bar"
      part "cult-ui-agent-suggest-card-stack-row-secondary", "The second suggestion's logo, title, bot badge and time"
      part "cult-ui-agent-suggest-card-stack-progress-secondary", "The second suggestion's bar, green, red or mixed"
      part "cult-ui-agent-suggest-card-stack-commit-button", "The commit button drawn at the card's foot"

      # The root: an image with the drawing's size and viewBox.
      def root_attributes
        super("width" => width, "height" => height, "viewBox" => "0 0 444 178", "fill" => "none",
              "xmlns" => "http://www.w3.org/2000/svg", "role" => "img", "aria-label" => "Agent suggestion card stack")
      end

      private

      def stroke = border_color.presence || card_stroke

      def rows
        @rows ||= begin
          list = Array(suggestions).map { |item| item.to_h.with_indifferent_access }
          [ list[0] || DEFAULT_SUGGESTIONS[0].with_indifferent_access, list[1] || DEFAULT_SUGGESTIONS[1].with_indifferent_access ]
        end
      end

      def first = rows[0]
      def second = rows[1]
      def first_title = first[:title].presence || "Vercel"
      def second_title = second[:title].presence || "Vercel"

      # Good enough for compact labels in a fixed-size drawing.
      def estimate_width(value) = [ 26, (value.to_s.length * 6.2).round ].max

      def first_bar_width = num([ 29, first[:progress].to_f * 3.76 ].max)
      def second_bar_width = num([ 27, second[:progress].to_f * 3.52 ].max)
      def mixed_width = num([ 27, ((second.dig(:mixed_progress, :success) || 8).to_f / 100) * 352 ].max)
      def first_badge_x = [ 332, 42 + estimate_width(first_title) + 10 ].min
      def second_badge_x = [ 312, 22 + estimate_width(second_title) + 10 ].min
      def second_time_x = [ 344, second_badge_x + 41 ].min

      # A number without a trailing ".0".
      def num(value) = (value % 1).zero? ? value.to_i : value.round(4)

      def backdrop_id = @backdrop_id ||= poetry_instance_id("cult-ui-agent-suggest-card-stack")
      def back_shadow_id = "#{backdrop_id}-shadow-back"
      def front_shadow_id = "#{backdrop_id}-shadow-front"
      def first_clip_id = "#{backdrop_id}-progress-1"
      def second_clip_id = "#{backdrop_id}-progress-2"

      def second_fill = second[:status].to_s == "error" ? error_color : success_color
      def mixed? = second[:status].to_s == "mixed"
    end
  end
end
