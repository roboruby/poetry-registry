# frozen_string_literal: true

module Community
  module CultUiFeatureCarousel
    # A dark card that steps through four features on its own. Each step
    # has a title, a description and its pictures laid out the step's own
    # way: two side by side, two overlapping, one wide, one centred. Every
    # three seconds, and on a press anywhere on the card, the title and
    # description lift away before the next ones rise into place, the
    # pictures fade and shrink away before the next step's come in, and the
    # progress pills along the top mark the steps before as done and the
    # new one as current. Under the pointer a coloured glow lights the
    # card's rim. The server renders the first step; the controller moves
    # the steps and the stylesheet plays every motion. Reduced motion
    # changes the step at once, and the card then waits for a press.
    #
    # The card's press is a real button laid over it, named by label:;
    # Enter and Space press it from the keyboard. A step the button brings
    # in is read out; one the timer brings in is not.
    #
    # Adapted from cult-ui's feature-carousel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version keeps its step words in constants in its own file and takes
    # each picture's source and class as a prop of its own; here the steps
    # are one option carrying their words and pictures, and the card's
    # gradient is three custom properties where the original takes a class.
    #
    # @example A product tour
    #   <%= cult_ui_feature_carousel(alt: "The app at work", steps: [
    #         { title: "Capture", description: "Save anything in a click.",
    #           images: [image_url("capture.png"), image_url("inbox.png")] },
    #         { title: "Sort", description: "Tags find their own place.",
    #           images: [image_url("tags.png"), image_url("filters.png")] },
    #         { title: "Search", description: "Every word, at once.", images: [image_url("search.png")] },
    #         { title: "Share", description: "One link for the team.", images: [image_url("share.png")] }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_feature_carousel

      CONTROLLER = :"community--cult-ui-feature-carousel"
      # How many pictures each of the four steps lays out.
      IMAGES_PER_STEP = [ 2, 2, 1, 1 ].freeze
      # Each picture's place (a Style element) and how it comes in, by step.
      PLACES = [
        [ [ :image_1_1, "slide-in-left" ], [ :image_1_2, "slide-in-right" ] ],
        [ [ :image_2_1, "fade-in-scale" ], [ :image_2_2, "fade-in-scale" ] ],
        [ [ :image_3, "fade-in-scale" ] ],
        [ [ :image_4, "fade-in-scale" ] ]
      ].freeze
      # The check a done step's dot shows.
      CHECK = "m229.66 77.66-128 128a8 8 0 0 1-11.32 0l-56-56a8 8 0 0 1 11.32-11.32L96 188.69 " \
              "218.34 66.34a8 8 0 0 1 11.32 11.32Z"

      AGENT_RULES = [
        "steps: is exactly four hashes { title:, description:, images:, name: }: steps 1 and 2 take two images, " \
        "steps 3 and 4 one. An image is a URL string, or { src:, class: } where the class merges onto its place.",
        "alt: is the one alternative text every picture carries. name: defaults to \"Step N\".",
        "The card's gradient is the custom properties --cult-ui-feature-carousel-direction, -from and -to, set " \
        "with a class on the root (class: \"[--cult-ui-feature-carousel-direction:to_top_right]\").",
        "The card advances itself every three seconds while motion is on and on every press of its button; " \
        "there is no pause control and no option for the interval."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :texts do
          controller(CONTROLLER) { target :texts }
        end
        on :text do
          controller(CONTROLLER) { target :text }
        end
        on :media do
          controller(CONTROLLER) { target :media }
        end
        on :step do
          controller(CONTROLLER) { target :step }
        end
        on :next do
          controller(CONTROLLER) { action :next, on: :click }
        end
      end

      option :steps, ActiveModel::Type::Value.new, required: true,
                                                    doc: "The four steps, each { title:, description:, images:, name: }: " \
                                                         "steps 1 and 2 take two images, steps 3 and 4 one; an image is " \
                                                         "a URL or { src:, class: }."
      option :alt, :string, required: true, doc: "The alternative text of every picture."
      option :label, :string, doc: "The card button's accessible name; \"Next feature\" when blank."

      part "cult-ui-feature-carousel", "The root: the glow behind the card follows the pointer here",
           vars: { "--cult-ui-feature-carousel-direction" => "the card gradient's direction (to bottom)",
                   "--cult-ui-feature-carousel-from" => "the gradient's first colour",
                   "--cult-ui-feature-carousel-to" => "the gradient's last colour",
                   "--cult-ui-feature-carousel-x" => "the pointer's distance from the left, written by the controller",
                   "--cult-ui-feature-carousel-y" => "the pointer's distance from the top, written by the controller" }
      part "cult-ui-feature-carousel-surface", "The dark card: its gradient, border and corners; it clips the pictures"
      part "cult-ui-feature-carousel-body", "The card's padded box, 450 px tall at least"
      part "cult-ui-feature-carousel-texts", "The steps' words; it is read out when the button changes the step"
      part "cult-ui-feature-carousel-text", "One step's title and description, hidden unless it is the step shown",
           states: { "data-state" => "leaving while it goes out" }
      part "cult-ui-feature-carousel-title", "A step's title"
      part "cult-ui-feature-carousel-description", "A step's description"
      part "cult-ui-feature-carousel-media", "One step's pictures, hidden unless it is the step shown",
           states: { "data-state" => "leaving while they go out", "data-step" => "the step, 1 to 4" }
      part "cult-ui-feature-carousel-layout", "Steps 1 and 2: the box their two pictures are placed in"
      part "cult-ui-feature-carousel-showcase", "Step 4: the centred box its picture sits in"
      part "cult-ui-feature-carousel-image", "A picture, placed by its step",
           states: { "data-preset" => { condition: "always", values: %w[slide-in-left slide-in-right fade-in-scale] },
                     "data-delayed" => "present on a step's second picture, which comes in 0.1 s later" }
      part "cult-ui-feature-carousel-progress", "The band along the top that holds the progress pills"
      part "cult-ui-feature-carousel-nav", "The progress navigation"
      part "cult-ui-feature-carousel-list", "The list of steps"
      part "cult-ui-feature-carousel-step", "A step's pill; the current one is full size, the rest smaller and faded",
           states: { "data-state" => { condition: "always", values: %w[completed current upcoming] } }
      part "cult-ui-feature-carousel-row", "A pill's dot and name"
      part "cult-ui-feature-carousel-dot", "The step's dot: its number, or a check once it is done"
      part "cult-ui-feature-carousel-check", "The check a done step's dot shows"
      part "cult-ui-feature-carousel-check-icon", "The check's glyph"
      part "cult-ui-feature-carousel-number", "The step's number"
      part "cult-ui-feature-carousel-step-name", "The step's name"
      part "cult-ui-feature-carousel-next", "The button over the whole card: it shows the next step"

      # Checks the steps and their pictures.
      # @api private
      def before_render
        raise ArgumentError, "steps: takes four steps" unless steps.is_a?(Array) && steps.size == 4 && steps.all? { _1.respond_to?(:to_h) }

        step_list.each_with_index do |step, index|
          number = index + 1
          raise ArgumentError, "steps: step #{number} needs a title:" if step[:title].blank?

          count = IMAGES_PER_STEP[index]
          raise ArgumentError, "steps: step #{number} takes #{count} image#{"s" if count > 1}" unless step[:images].size == count
          raise ArgumentError, "steps: step #{number}'s images each need a src" if step[:images].any? { _1[:src].blank? }
        end
      end

      # The four steps, their keys as symbols, each with a name and its
      # pictures as { src:, class: }.
      #
      # @return [Array<Hash>]
      def step_list
        @step_list ||= steps.map.with_index do |given, index|
          step = given.to_h.transform_keys(&:to_sym)
          images = step[:images].is_a?(Array) ? step[:images] : [ step[:images] ].compact
          { name: step[:name].presence || t("community.cult_ui_feature_carousel.step", default: "Step %{number}", number: index + 1),
            title: step[:title], description: step[:description],
            images: images.map { |image| image.respond_to?(:to_h) && !image.is_a?(String) ? image.to_h.transform_keys(&:to_sym) : { src: image } } }
        end
      end

      # The words of every step, read out when the button moves them.
      # @api private
      def texts_attributes
        element_attributes(:texts, { "id" => texts_id, "aria-live" => "off" })
      end

      # One step's words: only the first is shown.
      # @api private
      def text_attributes(index)
        element_attributes(:text, { "hidden" => (true unless index.zero?) }.compact)
      end

      # One step's pictures: only the first step's are shown.
      # @api private
      def media_attributes(index)
        element_attributes(:media, { "data-step" => index + 1, "hidden" => (true unless index.zero?) }.compact)
      end

      # A picture at its place in its step, with how it comes in.
      # @api private
      def image_attributes(index, order)
        image = step_list[index][:images][order]
        place, preset = PLACES[index][order]
        element_attributes(:image, { "src" => image[:src], "alt" => alt, "draggable" => "false", "data-preset" => preset,
                                     "data-delayed" => ("" if order.positive?),
                                     "class" => classnames(css(:image), css(place), image[:class]) }.compact)
      end

      # The progress navigation, named for what it shows.
      # @api private
      def nav_attributes
        element_attributes(:nav, { "aria-label" => t("community.cult_ui_feature_carousel.progress", default: "Progress") })
      end

      # A step's pill: the first is current.
      # @api private
      def step_attributes(index)
        element_attributes(:step, { "data-state" => (index.zero? ? "current" : "upcoming"),
                                    "aria-current" => ("step" if index.zero?) }.compact)
      end

      # The check's glyph.
      # @api private
      def check_icon
        element_tag(:svg, element_tag(:path, "", d: CHECK),
                    **element_attributes(:check_icon, { "xmlns" => "http://www.w3.org/2000/svg", "viewBox" => "0 0 256 256",
                                                        "fill" => "currentColor", "aria-hidden" => "true", "focusable" => "false" }))
      end

      # The button over the card.
      # @api private
      def next_attributes
        element_attributes(:next, { "type" => "button", "aria-controls" => texts_id,
                                    "aria-label" => label.presence || t("community.cult_ui_feature_carousel.next", default: "Next feature") })
      end

      private

      def texts_id = @texts_id ||= "#{poetry_instance_id("cult-ui-feature-carousel")}-texts"
    end
  end
end
