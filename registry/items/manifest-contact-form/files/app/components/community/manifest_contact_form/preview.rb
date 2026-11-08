# frozen_string_literal: true

module Community
  module ManifestContactForm
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(title: "Get in Touch", subtitle: "We'd love to hear from you. Fill out the form below.",
                         submit_label: "Send Message")
      end

      def prefilled
        render_component(title: "Start a project", submit_label: "Send",
                         initial_values: { first_name: "Ada", last_name: "Lovelace", country_id: "gb",
                                           email: "ada@example.com" })
      end

      def loading
        render_component(show_title: false, loading: true)
      end
    end
  end
end
