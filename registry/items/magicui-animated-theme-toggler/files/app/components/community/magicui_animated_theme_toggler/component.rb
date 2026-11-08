# frozen_string_literal: true

module Community
  module MagicuiAnimatedThemeToggler
    # An icon button that switches the page between light and dark. A moon
    # shows in light mode and a sun in dark, chosen by CSS off the root's
    # .dark class, so the server renders the right glyph with no script.
    # A click toggles .dark inside a View Transition, revealing the new
    # theme through a clip-path that grows from the button (or the viewport
    # centre) as a circle, square, triangle, diamond, hexagon, rectangle or
    # star. Browsers without View Transitions, and visitors who ask for
    # reduced motion, get the switch at once. The choice is stored where
    # poetry_color_scheme_script reads it.
    #
    # Adapted from magicui's animated-theme-toggler (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui.
    #
    # @example In a header
    #   <%= magicui_animated_theme_toggler %>
    # @example A star from the middle of the screen
    #   <%= magicui_animated_theme_toggler(shape: :star, from_center: true, duration: 700) %>
    class Component < Poetry::Core::Component
      helper :magicui_animated_theme_toggler

      SHAPES = %i[circle square triangle diamond hexagon rectangle star].freeze

      AGENT_RULES = [
        "The page's dark mode is the .dark class on <html>; render poetry_color_scheme_script in the layout head so the choice survives a reload.",
        "shape: is the reveal's outline; from_center: true grows it from the viewport centre instead of the button."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-animated-theme-toggler" do
            register
            value :shape, from: :shape
            value :duration, from: :duration
            value :from_center, from: :from_center
            action :toggle, on: :click
          end
        end
      end

      option :shape, :symbol, default: :circle, doc: "The reveal's outline: circle, square, triangle, diamond, hexagon, rectangle or star."
      option :duration, :integer, default: 400, doc: "The reveal's length in milliseconds."
      option :from_center, :boolean, default: false, doc: "Grows the reveal from the viewport centre instead of the button."

      validates :shape, inclusion: { in: SHAPES }

      part "magicui-animated-theme-toggler", "The Button itself - the controller rides here"
      part "magicui-animated-theme-toggler-moon", "The moon, shown in light mode"
      part "magicui-animated-theme-toggler-sun", "The sun, shown in dark mode"

      private

      # The composed Button, wearing this component's root markup (Button keeps its own data-component).
      def button
        label = t("community.magicui_animated_theme_toggler.toggle", default: "Toggle theme")
        Poetry::Ui::Button::Component.new({ variant: :ghost, size: :icon, label: }.merge(root_attributes.except("data-component")))
      end
    end
  end
end
