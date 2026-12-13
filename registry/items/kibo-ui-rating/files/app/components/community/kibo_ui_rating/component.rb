# frozen_string_literal: true

module Community
  module KiboUiRating
    # A row of stars a person rates with. The server renders the value's
    # stars filled; in the browser, hovering a star previews the rating up
    # to it and leaving the row restores it, focusing a star previews it
    # too, a click sets the value, and ArrowRight and ArrowLeft move it by
    # one (Shift or Meta to the ends) with focus following. Each star is a
    # radio named by its count ("3 stars"), the chosen one checked and
    # holding the Tab stop (the first star when nothing is chosen yet).
    # Every change a person makes dispatches
    # community--kibo-ui-rating:change with { value }; with name:, a hidden
    # input carries the value for a form. A control on the page that names
    # the rating's id (data-kibo-ui-rating-for) sets the value as it is
    # typed in and shows each value picked on the stars.
    #
    # Adapted from Kibo UI's rating (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React
    # version is a Rating with one RatingButton per star; this one takes
    # max: for the number of stars and the buttons' options on the root.
    #
    # @example A product rating in a form
    #   <%= form_with model: @review do |form| %>
    #     <%= kibo_ui_rating(value: @review.stars, name: "review[stars]", label: "Your rating") %>
    #   <% end %>
    # @example Ten hearts in the warning colour, shown and never changed
    #   <%= kibo_ui_rating(value: 7, max: 10, icon: :heart, read_only: true, star_class: "text-warning") %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_rating

      AGENT_RULES = [
        "value: is the rating the server renders (0 is none chosen yet); max: is the number of stars.",
        "Give it name: inside a form and the chosen value submits from a hidden input.",
        "Listen for community--kibo-ui-rating:change (detail { value }) to act on a person's pick; " \
        "a field on the page with data-kibo-ui-rating-for: the rating's id sets it and follows it.",
        "star_class: colours the stars (text-warning, text-primary); the default is the text colour."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-rating" do
            register
            value :value
            value :read_only, if: :read_only
            action :leave, on: :mouseleave
          end
        end
        on :star do
          controller :"community--kibo-ui-rating" do
            target :star
            action :pick, on: :click
            action :hover, on: :mouseenter
            action :focus_star, on: :focus
            action :blur_star, on: :blur
            action :navigate, on: :keydown
          end
        end
        on :input do
          controller(:"community--kibo-ui-rating") { target :input }
        end
      end

      option :value, :integer, default: 0, doc: "The rating: how many stars are filled, 0 for none chosen yet."
      option :max, :integer, default: 5, doc: "The number of stars."
      option :read_only, :boolean, default: false, doc: "Shows the rating and takes no hover, click or key."
      option :size, :integer, default: 20, doc: "Each icon's width and height, in pixels."
      option :icon, :symbol, default: :star, format: :"icon-name", doc: "The icon drawn for each star, by its name in the icon set."
      option :name, :string, doc: "The form parameter a hidden input submits the value as."
      option :label, :string, doc: "The group's accessible name; \"Rating\" when blank."
      option :star_class, :string, doc: "Classes for every star, such as a text colour the icon is drawn and filled in."

      validates :max, numericality: { greater_than_or_equal_to: 1 }
      validates :size, numericality: { greater_than: 0 }
      validate :value_in_range

      part "kibo-ui-rating", "The radiogroup holding the stars",
           states: { "data-read-only" => "set when read_only (aria-readonly=\"true\" beside it)" }
      part "kibo-ui-rating-star", "One star: a radio button around the icon",
           states: { "data-filled" => "set while the star is within the value, or within the hovered or focused star" }
      part "kibo-ui-rating-input", "The hidden input that carries the value for a form, with name:"

      # The root: a radiogroup named by label:, read-only when it is.
      def root_attributes
        own = { "role" => "radiogroup", "aria-label" => group_label }
        own.merge!("aria-readonly" => "true", "data-read-only" => "") if read_only
        super(own)
      end

      private

      def group_label = label.presence || t("community.kibo_ui_rating.label", default: "Rating")

      # A star's name: its count, "1 star", "3 stars".
      def star_label(number)
        t("community.kibo_ui_rating.star", count: number, default: number == 1 ? "%{count} star" : "%{count} stars")
      end

      # The star that holds the Tab stop: the chosen one, else the first.
      def tab_stop = value.between?(1, max) ? value - 1 : 0

      # A star's button: a radio checked when it is the value, filled when
      # it is within it, disabled when the rating is read-only.
      def star_attributes(index)
        attrs = { "type" => "button", "role" => "radio", "aria-checked" => (index + 1 == value).to_s,
                  "aria-label" => star_label(index + 1), "class" => [ css(:star), star_class ].compact_blank.join(" ") }
        attrs["data-filled"] = "" if index < value
        if read_only
          attrs["disabled"] = true
        else
          attrs["tabindex"] = index == tab_stop ? "0" : "-1"
        end
        element_attributes(:star, attrs)
      end

      def input_attributes = element_attributes(:input, { "type" => "hidden", "name" => name, "value" => value })

      def value_in_range
        errors.add(:value, "must run from 0 to max: (#{max})") unless value.to_i.between?(0, max.to_i)
      end
    end
  end
end
