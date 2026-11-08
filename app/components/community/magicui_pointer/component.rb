# frozen_string_literal: true

module Community
  module MagicuiPointer
    # A custom pointer: placed as the child of any element, it hides the
    # system cursor over that element and draws its own in its place, an
    # arrow by default or whatever the content block gives (an emoji, a
    # dot, an icon). The pointer grows in when the mouse enters the parent,
    # follows it, and shrinks away when it leaves. The server renders it
    # hidden, since no pointer is over anything until the browser says so.
    #
    # Adapted from Magic UI's pointer (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example The default arrow over a card
    #   <div class="relative">
    #     <%= poetry_card { "Hover me" } %>
    #     <%= magicui_pointer %>
    #   </div>
    # @example An emoji pointer
    #   <%= magicui_pointer { tag.span("👆", class: "text-2xl") } %>
    class Component < Poetry::Core::Component
      helper :magicui_pointer

      AGENT_RULES = [
        "Place it as the last child of the element it covers; that parent loses its system cursor.",
        "The pointer is decoration (aria-hidden): never put information or controls in it.",
        "class: on the pointer recolours the default arrow, text-chart-1 for example."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-pointer" do
            register
          end
        end
      end

      part "magicui-pointer", "The fixed, click-through pointer that follows the mouse | states: data-active (the mouse is over the parent)"

      def root_attributes
        super("aria-hidden" => "true")
      end
    end
  end
end
