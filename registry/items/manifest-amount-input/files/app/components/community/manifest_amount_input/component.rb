# frozen_string_literal: true

module Community
  module ManifestAmountInput
    # An amount input: a large centered amount between round minus and plus
    # buttons that step it within min and max, a row of preset amounts to
    # pick from, and click-to-edit on the amount itself (Enter or leaving
    # the field commits). With confirmable: true a Confirm button
    # dispatches community--manifest-amount-input:confirm with { value }.
    #
    # Adapted from manifest's amount-input (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest-ui.
    #
    # @example A donation amount
    #   <%= manifest_amount_input(presets: [25, 50, 100, 250], min: 10, max: 500,
    #         step: 5, currency: "USD", label: "Donation Amount", value: 50, confirmable: true) %>
    class Component < Poetry::Core::Component
      helper :manifest_amount_input

      # What Intl.NumberFormat("en-US") prints for the common codes; any
      # other code shows as itself, as Intl does.
      SYMBOLS = {
        "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CNY" => "CN¥", "INR" => "₹",
        "KRW" => "₩", "CAD" => "CA$", "AUD" => "A$", "NZD" => "NZ$", "MXN" => "MX$", "BRL" => "R$",
        "HKD" => "HK$", "ILS" => "₪", "VND" => "₫", "TWD" => "NT$", "PHP" => "₱"
      }.freeze

      AGENT_RULES = [
        "presets: is a list of whole amounts shown as quick-pick buttons, in the currency's symbol.",
        "value: is clamped to min..max; the minus and plus buttons step by step:.",
        "Confirm only dispatches community--manifest-amount-input:confirm with { value }; the host page acts on it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-amount-input" do
            register
            value :amount, from: :amount
            value :min, from: :min
            value :max, from: :max
            value :step, from: :step
            value :symbol, from: :symbol
          end
        end
        on :decrement do
          controller :"community--manifest-amount-input" do
            target :decrement
            action :decrement, on: :click
          end
        end
        on :increment do
          controller :"community--manifest-amount-input" do
            target :increment
            action :increment, on: :click
          end
        end
        on :display do
          controller :"community--manifest-amount-input" do
            target :display
            action :edit, on: :click
          end
        end
        on :editor do
          controller :"community--manifest-amount-input" do
            target :editor
          end
        end
        on :input do
          controller :"community--manifest-amount-input" do
            target :input
            action :type, on: :input
            action :commit, on: :blur
            action :commit_on_enter, on: :keydown
          end
        end
        on :preset do
          controller :"community--manifest-amount-input" do
            target :preset
            action :pick, on: :click
          end
        end
        on :confirm do
          controller :"community--manifest-amount-input" do
            action :confirm, on: :click
          end
        end
      end

      option :presets, ActiveModel::Type::Value.new, default: [], doc: "Quick-pick amounts shown as buttons."
      option :min, :integer, default: 0, doc: "The smallest amount."
      option :max, :integer, default: 10_000, doc: "The largest amount."
      option :step, :integer, default: 10, doc: "How far the minus and plus buttons move the amount."
      option :currency, :string, default: "EUR", doc: "The ISO currency code whose symbol prefixes the amounts."
      option :label, :string, default: "Amount", doc: "The text beside the amount."
      option :value, :integer, default: 0, doc: "The amount shown first, clamped to min..max."
      option :confirmable, :boolean, default: false, doc: "Shows a Confirm button that dispatches community--manifest-amount-input:confirm."

      part "manifest-amount-input", "The card holding the amount row and the presets row"
      part "manifest-amount-input-stepper", "The minus button, the amount and the plus button"
      part "manifest-amount-input-amount", "The amount, a button that turns into a text field when pressed"
      part "manifest-amount-input-preset", "One preset amount | states: aria-pressed=true when it is the amount"

      private

      def amount = value.to_i.clamp(min, [ min, max ].max)
      def symbol = SYMBOLS.fetch(currency.to_s.upcase, currency.to_s.upcase)
      def preset_values = Array(presets).map(&:to_i)
      def money(number) = "#{symbol}#{number}"
    end
  end
end
