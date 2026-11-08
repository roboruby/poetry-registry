# frozen_string_literal: true

module Community
  module ManifestContactForm
    # A contact form card: an optional title and subtitle, first and last
    # name, a phone number behind a searchable country-code picker, email,
    # a message, an "Attach a file" button that turns into a removable chip
    # once a file is chosen, and a submit button with a loading state. The
    # form posts to url: as multipart params under contact[...] (first_name,
    # last_name, country_id, phone_number, email, message, attachment).
    #
    # Adapted from manifest's contact-form (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example On a contact page
    #   <%= manifest_contact_form(title: "Get in Touch", submit_label: "Send Message",
    #                             url: contact_messages_path) %>
    class Component < Poetry::Core::Component
      helper :manifest_contact_form

      # The phone country codes the picker offers: id, dialling code, name, flag.
      COUNTRIES = [
        [ "af", "+93", "Afghanistan", "\u{1F1E6}\u{1F1EB}" ],
        [ "al", "+355", "Albania", "\u{1F1E6}\u{1F1F1}" ],
        [ "dz", "+213", "Algeria", "\u{1F1E9}\u{1F1FF}" ],
        [ "ar", "+54", "Argentina", "\u{1F1E6}\u{1F1F7}" ],
        [ "am", "+374", "Armenia", "\u{1F1E6}\u{1F1F2}" ],
        [ "au", "+61", "Australia", "\u{1F1E6}\u{1F1FA}" ],
        [ "at", "+43", "Austria", "\u{1F1E6}\u{1F1F9}" ],
        [ "az", "+994", "Azerbaijan", "\u{1F1E6}\u{1F1FF}" ],
        [ "bh", "+973", "Bahrain", "\u{1F1E7}\u{1F1ED}" ],
        [ "bd", "+880", "Bangladesh", "\u{1F1E7}\u{1F1E9}" ],
        [ "by", "+375", "Belarus", "\u{1F1E7}\u{1F1FE}" ],
        [ "be", "+32", "Belgium", "\u{1F1E7}\u{1F1EA}" ],
        [ "bo", "+591", "Bolivia", "\u{1F1E7}\u{1F1F4}" ],
        [ "ba", "+387", "Bosnia", "\u{1F1E7}\u{1F1E6}" ],
        [ "br", "+55", "Brazil", "\u{1F1E7}\u{1F1F7}" ],
        [ "bg", "+359", "Bulgaria", "\u{1F1E7}\u{1F1EC}" ],
        [ "kh", "+855", "Cambodia", "\u{1F1F0}\u{1F1ED}" ],
        [ "cm", "+237", "Cameroon", "\u{1F1E8}\u{1F1F2}" ],
        [ "ca", "+1", "Canada", "\u{1F1E8}\u{1F1E6}" ],
        [ "cl", "+56", "Chile", "\u{1F1E8}\u{1F1F1}" ],
        [ "cn", "+86", "China", "\u{1F1E8}\u{1F1F3}" ],
        [ "co", "+57", "Colombia", "\u{1F1E8}\u{1F1F4}" ],
        [ "cr", "+506", "Costa Rica", "\u{1F1E8}\u{1F1F7}" ],
        [ "hr", "+385", "Croatia", "\u{1F1ED}\u{1F1F7}" ],
        [ "cu", "+53", "Cuba", "\u{1F1E8}\u{1F1FA}" ],
        [ "cy", "+357", "Cyprus", "\u{1F1E8}\u{1F1FE}" ],
        [ "cz", "+420", "Czech Republic", "\u{1F1E8}\u{1F1FF}" ],
        [ "dk", "+45", "Denmark", "\u{1F1E9}\u{1F1F0}" ],
        [ "do", "+1", "Dominican Republic", "\u{1F1E9}\u{1F1F4}" ],
        [ "ec", "+593", "Ecuador", "\u{1F1EA}\u{1F1E8}" ],
        [ "eg", "+20", "Egypt", "\u{1F1EA}\u{1F1EC}" ],
        [ "sv", "+503", "El Salvador", "\u{1F1F8}\u{1F1FB}" ],
        [ "ee", "+372", "Estonia", "\u{1F1EA}\u{1F1EA}" ],
        [ "et", "+251", "Ethiopia", "\u{1F1EA}\u{1F1F9}" ],
        [ "fi", "+358", "Finland", "\u{1F1EB}\u{1F1EE}" ],
        [ "fr", "+33", "France", "\u{1F1EB}\u{1F1F7}" ],
        [ "ge", "+995", "Georgia", "\u{1F1EC}\u{1F1EA}" ],
        [ "de", "+49", "Germany", "\u{1F1E9}\u{1F1EA}" ],
        [ "gh", "+233", "Ghana", "\u{1F1EC}\u{1F1ED}" ],
        [ "gr", "+30", "Greece", "\u{1F1EC}\u{1F1F7}" ],
        [ "gt", "+502", "Guatemala", "\u{1F1EC}\u{1F1F9}" ],
        [ "hn", "+504", "Honduras", "\u{1F1ED}\u{1F1F3}" ],
        [ "hk", "+852", "Hong Kong", "\u{1F1ED}\u{1F1F0}" ],
        [ "hu", "+36", "Hungary", "\u{1F1ED}\u{1F1FA}" ],
        [ "is", "+354", "Iceland", "\u{1F1EE}\u{1F1F8}" ],
        [ "in", "+91", "India", "\u{1F1EE}\u{1F1F3}" ],
        [ "id", "+62", "Indonesia", "\u{1F1EE}\u{1F1E9}" ],
        [ "ir", "+98", "Iran", "\u{1F1EE}\u{1F1F7}" ],
        [ "iq", "+964", "Iraq", "\u{1F1EE}\u{1F1F6}" ],
        [ "ie", "+353", "Ireland", "\u{1F1EE}\u{1F1EA}" ],
        [ "il", "+972", "Israel", "\u{1F1EE}\u{1F1F1}" ],
        [ "it", "+39", "Italy", "\u{1F1EE}\u{1F1F9}" ],
        [ "jm", "+1", "Jamaica", "\u{1F1EF}\u{1F1F2}" ],
        [ "jp", "+81", "Japan", "\u{1F1EF}\u{1F1F5}" ],
        [ "jo", "+962", "Jordan", "\u{1F1EF}\u{1F1F4}" ],
        [ "kz", "+7", "Kazakhstan", "\u{1F1F0}\u{1F1FF}" ],
        [ "ke", "+254", "Kenya", "\u{1F1F0}\u{1F1EA}" ],
        [ "kw", "+965", "Kuwait", "\u{1F1F0}\u{1F1FC}" ],
        [ "lv", "+371", "Latvia", "\u{1F1F1}\u{1F1FB}" ],
        [ "lb", "+961", "Lebanon", "\u{1F1F1}\u{1F1E7}" ],
        [ "lt", "+370", "Lithuania", "\u{1F1F1}\u{1F1F9}" ],
        [ "lu", "+352", "Luxembourg", "\u{1F1F1}\u{1F1FA}" ],
        [ "my", "+60", "Malaysia", "\u{1F1F2}\u{1F1FE}" ],
        [ "mx", "+52", "Mexico", "\u{1F1F2}\u{1F1FD}" ],
        [ "ma", "+212", "Morocco", "\u{1F1F2}\u{1F1E6}" ],
        [ "mm", "+95", "Myanmar", "\u{1F1F2}\u{1F1F2}" ],
        [ "np", "+977", "Nepal", "\u{1F1F3}\u{1F1F5}" ],
        [ "nl", "+31", "Netherlands", "\u{1F1F3}\u{1F1F1}" ],
        [ "nz", "+64", "New Zealand", "\u{1F1F3}\u{1F1FF}" ],
        [ "ng", "+234", "Nigeria", "\u{1F1F3}\u{1F1EC}" ],
        [ "no", "+47", "Norway", "\u{1F1F3}\u{1F1F4}" ],
        [ "om", "+968", "Oman", "\u{1F1F4}\u{1F1F2}" ],
        [ "pk", "+92", "Pakistan", "\u{1F1F5}\u{1F1F0}" ],
        [ "pa", "+507", "Panama", "\u{1F1F5}\u{1F1E6}" ],
        [ "py", "+595", "Paraguay", "\u{1F1F5}\u{1F1FE}" ],
        [ "pe", "+51", "Peru", "\u{1F1F5}\u{1F1EA}" ],
        [ "ph", "+63", "Philippines", "\u{1F1F5}\u{1F1ED}" ],
        [ "pl", "+48", "Poland", "\u{1F1F5}\u{1F1F1}" ],
        [ "pt", "+351", "Portugal", "\u{1F1F5}\u{1F1F9}" ],
        [ "pr", "+1", "Puerto Rico", "\u{1F1F5}\u{1F1F7}" ],
        [ "qa", "+974", "Qatar", "\u{1F1F6}\u{1F1E6}" ],
        [ "ro", "+40", "Romania", "\u{1F1F7}\u{1F1F4}" ],
        [ "ru", "+7", "Russia", "\u{1F1F7}\u{1F1FA}" ],
        [ "sa", "+966", "Saudi Arabia", "\u{1F1F8}\u{1F1E6}" ],
        [ "sn", "+221", "Senegal", "\u{1F1F8}\u{1F1F3}" ],
        [ "rs", "+381", "Serbia", "\u{1F1F7}\u{1F1F8}" ],
        [ "sg", "+65", "Singapore", "\u{1F1F8}\u{1F1EC}" ],
        [ "sk", "+421", "Slovakia", "\u{1F1F8}\u{1F1F0}" ],
        [ "si", "+386", "Slovenia", "\u{1F1F8}\u{1F1EE}" ],
        [ "za", "+27", "South Africa", "\u{1F1FF}\u{1F1E6}" ],
        [ "kr", "+82", "South Korea", "\u{1F1F0}\u{1F1F7}" ],
        [ "es", "+34", "Spain", "\u{1F1EA}\u{1F1F8}" ],
        [ "lk", "+94", "Sri Lanka", "\u{1F1F1}\u{1F1F0}" ],
        [ "se", "+46", "Sweden", "\u{1F1F8}\u{1F1EA}" ],
        [ "ch", "+41", "Switzerland", "\u{1F1E8}\u{1F1ED}" ],
        [ "tw", "+886", "Taiwan", "\u{1F1F9}\u{1F1FC}" ],
        [ "th", "+66", "Thailand", "\u{1F1F9}\u{1F1ED}" ],
        [ "tn", "+216", "Tunisia", "\u{1F1F9}\u{1F1F3}" ],
        [ "tr", "+90", "Turkey", "\u{1F1F9}\u{1F1F7}" ],
        [ "ua", "+380", "Ukraine", "\u{1F1FA}\u{1F1E6}" ],
        [ "ae", "+971", "United Arab Emirates", "\u{1F1E6}\u{1F1EA}" ],
        [ "gb", "+44", "United Kingdom", "\u{1F1EC}\u{1F1E7}" ],
        [ "us", "+1", "United States", "\u{1F1FA}\u{1F1F8}" ],
        [ "uy", "+598", "Uruguay", "\u{1F1FA}\u{1F1FE}" ],
        [ "uz", "+998", "Uzbekistan", "\u{1F1FA}\u{1F1FF}" ],
        [ "ve", "+58", "Venezuela", "\u{1F1FB}\u{1F1EA}" ],
        [ "vn", "+84", "Vietnam", "\u{1F1FB}\u{1F1F3}" ],
        [ "ye", "+967", "Yemen", "\u{1F1FE}\u{1F1EA}" ],
        [ "zm", "+260", "Zambia", "\u{1F1FF}\u{1F1F2}" ],
        [ "zw", "+263", "Zimbabwe", "\u{1F1FF}\u{1F1FC}" ]      ].map { |id, code, name, flag| { id:, code:, name:, flag: }.freeze }.freeze

      AGENT_RULES = [
        "url: is where the form posts; params arrive under contact[...] with country_id as a COUNTRIES id ('us', 'fr').",
        "initial_values: pre-fills fields by key: first_name, last_name, country_id, phone_number, email, message.",
        "Pass loading: true while a submission is in flight; show_title: false hides the heading."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-contact-form" do
            register
          end
        end
        on :file do
          controller :"community--manifest-contact-form" do
            target :file
            action :changed, on: :change
          end
        end
        on :attach do
          controller :"community--manifest-contact-form" do
            target :attach
            action :pick, on: :click
          end
        end
        on :chip do
          controller :"community--manifest-contact-form" do
            target :chip
          end
        end
        on :chip_name do
          controller :"community--manifest-contact-form" do
            target :name
          end
        end
        on :remove do
          controller :"community--manifest-contact-form" do
            action :remove, on: :click
          end
        end
      end

      option :title, :string, doc: "The heading at the top of the card."
      option :subtitle, :string, doc: "Muted copy under the title."
      option :submit_label, :string, default: "Submit", doc: "The submit button's text."
      option :initial_values, ActiveModel::Type::Value.new, default: {},
                              doc: "Pre-filled values: first_name, last_name, country_id, phone_number, email, message."
      option :url, :string, doc: "Where the form posts (multipart, params under contact[...])."
      option :show_title, :boolean, default: true, doc: "Whether the title and subtitle render."
      option :loading, :boolean, default: false, doc: "Disables the submit button and shows Sending..."

      part "manifest-contact-form", "The card around the heading and the form"
      part "manifest-contact-form-header", "The title and subtitle"
      part "manifest-contact-form-phone", "The country-code picker beside the phone number"
      part "manifest-contact-form-actions", "The attach button or file chip, and the submit button"
      part "manifest-contact-form-chip", "The chosen file's name with its remove button"

      private

      def values = @values ||= initial_values.to_h.transform_keys { _1.to_s.underscore.to_sym }
      def value(key) = values[key].presence
      def header? = show_title && (title.present? || subtitle.present?)
      def instance = @instance ||= poetry_instance_id("manifest-contact-form")
      def country_id = COUNTRIES.any? { _1[:id] == value(:country_id).to_s } ? value(:country_id).to_s : "us"
    end
  end
end
