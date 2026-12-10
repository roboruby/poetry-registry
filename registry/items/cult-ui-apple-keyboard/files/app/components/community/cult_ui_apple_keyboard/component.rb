# frozen_string_literal: true

module Community
  module CultUiAppleKeyboard
    # A Mac Magic Keyboard drawn as a picture: an aluminium case holding the
    # function row (esc, F1 to F12 with their glyphs, Touch ID), the number,
    # QWERTY, home and shift rows, and the bottom row with the space bar and
    # the arrow cluster. It takes no options and has no behaviour: the keys
    # are not controls, so they carry no tab stops and no names, and keep the
    # original's pressed look on :active.
    #
    # The keys are rows of data (ROWS, BOTTOM_ROW, ARROWS), each drawn by one
    # method. The unit widths per breakpoint and the corner rounding are the
    # original's; the glyphs are Tabler's outline icons at the original's
    # sizes and a 1.5 stroke. The keyboard is wider than its panel at a phone
    # width, so it is its own horizontal scroll region.
    #
    # Adapted from cult-ui's apple-keyboard (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Icon paths are
    # from Tabler Icons (MIT, Copyright (c) 2020-2026 Paweł Kuna).
    #
    # @example A keyboard in a column
    #   <%= cult_ui_apple_keyboard %>
    class Component < Poetry::Core::Component
      helper :cult_ui_apple_keyboard

      # Tabler outline icons: the inner SVG markup of each glyph, on a 24 unit grid.
      ICONS = {
        brightness_down: '<path d="M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"/><path d="M12 5l0 .01"/><path d="M17 7l0 .01"/><path d="M19 12l0 .01"/><path d="M17 17l0 .01"/><path d="M12 19l0 .01"/><path d="M7 17l0 .01"/><path d="M5 12l0 .01"/><path d="M7 7l0 .01"/>',
        brightness_up: '<path d="M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"/><path d="M12 5l0 -2"/><path d="M17 7l1.4 -1.4"/><path d="M19 12l2 0"/><path d="M17 17l1.4 1.4"/><path d="M12 19l0 2"/><path d="M7 17l-1.4 1.4"/><path d="M6 12l-2 0"/><path d="M7 7l-1.4 -1.4"/>',
        layout_grid: '<path d="M4 5a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1l0 -4"/><path d="M14 5a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1l0 -4"/><path d="M4 15a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1l0 -4"/><path d="M14 15a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1l0 -4"/>',
        search: '<path d="M3 10a7 7 0 1 0 14 0a7 7 0 1 0 -14 0"/><path d="M21 21l-6 -6"/>',
        microphone: '<path d="M9 5a3 3 0 0 1 3 -3a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3a3 3 0 0 1 -3 -3l0 -5"/><path d="M5 10a7 7 0 0 0 14 0"/><path d="M8 21l8 0"/><path d="M12 17l0 4"/>',
        moon: '<path d="M12 3c.132 0 .263 0 .393 0a7.5 7.5 0 0 0 7.92 12.446a9 9 0 1 1 -8.313 -12.454l0 .008"/>',
        player_track_prev: '<path d="M21 5v14l-8 -7l8 -7"/><path d="M10 5v14l-8 -7l8 -7"/>',
        player_play: '<path d="M7 4v16l13 -8l-13 -8"/>',
        player_pause: '<path d="M6 6a1 1 0 0 1 1 -1h2a1 1 0 0 1 1 1v12a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1l0 -12"/><path d="M14 6a1 1 0 0 1 1 -1h2a1 1 0 0 1 1 1v12a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1l0 -12"/>',
        player_track_next: '<path d="M3 5v14l8 -7l-8 -7"/><path d="M14 5v14l8 -7l-8 -7"/>',
        volume_3: '<path d="M6 15h-2a1 1 0 0 1 -1 -1v-4a1 1 0 0 1 1 -1h2l3.5 -4.5a.8 .8 0 0 1 1.5 .5v14a.8 .8 0 0 1 -1.5 .5l-3.5 -4.5"/><path d="M16 10l4 4m0 -4l-4 4"/>',
        volume_2: '<path d="M15 8a5 5 0 0 1 0 8"/><path d="M6 15h-2a1 1 0 0 1 -1 -1v-4a1 1 0 0 1 1 -1h2l3.5 -4.5a.8 .8 0 0 1 1.5 .5v14a.8 .8 0 0 1 -1.5 .5l-3.5 -4.5"/>',
        volume: '<path d="M15 8a5 5 0 0 1 0 8"/><path d="M17.7 5a9 9 0 0 1 0 14"/><path d="M6 15h-2a1 1 0 0 1 -1 -1v-4a1 1 0 0 1 1 -1h2l3.5 -4.5a.8 .8 0 0 1 1.5 .5v14a.8 .8 0 0 1 -1.5 .5l-3.5 -4.5"/>',
        world: '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 0 0 -18 0"/><path d="M3.6 9h16.8"/><path d="M3.6 15h16.8"/><path d="M11.5 3a17 17 0 0 0 0 18"/><path d="M12.5 3a17 17 0 0 1 0 18"/>',
        math_lower: '<path d="M19 18l-14 -6l14 -6"/>',
        alt: '<path d="M4 16v-6a2 2 0 1 1 4 0v6"/><path d="M4 13h4"/><path d="M11 8v8h4"/><path d="M16 8h4"/><path d="M18 8v8"/>',
        command: '<path d="M7 9a2 2 0 1 1 2 -2v10a2 2 0 1 1 -2 -2h10a2 2 0 1 1 -2 2v-10a2 2 0 1 1 2 2h-10"/>',
        arrow_left: '<path d="M5 12l14 0"/><path d="M5 12l6 6"/><path d="M5 12l6 -6"/>',
        arrow_up: '<path d="M12 5l0 14"/><path d="M18 11l-6 -6"/><path d="M6 11l6 -6"/>',
        arrow_down: '<path d="M12 5l0 14"/><path d="M18 13l-6 6"/><path d="M6 13l6 6"/>',
        arrow_right: '<path d="M5 12l14 0"/><path d="M13 18l6 -6"/><path d="M13 6l6 6"/>'
      }.freeze

      # One key. size is a unit width, corner the one corner rounded further,
      # legend a word set on the key (placed by legend_at), symbol the shifted
      # character above the main one, secondary the small label under it, and
      # glyphs the icons as [name, size, classes].
      Key = Data.define(:char, :symbol, :secondary, :glyphs, :size, :corner, :legend, :legend_at, :char_class,
                        :kind, :dot) do
        def initialize(char: nil, symbol: nil, secondary: nil, glyphs: [], size: "1u", corner: nil, legend: nil,
                       legend_at: nil, char_class: nil, kind: :key, dot: false)
          super
        end
      end

      WIDTHS = {
        "1u" => "w-10 sm:w-11 md:w-12",
        "1.25u" => "w-[52px] sm:w-14 md:w-[60px]",
        "1.5u" => "w-[60px] sm:w-[68px] md:w-[72px]",
        "1.75u" => "w-[70px] sm:w-[78px] md:w-[84px]",
        "2u" => "w-[82px] sm:w-[90px] md:w-[98px]",
        "2.25u" => "w-[92px] sm:w-[100px] md:w-[110px]",
        "2.75u" => "w-[112px] sm:w-[122px] md:w-[134px]",
        "6.25u" => "w-[200px] sm:w-[260px] md:w-[300px]",
        "arrow" => "w-8 sm:w-9 md:w-10"
      }.freeze

      CORNERS = {
        top_left: "rounded-tl-xl",
        top_right: "rounded-tr-xl",
        bottom_left: "rounded-bl-xl",
        bottom_right: "rounded-br-xl"
      }.freeze

      FULL_HEIGHT = "h-10 sm:h-11 md:h-12"
      HALF_HEIGHT = "h-[19px] sm:h-[21px] md:h-[23px]"

      LEGEND_PLACES = {
        center: "",
        bottom_left: "absolute bottom-1 left-2",
        bottom_right: "absolute right-2 bottom-1"
      }.freeze

      # A function key: its glyph at 12 px, and its F label.
      def self.fn(label, icon, size: 12, glyphs: nil)
        Key.new(glyphs: glyphs || [ [ icon, size, nil ] ], secondary: label)
      end

      # The bottom row's modifier keys carry a glyph shifted toward the
      # corner and the word under it.
      def self.modifier(icon, word, icon_class, size: "1u", corner: nil)
        Key.new(glyphs: [ [ icon, 14, icon_class ] ], secondary: word, size: size, corner: corner)
      end

      FUNCTION_ROW = [
        Key.new(size: "1.5u", corner: :top_left, legend: "esc", legend_at: :center),
        fn("F1", :brightness_down), fn("F2", :brightness_up), fn("F3", :layout_grid), fn("F4", :search),
        fn("F5", :microphone), fn("F6", :moon), fn("F7", :player_track_prev),
        fn("F8", nil, glyphs: [ [ :player_play, 11, "-mr-0.5" ], [ :player_pause, 11, nil ] ]),
        fn("F9", :player_track_next), fn("F10", :volume_3), fn("F11", :volume_2), fn("F12", :volume),
        Key.new(kind: :touch_id, corner: :top_right)
      ].freeze

      NUMBER_ROW = [
        *[ %w[` ~], %w[1 !], %w[2 @], %w[3 #], %w[4 $], %w[5 %], %w[6 ^], %w[7 &], %w[8 *], %w[9 (], %w[0 )],
          %w[- _], %w[= +] ].map { |char, symbol| Key.new(char: char, symbol: symbol) },
        Key.new(size: "1.5u", legend: "delete", legend_at: :bottom_right)
      ].freeze

      QWERTY_ROW = [
        Key.new(size: "1.5u", legend: "tab", legend_at: :bottom_left),
        *%w[Q W E R T Y U I O P].map { |char| Key.new(char: char) },
        Key.new(char: "]", symbol: "{", char_class: "translate-y-2 text-[12px]"),
        Key.new(char: "]", symbol: "}", char_class: "translate-y-2 text-[12px]"),
        Key.new(char: "\\", symbol: "|", char_class: "translate-y-2 text-[12px]")
      ].freeze

      HOME_ROW = [
        Key.new(size: "1.75u", legend: "caps lock", legend_at: :bottom_left, dot: true),
        *%w[A S D F G H J K L].map { |char| Key.new(char: char) },
        Key.new(char: ";", symbol: ":"),
        Key.new(char: "'", symbol: '"'),
        Key.new(size: "1.75u", legend: "return", legend_at: :bottom_right)
      ].freeze

      SHIFT_ROW = [
        Key.new(size: "2.25u", legend: "shift", legend_at: :bottom_left),
        *%w[Z X C V B N M].map { |char| Key.new(char: char) },
        Key.new(char: ",", symbol: "<"),
        Key.new(char: ".", symbol: ">"),
        Key.new(char: "/", symbol: "?"),
        Key.new(size: "2.25u", legend: "shift", legend_at: :bottom_right)
      ].freeze

      SHIFTED = "-translate-y-1 translate-x-3"

      BOTTOM_ROW = [
        Key.new(corner: :bottom_left, glyphs: [ [ :world, 14, "-translate-x-2.5 translate-y-2" ] ]),
        modifier(:math_lower, "control", "-translate-y-1 translate-x-3 rotate-90"),
        modifier(:alt, "option", SHIFTED),
        modifier(:command, "command", SHIFTED, size: "1.25u"),
        Key.new(kind: :space),
        modifier(:command, "command", SHIFTED, size: "1.25u"),
        modifier(:alt, "option", SHIFTED)
      ].freeze

      ARROW_LEFT = Key.new(size: "arrow", glyphs: [ [ :arrow_left, 12, nil ] ]).freeze
      ARROW_UP = Key.new(size: "arrow", kind: :half_top, glyphs: [ [ :arrow_up, 10, nil ] ]).freeze
      ARROW_DOWN = Key.new(size: "arrow", kind: :half_bottom, glyphs: [ [ :arrow_down, 10, nil ] ]).freeze
      ARROW_RIGHT = Key.new(size: "arrow", corner: :bottom_right, glyphs: [ [ :arrow_right, 12, nil ] ]).freeze

      ROWS = [ FUNCTION_ROW, NUMBER_ROW, QWERTY_ROW, HOME_ROW, SHIFT_ROW ].freeze

      AGENT_RULES = [
        "The keyboard takes no options and no content: every key is the original's. It is a picture, so its " \
        "keys are not controls.",
        "It is wider than a narrow container, so it scrolls sideways inside its own region."
      ].freeze

      part "cult-ui-apple-keyboard", "The scroll region that holds the keyboard"
      part "cult-ui-apple-keyboard-case", "The aluminium case, the picture of the keyboard"
      part "cult-ui-apple-keyboard-row", "A row of keys"
      part "cult-ui-apple-keyboard-key", "A key, which shows its pressed look while the pointer is down"
      part "cult-ui-apple-keyboard-touch-id", "The Touch ID key at the end of the function row"
      part "cult-ui-apple-keyboard-space", "The space bar"

      private

      # One key of any kind, as markup.
      def key_tag(key)
        case key.kind
        when :space then element_tag(:div, "", **element_attributes(:space))
        when :touch_id then touch_id_tag(key)
        else
          element_tag(:div, **element_attributes(:key, { "class" => key_classes(key) })) do
            safe_join([ symbol_tag(key), main_tag(key), caps_dot_tag(key), secondary_tag(key) ].compact)
          end
        end
      end

      def key_classes(key)
        height = key.kind.to_s.start_with?("half") ? HALF_HEIGHT : FULL_HEIGHT
        rounding = { half_top: "rounded-b-none", half_bottom: "rounded-t-none" }[key.kind]
        css(:key, class: [ WIDTHS.fetch(key.size), height, CORNERS[key.corner], rounding, ("relative" if key.legend) ])
      end

      def touch_id_tag(key)
        element_tag(:div, **element_attributes(:touch_id, { "class" => css(:touch_id, class: CORNERS[key.corner]) })) do
          element_tag(:div, "", **element_attributes(:touch_ring))
        end
      end

      def symbol_tag(key)
        element_tag(:span, key.symbol, **element_attributes(:symbol)) if key.symbol
      end

      def main_tag(key)
        if key.glyphs.any?
          element_tag(:span, **element_attributes(:icons)) do
            safe_join(key.glyphs.map { |name, size, extra| icon_tag(name, size, extra) })
          end
        elsif key.legend
          element_tag(:span, key.legend, **element_attributes(:legend, { "class" => css(:legend, class: LEGEND_PLACES.fetch(key.legend_at)) }))
        elsif key.char
          element_tag(:span, key.char, **element_attributes(:char, { "class" => css(:char, class: [ key.char_class, ("leading-tight" if key.symbol) ]) }))
        end
      end

      def caps_dot_tag(key)
        element_tag(:span, "", **element_attributes(:caps_dot)) if key.dot
      end

      def secondary_tag(key)
        element_tag(:span, key.secondary, **element_attributes(:secondary)) if key.secondary
      end

      def icon_tag(name, size, extra)
        attributes = { xmlns: "http://www.w3.org/2000/svg", width: size, height: size, viewBox: "0 0 24 24",
                       fill: "none", stroke: "currentColor", "stroke-width": 1.5, "stroke-linecap": "round",
                       "stroke-linejoin": "round", "aria-hidden": "true" }
        element_tag(:svg, raw(ICONS.fetch(name)), **element_attributes(:icon, { "class" => css(:icon, class: extra) }), **attributes)
      end
    end
  end
end
