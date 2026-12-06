# frozen_string_literal: true

module Community
  module MagicuiCoolMode
    # Wraps any content (a button, a link, a card) so that pressing and
    # holding it sprays particles from the pointer: circles in random
    # colors, an emoji or short text, or an image. They fly up, spin and
    # fall off the page. The wrapper is a plain span; the particles are
    # made by a Stimulus controller on a fixed overlay, so the server
    # renders only the content.
    #
    # Adapted from Magic UI's cool-mode (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example An emoji burst on a button
    #   <%= magicui_cool_mode(particle: "🔥") { poetry_button { "Press and hold" } } %>
    class Component < Poetry::Core::Component
      helper :magicui_cool_mode

      # The wrapper sits inline in running text: the template's final
      # newline would print a space after the wrapped words.
      strip_trailing_whitespace

      AGENT_RULES = [
        "Wrap one control or a short piece of content; the effect runs while the pointer is held down on it.",
        "particle: is \"circle\", an emoji or short text, or an image URL (http, https or a path starting with /). The effect does not run under reduced motion."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-cool-mode" do
            register
            value :particle, from: :particle
            value :size, from: :size
            value :speed_horz, from: :speed_horz
            value :speed_up, from: :speed_up
          end
        end
      end

      option :particle, :string, default: "circle", doc: "circle, an emoji or short text, or an image URL (http, https or starting with /)."
      option :size, :integer, doc: "Particle size in pixels; random among 15, 20, 25, 35 and 45 when unset."
      option :speed_horz, :float, doc: "Sideways speed; random up to 10 when unset."
      option :speed_up, :float, doc: "Upward speed; random up to 25 when unset."

      part "magicui-cool-mode", "The wrapper span around the content"
    end
  end
end
