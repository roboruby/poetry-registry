# frozen_string_literal: true

module Community
  module MagicuiSmoothCursor
    # A smooth cursor: one per page, it hides the system cursor and draws
    # its own, which springs after the mouse, turns to face the direction
    # of travel and squeezes a little while it moves. The default is an
    # arrowhead in the theme's foreground; a content block replaces it.
    # The server renders it hidden, since no cursor is anywhere until the
    # browser reports one; touch screens and coarse pointers never show it
    # and keep their own cursor.
    #
    # Adapted from Magic UI's smooth-cursor (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example The default arrowhead, once in a layout
    #   <%= magicui_smooth_cursor %>
    # @example A custom cursor
    #   <%= magicui_smooth_cursor { tag.span(class: "block size-4 rounded-full bg-chart-1") } %>
    class Component < Poetry::Core::Component
      helper :magicui_smooth_cursor

      AGENT_RULES = [
        "Render it once per page (a layout is a good home); it replaces the cursor over the whole page.",
        "The cursor is decoration (aria-hidden): never put information or controls in it.",
        "class: on the cursor recolours the default arrowhead, text-chart-1 for example."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-smooth-cursor" do
            register
          end
        end
      end

      part "magicui-smooth-cursor", "The fixed, click-through cursor that springs after the mouse | states: data-active (a mouse has moved on the page)"

      def root_attributes
        super("aria-hidden" => "true")
      end

      def shadow_id = @shadow_id ||= "#{poetry_instance_id("magicui-smooth-cursor")}-shadow"
    end
  end
end
