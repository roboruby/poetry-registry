# frozen_string_literal: true

module Community
  module AstryxComponentKbd
    # A keyboard shortcut shown as a row of key badges. keys: "mod+k" is
    # split on "+" (each key read without case or the spaces round it) into
    # one Poetry kbd per key, each hidden from assistive technology, inside
    # a span with role="img" whose accessible name speaks the keys as words:
    # "Control + K". The name is the component's own; a caller's role: and
    # aria-label: give way to it, and aria-labelledby: still names it from
    # visible text.
    #
    # mod and ctrl show Ctrl, alt Alt, shift Shift and meta Win; enter (or
    # return) ↵, backspace ⌫, tab ⇥ and the arrows their symbols; escape (or
    # esc) Esc; plus a literal "+"; any other key in capitals. That is what
    # the server renders. In the browser on an Apple platform the
    # controller shows ⌘ for mod and meta, ⌃ ⌥ ⇧ for ctrl, alt and shift,
    # and speaks mod as Command. The server writes the Apple text into the
    # controller's values, so the controller only flips; a shortcut with
    # none of those modifiers takes no controller. Every name is looked up
    # under community.astryx_component_kbd, with the original's English as
    # the default.
    #
    # Adapted from Astryx's Kbd (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Kbd/Kbd.tsx
    # at v0.7.22, with its platform test from utils/isApplePlatform.ts and
    # its English names from locales/en.json.
    #
    # @example In a sentence
    #   <p>Press <%= astryx_component_kbd(keys: "mod+k") %> to open the command palette.</p>
    # @example At the end of a menu row
    #   <%= astryx_component_kbd(keys: "mod+shift+z") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_kbd

      AGENT_RULES = [
        "keys: is one string of keys joined by \"+\" (\"mod+k\", \"shift+enter\"); the component takes no content block.",
        "Write mod rather than ctrl or meta: it shows Ctrl, and ⌘ on an Apple platform.",
        "It only shows the keys: listen for the shortcut in your own code. In a tooltip, write the shortcut in the tooltip's text."
      ].freeze

      # Two names for one key.
      ALIASES = { "esc" => "escape", "return" => "enter" }.freeze

      # What a key shows on every platform.
      SYMBOLS = {
        "enter" => "↵", "backspace" => "⌫", "tab" => "⇥", "up" => "↑", "down" => "↓",
        "left" => "←", "right" => "→", "plus" => "+"
      }.freeze

      # What a modifier shows on an Apple platform.
      APPLE_SYMBOLS = { "mod" => "⌘", "meta" => "⌘", "ctrl" => "⌃", "alt" => "⌥", "shift" => "⇧" }.freeze

      # The name a key shows as text on the server and off Apple platforms.
      SHORT_NAMES = {
        "mod" => "control_short", "ctrl" => "control_short", "alt" => "alt_short",
        "shift" => "shift_short", "meta" => "windows_short", "escape" => "escape_short"
      }.freeze

      # The name a key is spoken by; mod is Control, or Command on an Apple
      # platform. Any other key is spoken in capitals.
      SPOKEN_NAMES = {
        "ctrl" => "control", "alt" => "alt", "shift" => "shift", "enter" => "enter",
        "backspace" => "backspace", "escape" => "escape", "tab" => "tab", "up" => "up",
        "down" => "down", "left" => "left", "right" => "right", "plus" => "plus"
      }.freeze

      # The original's English for each name, the default of its lookup.
      ENGLISH = {
        "alt" => "Alt", "alt_short" => "Alt", "backspace" => "Backspace", "command" => "Command",
        "control" => "Control", "control_short" => "Ctrl", "down" => "Down arrow", "enter" => "Enter",
        "escape" => "Escape", "escape_short" => "Esc", "left" => "Left arrow", "plus" => "Plus",
        "right" => "Right arrow", "shift" => "Shift", "shift_short" => "Shift", "tab" => "Tab",
        "up" => "Up arrow", "windows_short" => "Win", "shortcut" => "%{shortcut} + %{key}"
      }.freeze

      use_stimulus do
        on :root, if: :flips? do
          controller :"community--astryx-component-kbd" do
            register
            value :apple_keys
            value :apple_label
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :key, if: :flips? do
          controller :"community--astryx-component-kbd" do
            target :key
          end
        end
      end

      option :keys, :string, required: true,
                             doc: "The shortcut: keys joined by \"+\", such as \"mod+k\" or \"shift+enter\"."

      part "astryx-component-kbd", "The shortcut: an inline row with role=\"img\", named by its keys as words"

      # Nothing to show when keys: holds no key ("+").
      # @api private
      def render? = parsed_keys.any?

      # The row, one Poetry kbd per key.
      # @api private
      def call
        badges = parsed_keys.map do |key|
          attrs = { "aria-hidden" => "true", **stimulus_attributes_for(:key) }.symbolize_keys
          render(Poetry::Ui::Kbd::Component.new(**attrs)) { shown(key) }
        end
        element_tag(:span, safe_join(badges), **root_attributes)
      end

      # The root's attributes: the role and the spoken name win over a
      # caller's, as the original's do.
      def root_attributes
        super.except("role", "aria-label", :role, :"aria-label").merge("role" => "img", "aria-label" => spoken(apple: false))
      end

      # What each key shows on an Apple platform, for the controller.
      def apple_keys = parsed_keys.map { |key| APPLE_SYMBOLS.fetch(key) { shown(key) } }

      # The spoken name on an Apple platform, for the controller.
      def apple_label = spoken(apple: true)

      # Whether an Apple platform shows anything differently.
      def flips? = parsed_keys.any? { APPLE_SYMBOLS.key?(_1) }

      private

      # The keys, in order: lower case, trimmed, aliases resolved, empty
      # ones ("shift++") dropped.
      def parsed_keys
        @parsed_keys ||= keys.to_s.split("+").map { _1.strip.downcase }.reject(&:empty?).map { ALIASES.fetch(_1, _1) }
      end

      # What a key shows on the server and off Apple platforms.
      def shown(key)
        return say(SHORT_NAMES[key]) if SHORT_NAMES.key?(key)

        SYMBOLS.fetch(key) { key.upcase }
      end

      # The shortcut's spoken name, each key's name joined by the catalog's
      # combination ("Control + K").
      def spoken(apple:)
        words = parsed_keys.map do |key|
          if key == "mod" then say(apple ? "command" : "control")
          elsif SPOKEN_NAMES.key?(key) then say(SPOKEN_NAMES[key])
          else key.upcase
          end
        end
        words.reduce { |shortcut, key| t("community.astryx_component_kbd.shortcut", shortcut:, key:, default: ENGLISH["shortcut"]) }
      end

      def say(entry) = t("community.astryx_component_kbd.key.#{entry}", default: ENGLISH.fetch(entry))
    end
  end
end
