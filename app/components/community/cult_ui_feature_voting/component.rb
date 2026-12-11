# frozen_string_literal: true

module Community
  module CultUiFeatureVoting
    # A list of features a person can up-vote: each row holds a title, a
    # description and a vote button with a count. A click on the button adds
    # the person's vote or takes it back, never below zero, and the rows
    # re-sort at once by their counts. The server renders every count, every
    # voted state and the order it is given; the controller changes them as
    # votes are cast and dispatches a change event. Three layouts: :upvote is a
    # stacked arrow-and-count button before the words, :inline puts the count
    # and a "Vote" button at the end of the row, :compact is a borderless row
    # with the title and a small arrow-and-count button at its end.
    #
    # Adapted from cult-ui's feature-voting (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a compound of parts with controlled vote maps; this one is one
    # component with an item slot and change events.
    #
    # @example A sorted list with one vote already cast
    #   <%= cult_ui_feature_voting(sort: :desc) do |list| %>
    #     <% list.with_item(value: "dark-mode", title: "Dark Mode", description: "System-wide dark mode", votes: 142, voted: true) %>
    #     <% list.with_item(value: "api", title: "API Access", description: "Public API", votes: 203) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_feature_voting

      IDENTIFIER = "community--cult-ui-feature-voting"
      LAYOUTS = %i[upvote inline compact].freeze
      SORTS = %i[desc asc none].freeze

      AGENT_RULES = [
        "Items via with_item(value:, title:, description:, votes:, voted:, disabled:); votes: and voted: are the " \
        "state the server renders and the order sort: gives (:desc, :asc, or :none to keep the given order).",
        "A click on an item's button votes (+1) or removes the vote (-1, never below 0), re-sorts the rows and " \
        "dispatches community--cult-ui-feature-voting:change with detail { value, voted, votes }.",
        "layout: :compact shows the title and a small arrow-and-count button in a borderless row; a description is not shown.",
        "There is no url:; record votes by listening for the change event."
      ].freeze

      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      renders_many :items,
                   doc: "One feature: value: (its id), title:, description:, votes: (its count), voted: (the " \
                        "person has voted), disabled: (cannot be voted on); class: lands on the row.",
                   renders: lambda { |value:, title:, description: nil, votes: 0, voted: false, disabled: false, **attrs|
                     entries << { value: value.to_s, title: title, description: description, votes: votes.to_i,
                                  voted: voted, disabled: disabled, attrs: attrs, index: entries.size }
                     nil
                   }

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :sort
            value :disabled
            value :vote_label, from: :vote_text
            value :remove_label, from: :remove_text
          end
        end
        on :item do
          controller(IDENTIFIER.to_sym) { target :item }
        end
        on :trigger do
          controller(IDENTIFIER.to_sym) do
            target :trigger
            action :toggle, on: :click
          end
        end
        on :count do
          controller(IDENTIFIER.to_sym) { target :count }
        end
      end

      option :sort, :symbol, default: :desc, doc: "Row order by votes: :desc, :asc, or :none for the order given."
      option :layout, :symbol, default: :upvote, doc: "`:upvote` (arrow and count stacked in a button), `:inline`, or `:compact` (borderless rows, title and a small arrow-and-count button; no description)."
      option :label, :string, default: "Feature voting list", doc: "The list's accessible name."
      option :disabled, :boolean, default: false, doc: "Locks every row: the buttons do nothing."

      validates :layout, inclusion: { in: LAYOUTS }
      validates :sort, inclusion: { in: SORTS }

      part "cult-ui-feature-voting", "The ul of rows", states: { "data-disabled" => "present while the list is locked" }
      part "cult-ui-feature-voting-item", "One feature row (an li)",
           states: { "data-voted" => "present while the person has voted", "data-disabled" => "present while locked" }
      part "cult-ui-feature-voting-trigger", "The vote button; aria-pressed follows the vote",
           states: { "data-state" => { condition: "always", values: %w[idle voted] } }
      part "cult-ui-feature-voting-arrow", "The arrow in the upvote and compact layouts"
      part "cult-ui-feature-voting-count", "The row's vote count"
      part "cult-ui-feature-voting-text", "The column holding the title and description"
      part "cult-ui-feature-voting-title", "The feature's title"
      part "cult-ui-feature-voting-description", "The feature's description"
      part "cult-ui-feature-voting-actions", "The inline layout's count and button"

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "CultUiFeatureVoting requires at least one with_item" unless items?
      end

      # The root's attributes.
      def root_attributes
        super({ "aria-label" => label, "data-layout" => layout.to_s, "data-disabled" => (disabled ? "" : nil) }.compact)
      end

      # The words the controller gives a button, from the server.
      # @api private
      def vote_text = t("community.cult_ui_feature_voting.vote", default: "Vote for feature")

      # @api private
      def remove_text = t("community.cult_ui_feature_voting.remove", default: "Remove vote for feature")

      # The rows in the order the sort gives; ties keep the order given.
      # @api private
      def sorted_items
        case sort.to_sym
        when :desc then entries.sort_by { |entry| [ -entry[:votes], entry[:index] ] }
        when :asc then entries.sort_by { |entry| [ entry[:votes], entry[:index] ] }
        else entries
        end
      end

      # One row.
      # @api private
      def item_tag(entry)
        locked = disabled || entry[:disabled]
        attrs = entry[:attrs].transform_keys(&:to_s)
        classes = [ css(:item), css(:"item_#{layout}"), attrs.delete("class") ].compact.join(" ")
        markup = { "class" => classes, "data-feature" => entry[:value], "data-vote-count" => entry[:votes].to_s, "data-position" => entry[:index].to_s,
                   "data-voted" => (entry[:voted] ? "" : nil), "data-disabled" => (locked ? "" : nil) }
        element_tag(:li, **element_attributes(:item, markup.merge(attrs).compact)) do
          if inline?
            safe_join([ text_column(entry), actions(entry, locked) ])
          elsif compact?
            safe_join([ text_column(entry), trigger_tag(entry, locked) ])
          else
            safe_join([ trigger_tag(entry, locked), text_column(entry) ])
          end
        end
      end

      private

      def entries = @entries ||= []
      def inline? = layout.to_sym == :inline
      def compact? = layout.to_sym == :compact

      def text_column(entry)
        return element_tag(:span, entry[:title], **element_attributes(:title, { "class" => "#{css(:title)} #{css(:title_compact)}" })) if compact?

        element_tag(:div, **element_attributes(:text)) do
          safe_join([
            element_tag(:span, entry[:title], **element_attributes(:title, { "class" => title_class(entry) })),
            (if entry[:description].present?
               element_tag(:span, entry[:description], **element_attributes(:description, { "class" => "#{css(:description)} #{css(:"description_#{layout}")}" }))
             end)
          ].compact)
        end
      end

      def title_class(entry)
        return "#{css(:title)} #{css(:title_upvote)}" unless inline?

        entry[:description].present? ? "#{css(:title)} font-medium" : css(:title)
      end

      def actions(entry, locked)
        element_tag(:div, **element_attributes(:actions)) { safe_join([ count_tag(entry), trigger_tag(entry, locked) ]) }
      end

      def count_tag(entry)
        element_tag(:span, entry[:votes].to_s, **element_attributes(:count, { "class" => css(:"count_#{layout}") }))
      end

      def trigger_tag(entry, locked)
        markup = { "type" => "button", "class" => "#{css(:trigger)} #{css(:"trigger_#{layout}")}",
                   "aria-label" => entry[:voted] ? remove_text : vote_text, "aria-pressed" => entry[:voted].to_s,
                   "data-state" => entry[:voted] ? "voted" : "idle", "disabled" => (locked ? true : nil) }.compact
        element_tag(:button, **element_attributes(:trigger, markup)) do
          if inline?
            t("community.cult_ui_feature_voting.button", default: "Vote")
          else
            safe_join([ render(Poetry::Ui::Icon::Component.new(name: :"arrow-up", class: css(:"arrow_#{layout}"))), count_tag(entry) ])
          end
        end
      end
    end
  end
end
