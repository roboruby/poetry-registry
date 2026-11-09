# frozen_string_literal: true

module Community
  module LucideAnimatedGitPullRequestClosed
    # The Lucide git-pull-request-closed icon, animated: the circles and stems draw in turn while the close cross fades in. It
    # renders at rest and animates with CSS on hover or keyboard focus,
    # or while a host element marked data-lucide-animated-host is hovered
    # or focused (trigger: :host), or while a script sets
    # data-animate="true". Decorative: hidden from assistive technology,
    # so the link or button around it carries the label.
    #
    # Adapted from lucide-animated/git-pull-request-closed (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_git_pull_request_closed(size: 20, trigger: :host) %> Close pull request
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_git_pull_request_closed

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-git-pull-request-closed", "The inline root holding the svg"
      part "lucide-animated-git-pull-request-closed-source", "The upper left circle, which draws itself in first"
      part "lucide-animated-git-pull-request-closed-line", "The vertical line under the source circle, which draws in from its far end"
      part "lucide-animated-git-pull-request-closed-cross", "The two strokes of the close cross, which fade in together"
      part "lucide-animated-git-pull-request-closed-stem", "The short stem above the target circle, which draws in from its far end"
      part "lucide-animated-git-pull-request-closed-target", "The lower right circle, which draws itself in last"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-git-pull-request-closed", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
