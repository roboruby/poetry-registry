# frozen_string_literal: true

module Community
  module CultUiAppleWatchUltra
    # A watch in the shape of an Apple Watch Ultra: a titanium case on a
    # blue band, a crown with its guard, an orange action button, and a
    # black face with a compass ring, the time and four complications (UV
    # index, temperature, heading, altitude).
    #
    # Everything a person works is a button. A complication shows its
    # reading in the middle of the face in place of the time (the label,
    # the value and a line under it) and the time comes back 2 s after the
    # last press; the big number moves between the two places on a spring
    # while the two crossfade. The crown turns the compass ring 15 degrees
    # a press, its numerals staying upright, and the action button flashes
    # the screen orange. The server renders the time and every reading;
    # the controller shows one.
    #
    # Adapted from cult-ui's apple-watch-ultra (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The watch is
    # min(380px, 85vw) wide there; here it is 380 px wide at most and never
    # wider than its container, and its box holds the band and the crown.
    #
    # @example A watch in a narrow column
    #   <%= cult_ui_apple_watch_ultra(class: "w-80") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_apple_watch_ultra

      CONTROLLER = :"community--cult-ui-apple-watch-ultra"

      # The four complications, corner by corner: the reading the middle of
      # the face shows (label, value, the line under it), and what the
      # complication itself shows (its value and a small label).
      Complication = Data.define(:key, :name, :icon, :corner, :value, :caption, :reading)
      Reading = Data.define(:label, :value, :sublabel)
      COMPLICATIONS = [
        Complication.new(key: "uv", name: "UV Index", icon: :sun, corner: :top_left, value: "3", caption: "UV",
                         reading: Reading.new(label: "UV Index", value: "3", sublabel: "Moderate")),
        Complication.new(key: "temp", name: "Temperature", icon: :thermometer, corner: :top_right,
                         value: "72°", caption: nil,
                         reading: Reading.new(label: "Temperature", value: "72", sublabel: "Partly Cloudy")),
        Complication.new(key: "compass", name: "Heading", icon: :compass, corner: :bottom_left, value: "NW",
                         caption: "315°", reading: Reading.new(label: "Heading", value: "NW", sublabel: "315")),
        Complication.new(key: "altitude", name: "Altitude", icon: :mountain, corner: :bottom_right, value: "1,247",
                         caption: "ft", reading: Reading.new(label: "Altitude", value: "1,247", sublabel: "ft"))
      ].freeze

      # The letters of the four cardinal marks, which the ring draws orange.
      CARDINALS = %w[N E S W].freeze

      AGENT_RULES = [
        "The watch takes no content and no options: the time, the date and the four readings are the original's.",
        "It is 380 px wide at most and never wider than its container; its box holds the band (80 px above and " \
        "below the case) and the crown. A width class (w-80) sizes it."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
          end
        end
        on(:screen) { controller(CONTROLLER) { target :screen } }
        on(:center) { controller(CONTROLLER) { target :center } }
        on(:clock) { controller(CONTROLLER) { target :clock } }
        on(:reading) { controller(CONTROLLER) { target :reading } }
        on(:value) { controller(CONTROLLER) { target :figure } }
        on :complication do
          controller CONTROLLER do
            target :complication
            action :show, on: :click
          end
        end
        on(:crown) { controller(CONTROLLER) { action :turn, on: :click } }
        on(:action) { controller(CONTROLLER) { action :flash, on: :click } }
      end

      part "cult-ui-apple-watch-ultra", "The watch, 380px wide at most and never wider than its container; its " \
                                        "box holds the band and the crown",
           states: {
             "data-open" => { condition: "a complication's reading is shown in place of the time" },
             "data-detail" => { condition: "the reading shown last, kept while it fades out",
                                values: COMPLICATIONS.map(&:key) }
           }
      part "cult-ui-apple-watch-ultra-case", "The titanium case"
      part "cult-ui-apple-watch-ultra-crown", "The crown, a button that turns the compass ring 15 degrees"
      part "cult-ui-apple-watch-ultra-action", "The orange action button, which flashes the screen"
      part "cult-ui-apple-watch-ultra-screen", "The black screen",
           states: { "data-flash" => { condition: "the action button's flash, 200ms" } }
      part "cult-ui-apple-watch-ultra-ring", "The compass ring; its turn is --cult-ui-apple-watch-ultra-turn on the root"
      part "cult-ui-apple-watch-ultra-clock", "The time in the middle of the face"
      part "cult-ui-apple-watch-ultra-complication", "A complication, a button that shows its reading",
           states: { "data-active" => { condition: "its reading is the one shown" } }
      part "cult-ui-apple-watch-ultra-reading", "A complication's reading in the middle of the face",
           states: { "data-active" => { condition: "the reading shown" } }

      private

      # The compass ring's 36 marks, one every 10 degrees: every third a
      # numbered major mark, the four cardinal ones lettered.
      def arms = (0...36).map { |index| index * 10 }
      def major?(degree) = (degree % 30).zero?
      def cardinal?(degree) = (degree % 90).zero?
      def numeral(degree) = cardinal?(degree) ? CARDINALS[degree / 90] : degree.to_s
    end
  end
end
