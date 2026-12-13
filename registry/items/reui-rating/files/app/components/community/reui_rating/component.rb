# frozen_string_literal: true

module Community
  module ReuiRating
    # A row of stars showing a rating, a decimal included: 3.5 fills three
    # stars and half of the fourth. Read-only by default, it is one picture
    # named "3.5 out of 5 stars". show_value: prints the rating beside the
    # stars with one decimal, in the muted text colour.
    #
    # With editable: the stars are radios a person rates with. Hovering a
    # star previews the rating up to it (the printed value follows) and
    # leaving it restores the rating; a click sets it, and ArrowRight and
    # ArrowLeft (ArrowDown and ArrowUp) move it by one with focus following.
    # Each star is a radio named by its count ("3 stars"), the chosen one
    # checked and holding the Tab stop (the first star while no whole star
    # is chosen). A pick that changes the rating dispatches
    # community--reui-rating:change with { value }; with name:, a hidden
    # input carries it for a form.
    #
    # Adapted from ReUI's rating (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui. The original's rating prop is
    # value: here, its starClassName (which styles the printed value, not
    # the stars) is value_class:, and its onRatingChange is the change
    # event.
    #
    # @example An average shown with its number
    #   <%= reui_rating(value: 4.5, show_value: true) %>
    # @example A product rating set in a form
    #   <%= form_with model: @review do |form| %>
    #     <%= reui_rating(value: @review.stars, editable: true, name: "review[stars]", label: "Your rating") %>
    #   <% end %>
    # @example Large stars in the theme's warning colour
    #   <%= reui_rating(value: 3, size: :lg, color: "var(--warning)") %>
    class Component < Poetry::Core::Component
      helper :reui_rating

      SIZES = %i[sm default lg].freeze
      # Each size's star, in pixels: the icon's own width and height.
      PIXELS = { sm: 16, default: 20, lg: 24 }.freeze
      # The original's filled star: Tailwind's yellow-400.
      YELLOW = "oklch(0.852 0.199 91.936)"

      AGENT_RULES = [
        "value: is the rating, a decimal included (3.5 fills half the fourth star); max_rating: is the number of stars.",
        "Read-only by default; editable: true makes the stars radios a click or the arrow keys set.",
        "Listen for community--reui-rating:change (detail { value }) to act on a person's pick; " \
        "inside a form give it name: and the value submits from a hidden input.",
        "color: is the filled stars' colour, any CSS colour (var(--warning)); the original's yellow by default."
      ].freeze

      use_stimulus do
        on :root, if: :editable do
          controller :"community--reui-rating" do
            register
            value :value
          end
        end
        on :star, if: :editable do
          controller :"community--reui-rating" do
            target :star
            action :pick, on: :click
            action :hover, on: :mouseenter
            action :leave, on: :mouseleave
            action :navigate, on: :keydown
          end
        end
        on :star_fill, if: :editable do
          controller(:"community--reui-rating") { target :fill }
        end
        on :value, if: :editable do
          controller(:"community--reui-rating") { target :readout }
        end
        on :input, if: :editable do
          controller(:"community--reui-rating") { target :input }
        end
      end

      style :size, default: :default, variants: SIZES, doc: "sm, default or lg: stars of 16, 20 or 24px, and the value's text."

      option :value, :float, default: 0, doc: "The rating: how many stars are filled, a decimal filling part of a star."
      option :max_rating, :integer, default: 5, doc: "The number of stars."
      option :show_value, :boolean, default: false, doc: "Prints the rating beside the stars, with one decimal."
      option :editable, :boolean, default: false, doc: "Makes the stars radios a person sets by click or arrow keys."
      option :name, :string, doc: "The form parameter a hidden input submits the value as."
      option :label, :string,
             doc: "The accessible name: the group's when editable (\"Rating\"), else the picture's (\"4.5 out of 5 stars\")."
      option :color, :string, default: YELLOW, doc: "The filled stars' colour: any CSS colour, a theme token included."
      option :value_class, :string, doc: "Classes for the printed value (the original's starClassName)."

      validates :max_rating, numericality: { greater_than_or_equal_to: 1 }
      validate :value_in_range

      part "reui-rating", "The root: a picture of the rating, or a radiogroup when editable",
           states: { "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
                     "data-editable" => "set when editable" }
      part "reui-rating-stars", "The row of stars"
      part "reui-rating-star", "One star: a radio button when editable",
           states: { "data-filled" => "set while the star is wholly within the shown rating" }
      part "reui-rating-star-empty", "The star's outline, in the muted colour"
      part "reui-rating-star-fill", "The svg that clips the filled star to the star's share of the rating (its width attribute)"
      part "reui-rating-star-filled", "The filled star, in color:"
      part "reui-rating-value", "The printed rating, with show_value:"
      part "reui-rating-input", "The hidden input that carries the value for a form, with name:"

      # The root: a picture named by the rating, or a radiogroup named by
      # label: when editable.
      def root_attributes
        own = { "data-size" => size.to_s }
        if editable
          own.merge!("role" => "radiogroup", "aria-label" => label.presence || t("community.reui_rating.label", default: "Rating"),
                     "data-editable" => "")
        else
          own.merge!("role" => "img", "aria-label" => label.presence || picture_label)
        end
        super(own)
      end

      # The printed rating, with one decimal: "4.5", "0.0".
      def value_text = format("%.1f", value.to_f.round(1))

      private

      def pixels = PIXELS.fetch(size.to_sym, PIXELS[:default])

      def icon_class(part) = [ css(part), css(:"icon_#{size}") ].compact_blank.join(" ")

      # "4.5 out of 5 stars": the read-only picture's name.
      def picture_label
        t("community.reui_rating.picture", value: number_text, max: max_rating, default: "%{value} out of %{max} stars")
      end

      # The rating as a person reads it and a form submits it: 4, 4.5.
      def number_text
        number = value.to_f
        (number % 1).zero? ? number.to_i.to_s : number.to_s
      end

      # A star's name: its count, "1 star", "3 stars".
      def star_label(number)
        t("community.reui_rating.star", count: number, default: number == 1 ? "%{count} star" : "%{count} stars")
      end

      # The star that holds the Tab stop: the chosen whole star, else the first.
      def tab_stop
        number = value.to_f
        (number % 1).zero? && number.between?(1, max_rating) ? number.to_i - 1 : 0
      end

      # How much of a star (1-based) the rating fills, as a percentage.
      def fill_percent(number)
        share = (value.to_f - (number - 1)).clamp(0, 1)
        format("%g%%", (share * 100).round(2))
      end

      # A star: a radio button when editable, checked when it is the value;
      # a plain box when not.
      def star_attributes(index)
        attrs = { "class" => [ css(:star), (css(:star_button) if editable) ].compact_blank.join(" ") }
        attrs["data-filled"] = "" if value.to_f >= index + 1
        if editable
          attrs.merge!("type" => "button", "role" => "radio", "aria-checked" => (value.to_f == index + 1).to_s,
                       "aria-label" => star_label(index + 1), "tabindex" => index == tab_stop ? "0" : "-1")
        end
        element_attributes(:star, attrs)
      end

      # The empty star under the filled one.
      def empty_icon
        render Poetry::Ui::Icon::Component.new(name: :star, class: icon_class(:star_empty), width: pixels, height: pixels,
                                               "data-slot": "reui-rating-star-empty")
      end

      # The filled star, clipped by its svg to the star's share.
      def filled_icon
        render Poetry::Ui::Icon::Component.new(name: :star, class: icon_class(:star_filled), width: pixels, height: pixels,
                                               "data-slot": "reui-rating-star-filled")
      end

      # The clip: an svg as tall as the star and as wide as its share of the
      # rating, through the width attribute (no style attribute), its
      # colour the filled star's.
      def fill_attributes(index)
        element_attributes(:star_fill, { "width" => fill_percent(index + 1), "height" => "100%", "color" => color,
                                         "aria-hidden" => "true", "focusable" => "false" })
      end

      def value_attributes
        element_attributes(:value, { "class" => [ css(:value), css(:"value_#{size}"), value_class ].compact_blank.join(" ") })
      end

      def input_attributes = element_attributes(:input, { "type" => "hidden", "name" => name, "value" => number_text })

      def value_in_range
        errors.add(:value, "must run from 0 to max_rating: (#{max_rating})") unless value.to_f.between?(0, max_rating.to_i)
      end
    end
  end
end
