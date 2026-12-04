# frozen_string_literal: true

module Community
  module ShadcnSpaceRating03
    # A numbered scale of radio buttons from 0 to max, the low and high
    # ends labelled above it: the net promoter or ease-of-use question as a
    # form field. A native radio group, so it holds its value, submits under
    # its name and takes the arrow keys without JavaScript.
    #
    # Adapted from Shadcn Space's rating-03 (MIT, Copyright (c) 2026 Shadcn
    # Space), https://github.com/shadcnspace/shadcnspace.
    #
    # @example In a survey form
    #   <%= form_with model: @response do |form| %>
    #     <%= shadcn_space_rating_03(name: "response[score]", legend: "How easy are we to do business with?", value: @response.score) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :shadcn_space_rating_03

      AGENT_RULES = [
        "legend: is the question; it names the group for screen readers and shows above the scale.",
        "name: is the form parameter; the chosen number submits with the form."
      ].freeze

      option :name, :string, required: true, doc: "The form parameter the chosen number submits as."
      option :legend, :string, required: true, doc: "The question the scale answers."
      option :value, :integer, doc: "The number already chosen, if any."
      option :max, :integer, default: 10, doc: "The top of the scale; it starts at 0."
      option :low_label, :string, default: "Extremely difficult", doc: "What the low end means."
      option :high_label, :string, default: "Extremely easy", doc: "What the high end means."
      option :disabled, :boolean, default: false, doc: "Shows the scale dimmed and submits nothing."
      option :required, :boolean, default: false, doc: "The form will not submit without a choice."

      validates :max, numericality: { greater_than: 0, less_than_or_equal_to: 20 }

      part "shadcn-space-rating03", "The fieldset around the question and the scale",
           states: { "data-disabled" => { condition: "when disabled" } }
      part "shadcn-space-rating03-legend", "The question"
      part "shadcn-space-rating03-ends", "The labels for the low and high ends"
      part "shadcn-space-rating03-options", "The row of numbered radio buttons"

      # The root: a fieldset, disabled as a whole when the scale is.
      def root_attributes
        super("disabled" => (disabled || nil), "data-disabled" => (disabled ? "" : nil))
      end

      private

      # The id the ends' labels share, so each radio names its scale. Asked
      # for once: poetry_instance_id answers a new id each time, and the
      # labels and the radios that name them must agree.
      def ends_id = @ends_id ||= "#{poetry_instance_id("shadcn-space-rating-03")}-ends"
    end
  end
end
