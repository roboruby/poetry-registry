# frozen_string_literal: true

module Community
  module CultUiTabsIllustrationVercel
    # A "Generate anything" section: a heading over three feature buttons
    # (Text, Image, Video with a "New" badge), the chosen one's description
    # open under it, and beside them a chat bubble that shows what the
    # feature makes. Text streams a model's reply under a fading mask,
    # Image draws a wireframe globe whose trails of light run on SVG
    # animation elements over a bar that fills in eight seconds, and Video
    # plays 32 colour bars over a looping twelve-second clock. Every six
    # seconds the chosen button's bar drains and the next feature comes
    # in; a press chooses one at once and starts the six seconds again.
    # The two halves sit side by side in a box at least 48rem wide and
    # stack in a narrower one.
    #
    # The server renders the chosen feature's state: its button pressed,
    # its description open, its panel shown with the reply in full, the
    # globe and the bars at rest. A Stimulus controller moves to the next
    # feature when the bar has drained (the bar's CSS animation is the
    # timer), streams the reply, runs the bars and the clock, and restarts
    # the globe's timeline when its panel comes in. Under reduced motion
    # nothing moves: the reply shows whole, the bars, the clock and the
    # globe hold still, and the six-second cycle does not run.
    #
    # Adapted from cult-ui's tabs-illustration-vercel (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original's greys follow the theme here; the trails' colours, the
    # bars' hues and the badge's blue are its own.
    #
    # @example The section as the original ships it
    #   <%= cult_ui_tabs_illustration_vercel %>
    #
    # @example Its words, and the Image feature shown first
    #   <%= cult_ui_tabs_illustration_vercel(
    #         title: "Make it with AI",
    #         active: "image",
    #         reply: "Here is the answer, a word at a time.",
    #         features: [
    #           { id: "text", title: "Words", description: "Every model, one endpoint." },
    #           { id: "image", title: "Pictures", description: "Draw and edit from a prompt." },
    #           { id: "video", title: "Clips", description: "Moving pictures from a prompt.", badge: "Beta" }
    #         ]
    #       ) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_tabs_illustration_vercel

      CONTROLLER = :"community--cult-ui-tabs-illustration-vercel"

      # The original's features. Each id picks the panel it shows: text,
      # image or video.
      FEATURES = [
        { id: "text", title: "Text",
          description: "Access the latest from every major model lab and provider. " \
                       "Power your AI features all through a single endpoint." },
        { id: "image", title: "Image",
          description: "Generate and edit with best-in-class image models, no extra setup." },
        { id: "video", title: "Video",
          description: "Ship production-ready video across a wide range of models with just a prompt.",
          badge: "New" }
      ].map(&:freeze).freeze
      PANELS = %w[text image video].freeze

      TITLE = "Generate anything"
      REPLY = "Vercel is a cloud platform for deploying and hosting websites, apps, and serverless functions " \
              "with speed, scalability, and simplicity. It gives teams one workflow from development to global " \
              "delivery, so products ship faster while keeping reliability and performance high across every " \
              "request. With robust developer tooling and seamless integrations, Vercel enables engineering " \
              "teams to collaborate efficiently and manage code from preview to production."

      # The globe, in a viewBox of -1 -1 802 402 that shows its upper half:
      # the nine meridians by their arcs' x radius, and the seven latitude
      # lines as [x, y, width].
      MERIDIANS = %w[-400 -328.701 -235.355 -123.097 0 123.097 235.355 328.701 400].freeze
      LATITUDES = [ %w[135.425 100 529.15], %w[53.59 200 692.82], %w[12.702 300 774.597], %w[0 400 800],
                    %w[12.702 500 774.597], %w[53.59 600 692.82], %w[135.425 700 529.15] ].freeze

      # The seven trails: each a path along the wire lit by a radial
      # gradient whose centre, radius and opacity move through the values
      # at the key times, over its own duration.
      TRAILS = [
        { color: "#EBE51A", dur: "6.5s",
          d: "M617.415,100 h-61.743M555.673,100 h-74.252M506.605,200 A 123.097 400 0 0 0 481.421 100M506.605,200 " \
             "h-106.605M400,200 h-106.605",
          cx: "617.415;617.415;555.673;481.421;506.605;400;293.395;293.395;0", cy: "100;100;100;100;200;200;200;200;0",
          r: "0;50;50;50;50;50;50;0;0", kt: "0;0.088;0.176;0.264;0.352;0.44;0.527;0.615;1", op: "0;1;1;1;1;1;1;0;0" },
        { color: "#A4E600", dur: "4.1s",
          d: "M603.824,200 h-97.219M519.188,300 A 123.097 400 0 0 0 506.605 200",
          cx: "603.824;603.824;506.605;519.188;519.188;0", cy: "200;200;200;300;300;0",
          r: "0;50;50;50;0;0", kt: "0;0.098;0.195;0.293;0.39;1", op: "0;1;1;1;0;0" },
        { color: "#2DDD69", dur: "5.7s",
          d: "M718.264,300 h-90.382M627.882,300 A 235.355 400 0 0 0 603.824 200M603.824,200 h-97.219M506.605,200 " \
             "h-106.605",
          cx: "718.264;718.264;627.882;603.824;506.605;400;400;0", cy: "300;300;300;200;200;200;200;0",
          r: "0;50;50;50;50;50;0;0", kt: "0;0.094;0.187;0.281;0.374;0.468;0.561;1", op: "0;1;1;1;1;1;0;0" },
        { color: "#FF904D", dur: "5.7s",
          d: "M627.882,300 h-108.694M519.188,300 h-119.188M400,300 h-119.188M280.812,300 A -123.097 400 0 0 0 " \
             "276.903 400",
          cx: "627.882;627.882;519.188;400;280.812;276.903;276.903;0", cy: "300;300;300;300;300;400;400;0",
          r: "0;50;50;50;50;50;0;0", kt: "0;0.094;0.187;0.281;0.374;0.468;0.561;1", op: "0;1;1;1;1;1;0;0" },
        { color: "#62DE00", dur: "4.9s",
          d: "M318.579,100 h-74.252M244.327,100 h-61.743M182.585,100 A -328.701 400 0 0 0 115.336 200",
          cx: "318.579;318.579;244.327;182.585;115.336;115.336;0", cy: "100;100;100;100;200;200;0",
          r: "0;50;50;50;50;0;0", kt: "0;0.098;0.196;0.294;0.392;0.49;1", op: "0;1;1;1;1;0;0" },
        { color: "#FFBB3D", dur: "4.9s",
          d: "M196.176,200 h-80.84M115.336,200 h-61.747M53.59,200 A -400 400 0 0 0 12.702 300",
          cx: "196.176;196.176;115.336;53.59;12.702;12.702;0", cy: "200;200;200;200;300;300;0",
          r: "0;50;50;50;50;0;0", kt: "0;0.098;0.196;0.294;0.392;0.49;1", op: "0;1;1;1;1;0;0" },
        { color: "#F8E52C", dur: "5.7s",
          d: "M280.812,300 h-108.694M172.118,300 h-90.382M81.736,300 h-69.035M12.702,300 A -400 400 0 0 0 0 400",
          cx: "280.812;280.812;172.118;81.736;12.702;0;0;0", cy: "300;300;300;300;300;400;400;0",
          r: "0;50;50;50;50;50;0;0", kt: "0;0.094;0.187;0.281;0.374;0.468;0.561;1", op: "0;1;1;1;1;1;0;0" }
      ].map(&:freeze).freeze

      # The Video panel's 32 bars, 6 px wide and 3 px apart in an 80 px box,
      # drawn at the clock's 0:00 (the controller moves them from there).
      BARS = 32
      BAR_WIDTH = 6
      BAR_GAP = 3
      WAVE_HEIGHT = 80
      VIDEO_LENGTH = "0:12"

      # The avatar beside each panel's bubble: the model's mark.
      AVATARS = {
        text: { size: 16, view_box: "0 0 16 16",
                d: "M14.945 6.549c.368-1.09.241-2.283-.347-3.274-.885-1.52-2.664-2.302-4.401-1.934A4.436 4.436 0 007.15 " \
                   "0C5.375-.004 3.8 1.124 3.253 2.791a4.435 4.435 0 00-2.701 1.934C-.187 6.24.016 8.152 1.055 9.452a4.476 " \
                   "4.476 0 00.347 3.274c.885 1.52 2.664 2.302 4.401 1.934a4.436 4.436 0 003.047 1.34c1.776.004 " \
                   "3.353-1.125 3.899-2.793a4.435 4.435 0 002.701-1.934c.89-1.516.687-3.426-.504-4.724zM8.85 " \
                   "14.954a3.502 3.502 0 01-1.945-.7l.095-.055 3.229-1.84a.527.527 0 00.266-.457V7.422l1.365.778a.048.048 " \
                   "0 01.026.024v3.72c-.002 1.654-1.36 2.995-3.036 2.999zM2.321 12.203a3.44 3.44 0 01-.362-2.01l.096.057 " \
                   "3.229 1.84a.538.538 0 00.53 0l3.942-2.246v1.555a.046.046 0 01-.019.04l-3.264 1.86a3.06 3.06 0 " \
                   "01-4.152-1.097zM1.472 5.248a3.44 3.44 0 011.581-1.315v3.791a.524.524 0 00.265.456l3.941 " \
                   "2.245-1.364.778a.046.046 0 01-.046.006l-3.265-1.86A3.003 3.003 0 011.472 5.248zm10.211 " \
                   "2.574L7.742 5.577l1.364-.777a.046.046 0 01.046-.005l3.265 1.86a3.004 3.004 0 011.112 4.097 3.44 " \
                   "3.44 0 01-1.581 1.314V8.276a.526.526 0 00-.264-.454zm1.358-2.017a4.19 4.19 0 " \
                   "00-.096-.056L9.717 3.909a.538.538 0 00-.53 0L5.244 6.155V4.6a.046.046 0 01.02-.041l3.264-1.858A3.063 " \
                   "3.063 0 0113.678 3.8c.354.606.482 1.316.362 2.006zM5.503 8.577L4.137 7.8a.048.048 0 " \
                   "01-.026-.024V4.043a3.003 3.003 0 013.04-2.997 3.5 3.5 0 011.945.694l-.096.054-3.229 1.84a.527.527 0 " \
                   "00-.265.457l-.002 4.49zm.741-1.577L8 5.999l1.756 1v2.001L8 10l-1.756-1V7z" },
        image: { size: 16, view_box: "0 0 24 24",
                 d: "M2.3 8.776L12.047 23h4.333L6.632 8.776H2.3zM6.629 16.676L2.295 23h4.336l2.165-3.161-2.167-3.163zM17.371 " \
                    "1L9.88 11.931l2.167 3.163L21.707 1h-4.336zM18.156 7.764V23h3.551V2.582l-3.551 5.182z" },
        video: { size: 14, view_box: "0 0 24 24", d: "M6 3L20 12L6 21Z" }
      }.freeze

      # The bubble's tail, drawn under its lower left corner.
      TAIL_FILL = "M27-19C15.954-19 7-10.046 7 1c0 .335.008.669.025 1H7v10a15 15 0 01-3 9c4.116 0 7.845-1.658 " \
                  "10.555-4.342A19.915 19.915 0 0027 21c11.046 0 20-8.954 20-20s-8.954-20-20-20z"
      TAIL_EDGE = "M7.025 2v1h1.05l-.052-1.05-.998.05zM7 2V1H6v1h1zm-3 19l-.8-.6L2 22h2v-1zm10.555-4.342l.623-.783-.695-.553-" \
                  ".631.625.703.71zM8 1c0-10.493 8.507-19 19-19v-2C15.402-20 6-10.598 6 1h2zm.023.95A19.327 19.327 0 018 " \
                  "1H6c0 .352.009.702.026 1.05l1.997-.1zM7 3h.025V1H7v2zm1 9V2H6v10h2zm-3.2 9.6A16 16 0 008 12H6a14 14 0 " \
                  "01-2.8 8.4l1.6 1.2zm9.052-5.653A13.952 13.952 0 014 20v2c4.39 0 8.37-1.77 11.259-4.632l-1.407-1.42zM27 " \
                  "20c-4.47 0-8.577-1.542-11.822-4.125l-1.245 1.565A20.915 20.915 0 0027 22v-2zM46 1c0 10.493-8.507 19-19 " \
                  "19v2c11.598 0 21-9.402 21-21h-2zM27-18c10.493 0 19 8.507 19 19h2c0-11.598-9.402-21-21-21v2z"

      AGENT_RULES = [
        "features: is a list of { id:, title:, description:, badge: }. The id picks the panel: text (a streamed " \
        "reply), image (the globe) or video (the colour bars); a feature with another id shows an empty side.",
        "active: is the id of the feature shown first (the first feature when blank).",
        "title: is the heading and reply: the words the Text panel streams; every word has a locale key under " \
        "community.cult_ui_tabs_illustration_vercel.",
        "The section moves to the next feature every six seconds while motion is on; a press chooses a feature at " \
        "once. There is no pause control and no option for the interval."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :tab do
          controller(CONTROLLER) do
            target :tab
            action :select, on: :click
          end
        end
        on :drain do
          controller(CONTROLLER) { target :drain }
        end
        on :description do
          controller(CONTROLLER) { target :description }
        end
        on :panel do
          controller(CONTROLLER) { target :panel }
        end
        on :words do
          controller(CONTROLLER) { target :words }
        end
        on :stream do
          controller(CONTROLLER) { target :stream }
        end
        on :caret do
          controller(CONTROLLER) { target :caret }
        end
        on :globe do
          controller(CONTROLLER) { target :globe }
        end
        on :bar do
          controller(CONTROLLER) { target :bar }
        end
        on :clock do
          controller(CONTROLLER) { target :clock }
        end
        on :elapsed do
          controller(CONTROLLER) { target :elapsed }
        end
      end

      option :title, :string, doc: "The heading (default: Generate anything)."
      option :features, ActiveModel::Type::Value.new,
             doc: "The features, each { id:, title:, description:, badge: }; the id (text, image or video) " \
                  "picks the panel it shows. Default: the original's three."
      option :active, :string, doc: "The id of the feature shown first; the first feature when blank."
      option :reply, :string, doc: "The words the Text panel streams (default: the original's reply)."

      part "cult-ui-tabs-illustration-vercel", "The section: its own light grey, the two halves inside",
           vars: { "--cult-ui-tabs-illustration-vercel-bg" => "the section's ground and the globe's disc",
                   "--cult-ui-tabs-illustration-vercel-grid" => "the globe's wire",
                   "--cult-ui-tabs-illustration-vercel-badge" => "the badge's blue",
                   "--cult-ui-tabs-illustration-vercel-shadow" => "the bubble's and avatar's shadow" }
      part "cult-ui-tabs-illustration-vercel-layout", "The two halves: side by side from 48rem, stacked below"
      part "cult-ui-tabs-illustration-vercel-intro", "The left half: the heading and the features"
      part "cult-ui-tabs-illustration-vercel-title", "The heading"
      part "cult-ui-tabs-illustration-vercel-features", "The list of features"
      part "cult-ui-tabs-illustration-vercel-feature", "One feature: its button and its description"
      part "cult-ui-tabs-illustration-vercel-tab", "A feature's button: it shows the feature and its panel",
           states: { "data-state" => { condition: "always", values: %w[active inactive] } }
      part "cult-ui-tabs-illustration-vercel-tab-row", "The button's title and badge"
      part "cult-ui-tabs-illustration-vercel-tab-title", "The feature's title"
      part "cult-ui-tabs-illustration-vercel-badge", "The feature's badge, in the original's blue"
      part "cult-ui-tabs-illustration-vercel-track", "The bar under the shown feature's title"
      part "cult-ui-tabs-illustration-vercel-drain", "The bar's fill: it drains over six seconds, then the next feature comes in"
      part "cult-ui-tabs-illustration-vercel-description", "A feature's description, open under its button when shown",
           states: { "data-state" => { condition: "always", values: %w[open closed] } }
      part "cult-ui-tabs-illustration-vercel-description-body", "The description's clipping box"
      part "cult-ui-tabs-illustration-vercel-description-text", "The description's words"
      part "cult-ui-tabs-illustration-vercel-divider", "The line between the two halves"
      part "cult-ui-tabs-illustration-vercel-stage", "The right half: the shown feature's panel"
      part "cult-ui-tabs-illustration-vercel-panel", "One feature's panel, hidden unless it is shown",
           states: { "data-kind" => { condition: "always", values: %w[text image video none] } }
      part "cult-ui-tabs-illustration-vercel-shell", "The avatar and the bubble beside it"
      part "cult-ui-tabs-illustration-vercel-avatar", "The model's mark in its tile"
      part "cult-ui-tabs-illustration-vercel-avatar-icon", "The mark"
      part "cult-ui-tabs-illustration-vercel-bubble", "The chat bubble and its tail"
      part "cult-ui-tabs-illustration-vercel-surface", "The bubble's rounded card"
      part "cult-ui-tabs-illustration-vercel-tail", "The bubble's tail"
      part "cult-ui-tabs-illustration-vercel-reply-frame", "Text: the 16:9 box the reply sits in"
      part "cult-ui-tabs-illustration-vercel-reply-box", "Text: the reply's clipping box"
      part "cult-ui-tabs-illustration-vercel-reply", "Text: the reply, fading out under a mask"
      part "cult-ui-tabs-illustration-vercel-words", "Text: the whole reply, for a screen reader"
      part "cult-ui-tabs-illustration-vercel-stream", "Text: the reply as far as it has streamed"
      part "cult-ui-tabs-illustration-vercel-caret", "Text: the blinking caret while the reply streams"
      part "cult-ui-tabs-illustration-vercel-canvas", "Image: the 16:9 box the globe sits in"
      part "cult-ui-tabs-illustration-vercel-globe", "Image: the wireframe globe and its trails"
      part "cult-ui-tabs-illustration-vercel-progress", "Image: the box of the bar under the globe"
      part "cult-ui-tabs-illustration-vercel-progress-track", "Image: the bar's track"
      part "cult-ui-tabs-illustration-vercel-progress-fill", "Image: the bar's fill, eight seconds from empty to full"
      part "cult-ui-tabs-illustration-vercel-screen", "Video: the 16:9 box of the bars and the clock"
      part "cult-ui-tabs-illustration-vercel-wave", "Video: the 32 bars"
      part "cult-ui-tabs-illustration-vercel-bar", "Video: one bar"
      part "cult-ui-tabs-illustration-vercel-timeline", "Video: the clock, its line and the length"
      part "cult-ui-tabs-illustration-vercel-clock", "Video: the clock, 0:00 to 0:11 and again"
      part "cult-ui-tabs-illustration-vercel-timeline-track", "Video: the line's track"
      part "cult-ui-tabs-illustration-vercel-elapsed", "Video: the line's fill"
      part "cult-ui-tabs-illustration-vercel-length", "Video: the length, 0:12"

      # The features, their keys as symbols and their ids as strings.
      #
      # @return [Array<Hash>]
      def feature_list
        @feature_list ||= Array(features.presence || default_features).map.with_index do |given, index|
          feature = given.to_h.transform_keys(&:to_sym)
          { id: feature[:id].presence&.to_s || "feature-#{index + 1}", title: feature[:title].to_s,
            description: feature[:description].to_s, badge: feature[:badge].presence }
        end
      end

      # The heading's words.
      # @api private
      def heading = title.presence || t("community.cult_ui_tabs_illustration_vercel.title", default: TITLE)

      # The words the Text panel streams.
      # @api private
      def reply_text = reply.presence || t("community.cult_ui_tabs_illustration_vercel.reply", default: REPLY)

      # The panel a feature shows, by its id; nil for none.
      # @api private
      def panel_kind(feature) = PANELS.include?(feature[:id]) ? feature[:id].to_sym : nil

      # A feature's button: pressed and open when it is the one shown.
      # @api private
      def tab_attributes(index)
        shown = index == active_index
        element_attributes(:tab, { "type" => "button", "data-state" => shown ? "active" : "inactive",
                                   "data-id" => feature_list[index][:id], "aria-expanded" => shown.to_s,
                                   "aria-controls" => "#{description_id(index)} #{panel_id(index)}" })
      end

      # A feature's description: open under its button when it is shown.
      # @api private
      def description_attributes(index)
        element_attributes(:description, { "id" => description_id(index),
                                           "data-state" => index == active_index ? "open" : "closed" })
      end

      # A feature's panel: hidden unless it is the one shown.
      # @api private
      def panel_attributes(index)
        element_attributes(:panel, { "id" => panel_id(index), "data-kind" => (panel_kind(feature_list[index]) || :none).to_s,
                                     "hidden" => (true unless index == active_index) }.compact)
      end

      # The model's mark for a panel.
      # @api private
      def avatar_icon(kind)
        icon = AVATARS.fetch(kind)
        element_tag(:svg, element_tag(:path, "", d: icon[:d]),
                    **element_attributes(:avatar_icon, { "viewBox" => icon[:view_box], "width" => icon[:size],
                                                         "height" => icon[:size], "fill" => "currentColor",
                                                         "aria-hidden" => "true", "focusable" => "false" }))
      end

      # The bars as the clock's 0:00 draws them: { x:, y:, height:, fill: }.
      # @api private
      def bars
        BARS.times.map do |index|
          height = 10 + (Math.sin(index * 0.3).abs * 58)
          { x: index * (BAR_WIDTH + BAR_GAP), y: format("%.2f", (WAVE_HEIGHT - height) / 2), height: format("%.2f", height),
            fill: "hsl(#{format("%.1f", (index * 11) % 360)}, 65%, 58%)" }
        end
      end

      def wave_width = (BARS * BAR_WIDTH) + ((BARS - 1) * BAR_GAP)

      # The globe's ids, from one instance id.
      # @api private
      def globe_mask_id(index) = "#{base_id}-globe-#{index}-mask"

      # @api private
      def globe_fade_id(index) = "#{base_id}-globe-#{index}-fade"

      # @api private
      def trail_id(index, trail) = "#{base_id}-globe-#{index}-trail-#{trail}"

      # @api private
      def tail_id(index) = "#{base_id}-tail-#{index}"

      # A meridian's arc from the south pole to the north, or back.
      # @api private
      def meridian_d(radius)
        radius.to_f <= 0 ? "M 400 800 A #{radius} 400 0 0 0 400 0" : "M 400 0 A #{radius} 400 0 0 0 400 800"
      end

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-tabs-illustration-vercel")

      def description_id(index) = "#{base_id}-description-#{index}"

      def panel_id(index) = "#{base_id}-panel-#{index}"

      def active_index
        @active_index ||= feature_list.index { |feature| feature[:id] == active.to_s } || 0
      end

      def default_features
        FEATURES.map do |feature|
          scope = "community.cult_ui_tabs_illustration_vercel.features.#{feature[:id]}"
          feature.to_h { |key, value| [ key, key == :id ? value : t("#{scope}.#{key}", default: value) ] }
        end
      end
    end
  end
end
