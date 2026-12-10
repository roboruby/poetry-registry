# frozen_string_literal: true

module Community
  module AstryxComponentCarousel
    # A row of items that scrolls sideways when it is wider than its
    # container, on Poetry's carousel: a labelled region whose viewport is
    # a real scroll container, so a finger, a trackpad, the wheel and the
    # arrow keys move it with no script. The items sit in one row, centred
    # on the row's height, gap: apart and at their own width; padding:
    # adds a gutter inside both ends that the snap stops honour.
    #
    # The controller follows the scroll. A 4px fade masks an edge only
    # while there is more past it, and a round pill holding a ghost icon
    # Button sits 5px inside each edge only while it has somewhere to go;
    # a hidden pill is inert. A press scrolls about a view: the view less
    # half the first item, never less than one item. With snap: true the
    # items snap to the start edge and a press lands on the stop nearest
    # that step, at least one stop on. With looping: true both pills stay
    # while the row overflows, and a press past an edge goes to the other
    # end. Shift with the wheel scrolls the row. The viewport is a tab stop
    # only while the row overflows, and a pill that hides under the
    # keyboard hands its focus to the viewport.
    #
    # The server renders both pills hidden and no fade, the original's
    # state before its first measurement; the controller measures on
    # connect, and the pills come in without a fade that first time.
    #
    # Adapted from Astryx's Carousel (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Carousel/Carousel.tsx
    # at v0.7.22, with the press under snap from SnapPaging/snapPagingValue.ts
    # and its English names from locales/en.json.
    #
    # @example Cards, with the pills
    #   <%= astryx_component_carousel(label: "Feature cards", gap: 2, snap: true) do |carousel| %>
    #     <% features.each do |feature| %>
    #       <% carousel.with_item do %>
    #         <%= poetry_card(class: "w-50") { feature.title } %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example A gallery that wraps round, without fades
    #   <%= astryx_component_carousel(label: "Photos", looping: true, edge_fade: false) do |carousel| %>
    #     <% photos.each { |photo| carousel.with_item { image_tag(photo.url, alt: photo.caption, class: "h-40") } } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_carousel

      AGENT_RULES = [
        "Declare each item with with_item { ... }: an item keeps its own width, so size what is in it (w-50, min-w-50).",
        "label: names the region (\"Feature cards\"); it is \"Carousel\" when left out.",
        "gap: (1 when left out) and padding: take steps of the spacing scale.",
        "buttons: false drops the pills, edge_fade: false the fades; snap: true snaps items to the start edge; " \
        "looping: true wraps a press past an edge to the other end."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      # The spacing steps gap: takes, and those padding: takes.
      GAPS = [ 0, 0.5, 1, 1.5, 2, 3, 4 ].freeze
      PADDINGS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze

      # The original's English for each name, the default of its lookup.
      ENGLISH = { "label" => "Carousel", "scroll_left" => "Scroll left", "scroll_right" => "Scroll right" }.freeze

      # Each pill: the side it sits on, its icon and its name's entry.
      PILLS = { previous: [ :start, :"chevron-left", "scroll_left" ], next: [ :end, :"chevron-right", "scroll_right" ] }.freeze

      renders_many :items,
                   doc: "One item of the row, as the block; it keeps its own width.",
                   renders: lambda { |&block|
                     raise ArgumentError, "AstryxComponentCarousel with_item requires a content block" unless block

                     slides << block
                     nil
                   }

      use_stimulus do
        on :root do
          controller :"community--astryx-component-carousel" do
            register
            value :looping
            value :snap
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :start do
          controller(:"community--astryx-component-carousel") { target :start }
        end
        on :end do
          controller(:"community--astryx-component-carousel") { target :end }
        end
        on :previous do
          controller(:"community--astryx-component-carousel") { action :previous, on: :click }
        end
        on :next do
          controller(:"community--astryx-component-carousel") { action :next, on: :click }
        end
      end

      option :label, :string, doc: "Names the region for assistive technology; \"Carousel\" when left out."
      option :gap, :float, default: 1, doc: "The space between items: a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3 or 4)."
      option :padding, :float, doc: "A gutter inside both ends of the row, which the snap stops honour: a step of the " \
                                    "spacing scale (0 to 6, 8 or 10)."
      option :buttons, :boolean, default: true, doc: "Shows the previous and next pills where the row can scroll."
      option :edge_fade, :boolean, default: true, doc: "Fades an edge the row can scroll past."
      option :snap, :boolean, default: false, doc: "Snaps each item to the start edge; a press lands on a stop."
      option :looping, :boolean, default: false,
                              doc: "A press past an edge goes to the other end, and both pills stay while the row overflows."

      validates :gap, inclusion: { in: GAPS }
      validates :padding, inclusion: { in: PADDINGS }, allow_nil: true

      part "astryx-component-carousel", "The wrapper round Poetry's carousel and the pills; the controller rides here",
           states: {
             "data-fade" => { condition: "the edges the row can scroll past", values: %w[start end both] },
             "data-edge-fade" => "set when edge_fade: is on",
             "data-snap" => "set when snap: is on"
           }
      part "astryx-component-carousel-controls", "The layer over the row that holds the two pills"
      part "astryx-component-carousel-previous", "The start pill; inert while there is nothing before the view"
      part "astryx-component-carousel-next", "The end pill; inert while there is nothing after the view"

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "AstryxComponentCarousel requires at least one with_item" unless items?
      end

      # The root's attributes: the fade and snap hooks over the core default.
      def root_attributes
        super({ "data-edge-fade" => (edge_fade ? "" : nil), "data-snap" => (snap ? "" : nil) }.compact)
      end

      private

      # The declared items' blocks in render order.
      def slides
        @slides ||= []
      end

      # Poetry's carousel, its track and items set to the original's row.
      def carousel
        bodies = slides.map { capture(&_1) }
        track = [ css(:track), Style::GAP.fetch(step(gap, GAPS)), Style::PADDING[step(padding, PADDINGS)] ].compact.join(" ")
        item = css(:item, class: Style::SNAP_MARGIN[step(padding, PADDINGS)])
        render(Poetry::Ui::Carousel::Component.new(label: label.presence || say("label"), show_controls: false,
                                                   track_classes: track)) do |row|
          bodies.each { |body| row.with_item(classes: item) { body } }
        end
      end

      # The two pills over the row, each a ghost icon Button.
      def controls
        pills = PILLS.map do |direction, (side, icon, name)|
          button = Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label: say(name),
                                                      **stimulus_attributes_for(direction).symbolize_keys)
          element_tag(:div, render(button) { |b| b.with_leading { render(Poetry::Ui::Icon::Component.new(name: icon, class: "size-3")) } },
                      **element_attributes(direction, { "inert" => true }, stimulus: side))
        end
        element_tag(:div, safe_join(pills), **element_attributes(:controls))
      end

      # The step of a scale a value names, nil when none: 1.0 is the step 1.
      def step(value, scale) = scale.find { _1 == value }

      def say(entry) = t("community.astryx_component_carousel.#{entry}", default: ENGLISH.fetch(entry))
    end
  end
end
