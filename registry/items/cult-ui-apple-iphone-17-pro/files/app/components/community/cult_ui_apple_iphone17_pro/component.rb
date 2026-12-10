# frozen_string_literal: true

module Community
  module CultUiAppleIphone17Pro
    # A phone in the shape of an iPhone 17 Pro: a titanium frame in one of
    # four finishes, a black bezel, the side buttons, a white screen with a
    # status bar and a home indicator, and a Dynamic Island. The content
    # block fills the screen below the status bar.
    #
    # The island is a button. A click on it or on the screen (anywhere but
    # another control inside it) steps the island to the next size of
    # island_steps:, and Enter or Space on the island does the same: its
    # width, height and corner spring to the new size, the camera fades out
    # and the content fades and grows in (and back). The server renders
    # every size's content; the controller shows one. Each step dispatches
    # community--cult-ui-apple-iphone-17-pro:change, and an element naming
    # the phone (data-cult-ui-apple-iphone-17-pro-for: its id) shows the size.
    # A button with commandfor: the phone's id and command: "--frame-color"
    # or "--island-size" sets the finish or the size from its value, and
    # carries aria-pressed for the one shown.
    #
    # Adapted from cult-ui's apple-iphone-17-pro (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version takes onDynamicIslandTap and a controlled size; here the steps
    # are an option, the change is an event, and a command button sets the
    # size or the finish.
    #
    # @example A phone whose island steps through every size
    #   <%= cult_ui_apple_iphone_17_pro(id: "phone", frame_color: :blue,
    #                                   island_steps: %i[default expanded large ultra]) do %>
    #     <p class="p-6 text-center">Your app here</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_apple_iphone_17_pro

      CONTROLLER = :"community--cult-ui-apple-iphone-17-pro"
      # The island's sizes, in the order the original names them.
      SIZES = %i[default compact expanded large ultra].freeze
      # The sizes that show the camera; the others show content.
      CAMERA_SIZES = %i[default compact].freeze
      FRAME_COLORS = %i[graphite silver gold blue].freeze

      AGENT_RULES = [
        "The content block is the screen below the status bar: it sits on white with black text in every scheme, " \
        "so give its text fixed dark colours (text-black/55), not theme tokens.",
        "island_steps: lists the sizes a click on the screen or the island steps through (default, compact, " \
        "expanded, large, ultra). An element with data-cult-ui-apple-iphone-17-pro-for: the phone's id shows the size.",
        "Buttons with commandfor: the phone's id and command: \"--frame-color\" (value graphite, silver, gold, blue) " \
        "or \"--island-size\" set it and carry aria-pressed for the current one.",
        "with_island_content replaces the music player the larger sizes show; it sits inside the island's button, " \
        "so it holds no links or controls."
      ].freeze

      renders_one :island_content,
                  doc: "What the island shows at expanded, large and ultra in place of the music player; " \
                       "decoration inside the island's button, so no controls."

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :size, from: :size_name
            value :steps, from: :steps_json
            value :frame_color, from: :frame_color_name
            action :command, on: :command
          end
        end
        on :screen do
          controller CONTROLLER do
            target :screen
            action :step, on: :click
          end
        end
        on :island do
          controller(CONTROLLER) { target :island }
        end
      end

      option :frame_color, :symbol, default: :graphite, doc: "The frame's finish: graphite, silver, gold or blue."
      option :island_size, :symbol, default: :default,
                                    doc: "The island's size at first: default, compact, expanded, large or ultra."
      option :island_steps, ActiveModel::Type::Value.new, default: %i[default expanded].freeze,
                                                          doc: "The sizes a click steps through, in order; a size " \
                                                               "not listed steps to the first."
      option :island_label, :string, default: "Dynamic Island", doc: "The island button's accessible name."
      option :show_status_bar, :boolean, default: true, doc: "Draws the time, signal, Wi-Fi and battery."
      option :show_home_indicator, :boolean, default: true, doc: "Draws the bar at the bottom of the screen."
      option :time, :string, default: "9:41", doc: "The time in the status bar."
      option :battery_level, :integer, default: 94, doc: "The battery's charge, 0 to 100."
      option :signal_strength, :integer, default: 2, doc: "The signal bars drawn solid, 0 to 4."

      validates :frame_color, inclusion: { in: FRAME_COLORS }
      validates :island_size, inclusion: { in: SIZES }

      part "cult-ui-apple-iphone17-pro", "The phone, min(700px, 85vh) tall at the phone's proportions and never " \
                                         "wider than its container; a width class sizes it",
           states: { "data-frame-color" => { condition: "always - the finish", values: FRAME_COLORS.map(&:to_s) } }
      part "cult-ui-apple-iphone17-pro-frame", "The titanium frame, painted with the finish's gradient"
      part "cult-ui-apple-iphone17-pro-bezel", "The black bezel inside the frame"
      part "cult-ui-apple-iphone17-pro-screen", "The white screen; a click on it steps the island"
      part "cult-ui-apple-iphone17-pro-status-bar", "The time, signal bars, Wi-Fi and battery"
      part "cult-ui-apple-iphone17-pro-island", "The Dynamic Island, a button that steps its size",
           states: {
             "data-size" => { condition: "always - the island's size", values: SIZES.map(&:to_s) },
             "data-content" => { condition: "the content size shown last (kept while it fades out)",
                                 values: (SIZES - CAMERA_SIZES).map(&:to_s) }
           }
      part "cult-ui-apple-iphone17-pro-camera", "The camera lens, shown at default and compact"
      part "cult-ui-apple-iphone17-pro-content", "The island's content, shown at expanded, large and ultra"
      part "cult-ui-apple-iphone17-pro-body", "The content block, below the status bar"
      part "cult-ui-apple-iphone17-pro-power-button", "The button on the right side"
      part "cult-ui-apple-iphone17-pro-rail-button", "The action button and the two volume buttons on the left"
      part "cult-ui-apple-iphone17-pro-highlight", "The light across the frame, over everything"

      # Raises for an island_steps: that names a size the island lacks.
      def before_render
        unknown = steps.reject { SIZES.include?(_1) }
        raise ArgumentError, "island_steps: takes #{SIZES.join(", ")}; got #{unknown.join(", ")}" if unknown.any?
        raise ArgumentError, "island_steps: needs at least one size" if steps.empty?
      end

      private

      def steps = Array(island_steps).map(&:to_sym)
      def size_name = island_size.to_s
      def steps_json = steps.map(&:to_s).to_json
      def frame_color_name = frame_color.to_s
      def camera? = CAMERA_SIZES.include?(island_size)
      def signal = signal_strength.to_i.clamp(0, 4)

      # The battery's level drawn 0.19px per percent, as the original does.
      def battery_width = (battery_level.to_i.clamp(0, 100) * 0.19).round(2)

      def island_attributes
        attributes = { "type" => "button", "aria-label" => island_label, "aria-expanded" => (!camera?).to_s,
                       "data-size" => size_name }
        attributes["data-content"] = size_name unless camera?
        element_attributes(:island, attributes)
      end
    end
  end
end
