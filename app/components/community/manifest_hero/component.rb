# frozen_string_literal: true

module Community
  module ManifestHero
    # A landing hero card: one or two logos (image or text) with a separator,
    # a title, a subtitle, an outline and a filled call-to-action button, and
    # a footer row of technology logos. Every part is optional and renders
    # only when given. The buttons take an href (the original's click
    # callbacks become links the host points where it likes).
    #
    # Adapted from manifest's hero (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example Two logos and two buttons
    #   <%= manifest_hero(logo1: { text: "Acme" }, logo2: { text: "Beta" }, title: "Acme x Beta",
    #                     primary_button: { label: "Get Started", href: "/start" }) %>
    class Component < Poetry::Core::Component
      helper :manifest_hero

      AGENT_RULES = [
        "logo1:/logo2: are { text: } or { url:, url_light:, alt: } hashes; buttons are { label:, icon:, href: } hashes with a lucide icon name.",
        "Images are never bundled: pass url: addresses."
      ].freeze

      option :logo1, ActiveModel::Type::Value.new, doc: "Primary logo: { text: } or { url:, url_light:, alt: }."
      option :logo2, ActiveModel::Type::Value.new, doc: "Secondary logo, shown after the separator."
      option :logo_separator, :string, default: "x", doc: "Text between two logos."
      option :title, :string, doc: "The heading."
      option :subtitle, :string, doc: "The text under the heading."
      option :primary_button, ActiveModel::Type::Value.new, doc: "Outline button: { label:, icon:, href: }."
      option :secondary_button, ActiveModel::Type::Value.new, doc: "Filled button: { label:, icon:, href: }."
      option :tech_logos_label, :string, doc: "Caption above the technology logos."
      option :tech_logos, ActiveModel::Type::Value.new, default: [], doc: "A list of { url:, name:, alt: } hashes."

      part "manifest-hero", "The card"
      part "manifest-hero-logos", "The logo row"
      part "manifest-hero-tech", "The technology logos footer"

      private

      def logo(value) = value.present? ? value.to_h.with_indifferent_access : nil
      def logo?(value) = (l = logo(value)) && (l[:url].present? || l[:text].present?)
      def button(value) = value.present? ? value.to_h.with_indifferent_access : nil
      def button?(value) = (b = button(value)) && (b[:label].present? || b[:icon].present?)
      def both_logos? = logo?(logo1) && logo?(logo2)

      def techs
        Array(tech_logos).map { |l| l.to_h.with_indifferent_access }
      end

      def button_for(value, variant)
        b = button(value)
        render(Poetry::Ui::Button::Component.new(variant: variant, size: :lg, href: b[:href].presence, class: css(:button))) do
          safe_join([ (render(Poetry::Ui::Icon::Component.new(name: b[:icon].to_sym, class: "size-5 mr-2")) if b[:icon].present?), b[:label] ].compact)
        end
      end
    end
  end
end
