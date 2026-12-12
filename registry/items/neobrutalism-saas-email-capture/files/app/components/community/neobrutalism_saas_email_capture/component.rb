# frozen_string_literal: true

module Community
  module NeobrutalismSaasEmailCapture
    # An email field and a submit button in the Neobrutalism look, or, once the
    # address is taken, a green line thanking the visitor. The form posts the
    # address to url:; the host renders submitted: true on the page it returns.
    #
    # Adapted from Neobrutalism components' saas-email-capture (MIT, Copyright
    # (c) 2023 Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
    #
    # @example A form that posts to a signup route
    #   <%= neobrutalism_saas_email_capture(url: signups_path, cta: "Join the list") %>
    # @example The line a host draws after the post
    #   <%= neobrutalism_saas_email_capture(url: signups_path, submitted: true) %>
    class Component < Poetry::Core::Component
      helper :neobrutalism_saas_email_capture

      AGENT_RULES = [
        "url: is required: the form posts the email field there, with the authenticity token. Render submitted: true on the page the host returns after the post.",
        "variant: :neutral draws the button on the white surface; :default draws it in the main blue."
      ].freeze

      option :url, :string, required: true, doc: "The address the form posts to."
      option :cta, :string, default: "Get started", doc: "The button's words."
      option :variant, :symbol, default: :default, doc: "The button's fill: default (the main blue) or neutral (the white surface)."
      option :name, :string, default: "email", doc: "The email field's name, so a host can nest it (subscriber[email])."
      option :submitted, :boolean, default: false, doc: "Draws the thank-you line in place of the form."

      style :layout, default: -> { submitted ? :line : :form }, variants: %i[form line]

      part "neobrutalism-saas-email-capture", "The form, or the thank-you line"

      private

      def input_id = @input_id ||= "#{poetry_instance_id("neobrutalism-saas-email-capture")}-field"

      # The root's attributes as form_with takes them: data-* under data:,
      # the rest as they are.
      def form_attributes
        attrs = root_attributes.symbolize_keys
        data = attrs.select { |key, _| key.start_with?("data-") }.transform_keys { _1.to_s.delete_prefix("data-").tr("-", "_").to_sym }
        attrs.reject { |key, _| key.start_with?("data-") }.merge(data: data)
      end

      def button_variant = variant.to_sym == :neutral ? :outline : :default
    end
  end
end
