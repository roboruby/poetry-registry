# frozen_string_literal: true

module Community
  module MotionPrimitivesCarousel
    # A slide carousel whose track springs sideways to the current slide:
    # previous and next buttons beside the frame (faded in on hover and
    # focus, or always shown), a row of dots below that jump to a slide,
    # and a horizontal drag that pages one slide past ten pixels. Slides
    # are declared with with_item; classes: sizes one (basis-1/3 shows
    # three), and the track then moves one slide's width per step.
    #
    # The server renders the slide at initial_index: in place, with the
    # buttons and dots already in their state. The index is a Stimulus
    # value, so a host can set data-community--motion-primitives-carousel-index-value
    # to drive it, and each change dispatches
    # community--motion-primitives-carousel:change with { index }.
    #
    # Adapted from motion-primitives's carousel (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example Four square slides
    #   <%= motion_primitives_carousel(label: "Artwork", class: "max-w-xs") do |carousel| %>
    #     <% 4.times do |n| %>
    #       <% carousel.with_item(classes: "p-4") { tag.div(n + 1, class: "flex aspect-square items-center justify-center border") } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_carousel

      AGENT_RULES = [
        "Declare slides with with_item; classes: sizes a slide (basis-full default, basis-1/3 for three in view).",
        "The buttons sit outside the frame (12.5% each side): leave the carousel gutter room.",
        "Dragging is a shortcut; the buttons and dots page it too."
      ].freeze

      SLOT_REQUIRED_CONTENT = { item: "the slide" }.freeze
      REQUIRED_SLOTS = { item: "at least one slide" }.freeze

      renders_many :items,
                   doc: "Declares one slide. The content block is required; classes: sizes the slide (basis-full default).",
                   renders: lambda { |classes: nil, &block|
                     raise ArgumentError, "with_item requires a content block (the slide)" unless block

                     slides << Slide.new(classes: classes, block: block)
                     nil
                   }

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-carousel" do
            register
            value :index, from: :current_index
            value :draggable, from: :draggable?
          end
        end
        on :viewport do
          controller :"community--motion-primitives-carousel" do
            target :viewport
          end
        end
        on :drag do
          controller :"community--motion-primitives-carousel" do
            target :drag
          end
        end
        on :content do
          controller :"community--motion-primitives-carousel" do
            target :track
          end
        end
        on :item do
          controller :"community--motion-primitives-carousel" do
            target :item
          end
        end
        on :previous do
          controller :"community--motion-primitives-carousel" do
            target :previous
            action :previous, on: :click
          end
        end
        on :next do
          controller :"community--motion-primitives-carousel" do
            target :next
            action :next, on: :click
          end
        end
        on :dot do
          controller :"community--motion-primitives-carousel" do
            target :dot
            action :go, on: :click
          end
        end
      end

      option :label, :string, doc: "The carousel region's accessible name (default \"Carousel\")."
      option :initial_index, :integer, default: 0, doc: "The slide shown first, counting from 0."
      option :navigation, :boolean, default: true, doc: "Renders the previous and next buttons beside the frame."
      option :always_show_navigation, :boolean, default: false,
        doc: "Keeps the buttons visible; otherwise they fade in on hover and focus."
      option :indicator, :boolean, default: true, doc: "Renders the row of dots below the slides."
      option :disable_drag, :boolean, default: false, doc: "Turns off paging by dragging the track."

      part "motion-primitives-carousel", "The role=region root"
      part "motion-primitives-carousel-viewport", "The overflow-hidden frame"
      part "motion-primitives-carousel-drag", "The layer a drag moves | states: data-dragging (a drag is under way)"
      part "motion-primitives-carousel-content", "The track, offset by --motion-primitives-carousel-offset (a percentage)"
      part "motion-primitives-carousel-item", "One role=group slide"
      part "motion-primitives-carousel-navigation", "The previous and next buttons, wider than the frame"
      part "motion-primitives-carousel-previous", "The previous button | states: disabled on the first slide"
      part "motion-primitives-carousel-next", "The next button | states: disabled on the last slide"
      part "motion-primitives-carousel-indicator", "The row of dots"
      part "motion-primitives-carousel-dot", "One dot | states: data-active (the current slide)"

      PARAM = "data-community--motion-primitives-carousel-index-param"

      def before_render
        raise ArgumentError, "motion_primitives_carousel requires at least one with_item" unless items?
      end

      private

      Slide = Data.define(:classes, :block)

      def slides
        @slides ||= []
      end

      def current_index = initial_index.to_i.clamp(0, [ slides.size - 1, 0 ].max)

      def draggable? = !disable_drag

      def root_attributes
        super({ "role" => "region", "aria-roledescription" => "carousel",
                "aria-label" => label.presence || t("community.motion_primitives_carousel.label", default: "Carousel") })
      end

      def content_attributes
        element_attributes(:content, { "style" => "--motion-primitives-carousel-offset: #{current_index * 100}%" })
      end

      def item_attributes(slide, number)
        element_attributes(:item, { "role" => "group", "aria-roledescription" => "slide",
                                    "aria-label" => "#{number} / #{slides.size}", "class" => css(:item, class: slide.classes) })
      end

      def nav_attributes(direction)
        disabled = direction == :previous ? current_index.zero? : current_index + 1 >= slides.size
        label = direction == :previous ? t("community.motion_primitives_carousel.previous", default: "Previous slide")
                                       : t("community.motion_primitives_carousel.next", default: "Next slide")
        element_attributes(direction, { "type" => "button", "aria-label" => label, "disabled" => disabled,
                                        "class" => css(:button, class: always_show_navigation ? css(:button_shown) : css(:button_hover)) },
                           stimulus: direction)
      end

      def dot_attributes(position)
        active = position == current_index
        element_attributes(:dot, { "type" => "button", PARAM => position, "data-active" => (active ? "" : nil),
                                   "aria-current" => (active ? "true" : nil),
                                   "aria-label" => t("community.motion_primitives_carousel.go", number: position + 1,
                                                                                                default: "Go to slide %{number}") }.compact)
      end
    end
  end
end
