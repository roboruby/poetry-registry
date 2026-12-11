# frozen_string_literal: true

module Community
  module CultUiLoadingCarousel
    # A carousel of tips to show while something loads: a picture per tip
    # on Poetry's carousel, and under it a row of bars, one per tip, with
    # the words of the tip shown (a link when the tip has a url). It moves
    # on by itself every autoplay_interval: milliseconds, gliding to the
    # next picture and back round to the first after the last, and the
    # current tip's bar fills over that time while the bars before it stay
    # full. A press on a bar goes to that tip; show_navigation: adds
    # previous and next buttons over the picture, which wrap round. A
    # swipe moves it too, and the bars and words follow the picture shown.
    # With background_tips: the words sit over the picture, at its bottom
    # or top, and the row under it counts the tips ("Tip 2/5"). The whole
    # box rises into place on load.
    #
    # The server renders the first tip. The controller keeps time, scrolls
    # the carousel and dispatches community--cult-ui-loading-carousel:change
    # with the tip's index on every change. Words a press brings in are
    # read out; words the timer brings in are not. Reduced motion holds the
    # timer (the bars and buttons still move it, at once), and the timer
    # pauses while the carousel is off screen or the tab is hidden.
    #
    # Adapted from cult-ui's loading-carousel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version shuffles its tips when asked, defaults to its own five tips
    # and calls onTipChange; this one takes its tips from the page (pass
    # tips.shuffle for a shuffled order) and dispatches an event.
    #
    # @example Tips while an import runs
    #   <%= cult_ui_loading_carousel(tips: [
    #         { text: "Drag a file anywhere to import it.", image: image_url("tips/drag.png") },
    #         { text: "Shortcuts are listed under Help.", image: image_url("tips/keys.png"), url: help_path }
    #       ]) %>
    # @example Words over a wide picture, with buttons and a quicker turn
    #   <%= cult_ui_loading_carousel(tips: tips, aspect_ratio: :wide, background_tips: true,
    #                                background_gradient: true, show_navigation: true, autoplay_interval: 3000) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_loading_carousel

      CONTROLLER = :"community--cult-ui-loading-carousel"
      ASPECT_RATIOS = %i[video square wide].freeze
      TEXT_POSITIONS = %i[top bottom].freeze

      # The original's English for each name, the default of its lookup.
      ENGLISH = {
        "label" => "Tips",
        "go_to" => "Go to tip %{number}",
        "count" => "Tip %{number}/%{count}",
        "alt" => "Visual representation for tip: %{text}",
        "previous" => "Previous slide",
        "next" => "Next slide"
      }.freeze

      AGENT_RULES = [
        "tips: is a list of { text:, image:, url: } hashes: image is the picture's URL (never bundled), url: is optional " \
        "and makes the words a link that opens in a new tab.",
        "The carousel moves itself every autoplay_interval: ms (4500) while motion is on and it is on screen; it wraps " \
        "back to the first tip after the last. There is no pause control.",
        "For a shuffled order pass tips.shuffle; the component keeps the order it is given.",
        "Listen for community--cult-ui-loading-carousel:change (detail { index }) in place of a callback."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :interval, from: :autoplay_interval
            value :progress, from: :show_progress
            action :keydown, on: :keydown
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :indicator do
          controller CONTROLLER do
            target :indicator
            action :go, on: :click
          end
        end
        on :fill do
          controller(CONTROLLER) { target :fill }
        end
        on :caption do
          controller(CONTROLLER) { target :caption }
        end
        on :words do
          controller(CONTROLLER) { target :words }
        end
        on :previous do
          controller(CONTROLLER) { action :previous, on: :click }
        end
        on :next do
          controller(CONTROLLER) { action :next, on: :click }
        end
      end

      option :tips, ActiveModel::Type::Value.new, required: true,
                                                   doc: "The tips, each { text:, image:, url: }: image is the picture's " \
                                                        "URL, url: (optional) links the words, in a new tab."
      option :autoplay_interval, :integer, default: 4500, doc: "How long each tip shows before the next, in milliseconds."
      option :show_navigation, :boolean, default: false, doc: "Shows previous and next buttons over the picture."
      option :show_indicators, :boolean, default: true, doc: "Shows the row of bars, one per tip, each a button to its tip."
      option :show_progress, :boolean, default: true,
                             doc: "Fills the current tip's bar over the interval and keeps the earlier ones full; " \
                                  "false lights only the current bar."
      option :aspect_ratio, :symbol, default: :video, doc: "The picture's shape: :video (16:9), :square or :wide (2:1)."
      option :text_position, :symbol, default: :bottom, doc: "Where background_tips: puts the words: :bottom or :top."
      option :background_tips, :boolean, default: false,
                               doc: "Puts each tip's words over its picture, and counts the tips under it."
      option :background_gradient, :boolean, default: false, doc: "Darkens the picture from its bottom, under the words."
      option :label, :string, doc: "The carousel region's accessible name; \"Tips\" when blank."

      validates :aspect_ratio, inclusion: { in: ASPECT_RATIOS }
      validates :text_position, inclusion: { in: TEXT_POSITIONS }
      validates :autoplay_interval, numericality: { greater_than: 0 }

      part "cult-ui-loading-carousel", "The box: muted, rounded, its shadow and its rise on load in the item's stylesheet",
           states: { "data-gliding" => "present while the controller glides the carousel to a tip (snapping is off)" }
      part "cult-ui-loading-carousel-frame", "The rounded clip round the pictures and the row under them"
      part "cult-ui-loading-carousel-stage", "Poetry's carousel and the buttons over it"
      part "cult-ui-loading-carousel-slide", "One tip's picture, in the aspect_ratio: shape"
      part "cult-ui-loading-carousel-image", "The picture, covering the slide"
      part "cult-ui-loading-carousel-gradient", "background_gradient:'s darkening over the picture"
      part "cult-ui-loading-carousel-tip", "background_tips:'s words over the picture, at its bottom or top"
      part "cult-ui-loading-carousel-tip-link", "The words over the picture, as a link to the tip's url"
      part "cult-ui-loading-carousel-tip-text", "The words over the picture"
      part "cult-ui-loading-carousel-previous", "The previous button over the picture"
      part "cult-ui-loading-carousel-next", "The next button over the picture"
      part "cult-ui-loading-carousel-footer", "The muted row under the pictures"
      part "cult-ui-loading-carousel-row", "The bars and the words, stacked, or side by side with background_tips:"
      part "cult-ui-loading-carousel-indicators", "The bars, one per tip"
      part "cult-ui-loading-carousel-indicator", "One tip's bar, a button to that tip",
           states: { "data-state" => { condition: "always", values: %w[complete current upcoming] } }
      part "cult-ui-loading-carousel-track", "A bar's faint track"
      part "cult-ui-loading-carousel-fill", "A bar's fill: full for earlier tips, filling for the current one"
      part "cult-ui-loading-carousel-caption", "The current tip's words or count, read out when a press changes them"
      part "cult-ui-loading-carousel-words", "The box the words under the picture sit in"
      part "cult-ui-loading-carousel-link", "One tip's words under the picture, a link to its url; hidden unless it is current"
      part "cult-ui-loading-carousel-text", "One tip's words under the picture; hidden unless it is current"
      part "cult-ui-loading-carousel-count", "background_tips:'s \"Tip N/M\" for one tip; hidden unless it is current"
      part "cult-ui-loading-carousel-chevron", "The chevron after the count"

      # Checks the tips.
      # @api private
      def before_render
        raise ArgumentError, "tips: takes a list of tips" unless tips.is_a?(Array) && tips.any? && tips.all? { _1.respond_to?(:to_h) }
        raise ArgumentError, "tips: each tip needs text:" if tip_list.any? { _1[:text].blank? }
        raise ArgumentError, "tips: each tip needs image:" if tip_list.any? { _1[:image].blank? }
      end

      # The tips, their keys as symbols.
      #
      # @return [Array<Hash>]
      def tip_list
        @tip_list ||= tips.map { _1.to_h.transform_keys(&:to_sym) }
      end

      # Poetry's carousel, one slide per tip.
      # @api private
      def carousel
        bodies = tip_list.map { slide(_1) }
        render(Poetry::Ui::Carousel::Component.new(label: label.presence || say("label"), show_controls: false)) do |carousel|
          bodies.each { |body| carousel.with_item { body } }
        end
      end

      # The previous and next buttons over the picture.
      # @api private
      def navigation
        safe_join(%i[previous next].map do |direction|
          button = Poetry::Ui::Button::Component.new(variant: :outline, size: :icon, label: say(direction.to_s), class: css(direction),
                                                      data: { slot: "cult-ui-loading-carousel-#{direction}" },
                                                      **stimulus_attributes_for(direction).symbolize_keys)
          render(button) { |b| b.with_leading { render(Poetry::Ui::Icon::Component.new(name: :"arrow-#{direction == :previous ? "left" : "right"}")) } }
        end)
      end

      # The muted row under the pictures, tighter on a wide screen when it holds the bars and the words.
      # @api private
      def footer_attributes
        element_attributes(:footer, { "class" => css(stacked? ? :footer_compact : :footer) })
      end

      # The bars over the words, or beside the count.
      # @api private
      def row_attributes
        element_attributes(:row, { "class" => css(stacked? ? :row_stacked : :row) })
      end

      # A tip's bar: the first is current.
      # @api private
      def indicator_attributes(index)
        element_attributes(:indicator, { "type" => "button", "data-state" => (index.zero? ? "current" : "upcoming"),
                                         "aria-current" => ("true" if index.zero?),
                                         "aria-label" => say("go_to", number: index + 1) }.compact)
      end

      # A bar's fill: filling over the interval, or lit only while current.
      # @api private
      def fill_attributes
        element_attributes(:fill, { "class" => classnames(css(:fill), css(show_progress ? :fill_progress : :fill_toggle)) })
      end

      # The current tip's words, read out when a press changes them.
      # @api private
      def caption_attributes
        element_attributes(:caption, { "aria-live" => "off" })
      end

      # The box the words under the picture sit in.
      # @api private
      def words_box_attributes = element_attributes(:words, {}, stimulus: false)

      # One tip's words under the picture (part :link or :text), or its
      # count (:count): only the first tip's are shown.
      # @api private
      def words_attributes(index, part, extra = {})
        element_attributes(part, { "hidden" => (true unless index.zero?) }.compact.merge(extra), stimulus: :words)
      end

      # A link to a tip's url, in a new tab.
      # @api private
      def link_to_tip(tip) = { "href" => tip[:url], "target" => "_blank", "rel" => "noopener noreferrer" }

      # "Tip N/M".
      # @api private
      def count_text(index) = say("count", number: index + 1, count: tip_list.size)

      # The chevron after the count.
      # @api private
      def chevron
        render(Poetry::Ui::Icon::Component.new(name: :"chevron-right", class: css(:chevron),
                                               data: { slot: "cult-ui-loading-carousel-chevron" }))
      end

      private

      # Whether the bars stack over the words (no words over the picture).
      def stacked? = show_indicators && !background_tips

      # One tip's slide: its picture, the darkening and the words over it.
      def slide(tip)
        parts = [ element_tag(:img, **element_attributes(:image, { "src" => tip[:image], "alt" => say("alt", text: tip[:text]),
                                                                   "draggable" => "false" })) ]
        parts << element_tag(:div, "", **element_attributes(:gradient, { "aria-hidden" => "true" })) if background_gradient
        parts << background_tip(tip) if background_tips
        element_tag(:div, safe_join(parts), **element_attributes(:slide, { "class" => classnames(css(:slide), css(:"slide_#{aspect_ratio}")) }))
      end

      # The words over a picture, a link when the tip has a url.
      def background_tip(tip)
        words = element_tag(:p, tip[:text], **element_attributes(:tip_text))
        words = element_tag(:a, words, **element_attributes(:tip_link, link_to_tip(tip))) if tip[:url].present?
        element_tag(:div, words, **element_attributes(:tip, { "class" => classnames(css(:tip), css(:"tip_#{text_position}")) }))
      end

      def say(entry, **values) = t("community.cult_ui_loading_carousel.#{entry}", default: ENGLISH.fetch(entry), **values)
    end
  end
end
