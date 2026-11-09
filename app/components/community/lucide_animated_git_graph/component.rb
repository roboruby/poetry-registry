# frozen_string_literal: true

module Community
  module LucideAnimatedGitGraph
    # The Lucide git-graph icon, animated: its circles and strokes draw
    # themselves in one after another, circles first, then the links, then
    # the last circle. It renders at rest and animates with CSS on hover or
    # keyboard focus, or while a host element marked
    # data-lucide-animated-host is hovered or focused (trigger: :host), or
    # while a script sets data-animate="true". Decorative: hidden from
    # assistive technology, so the link or button around it carries the label.
    #
    # Adapted from lucide-animated/git-graph (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_git_graph(size: 16, trigger: :host) %> View history
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_git_graph

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-git-graph", "The inline root holding the svg"
      part "lucide-animated-git-graph-top-left", "The top left circle"
      part "lucide-animated-git-graph-left-link", "The link between the left circles"
      part "lucide-animated-git-graph-bottom-left", "The bottom left circle"
      part "lucide-animated-git-graph-trunk", "The vertical trunk"
      part "lucide-animated-git-graph-top-right", "The top right circle"
      part "lucide-animated-git-graph-arc", "The curve into the right circle"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-git-graph", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
