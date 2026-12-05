# frozen_string_literal: true

module Community
  module AssistantUiSources
    # A source part of an assistant message, drawn as a chip. A URL source
    # is a link chip with the domain's first letter and its title (the
    # domain when it has none), opening in a new tab; a URL that is not safe
    # to follow renders the same chip as a plain span. No favicon is fetched
    # unless the host passes favicon_url:, since every lookup tells the icon
    # service which domain was cited. With one, a favicon that fails to load
    # (or has already failed before the controller connects) is replaced by
    # the letter. A document source is a secondary badge with a file icon
    # and its title.
    #
    # The part is a hash, symbol or string keys:
    #   { id:, type: "source", source_type: "url" | "document", url:, title: }
    # With an id: the root is "part_<id>" with data-status.
    #
    # Adapted from assistant-ui's sources (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The sources under an answer
    #   <% message[:parts].select { _1[:type] == "source" }.each do |part| %>
    #     <%= assistant_ui_sources(part: part) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_sources

      VARIANTS = %i[outline secondary muted ghost info warning success destructive].freeze
      SIZES = %i[sm default lg].freeze
      # DuckDuckGo's icon service, for a host that wants favicons. Not the
      # default: each lookup sends the cited domain there.
      DUCKDUCKGO_FAVICON_URL = "https://icons.duckduckgo.com/ip3/%{domain}.ico"

      AGENT_RULES = [
        "part: is a source part hash {id:, type: \"source\", source_type: \"url\" | \"document\", url:, title:}, symbol or " \
        "string keys; a url source needs url:, and its href passes through safe_href (an unsafe url renders a span, no link).",
        "No favicon is fetched by default: the icon is the domain's first letter. favicon_url: opts in, a format string with " \
        "%{domain} (DUCKDUCKGO_FAVICON_URL is one) or a lambda taking the domain; a failed favicon is replaced by the letter. " \
        "Host attributes (target:, rel:, data-*) land on a url source's link."
      ].freeze

      use_stimulus do
        on :root, if: :favicon? do
          controller(:"community--assistant-ui-sources") { register }
        end
        on :icon do
          controller :"community--assistant-ui-sources" do
            target :icon
            action :failed, on: :error
          end
        end
        on :fallback_template do
          controller(:"community--assistant-ui-sources") { target :fallback }
        end
      end

      option :part, ActiveModel::Type::Value.new, required: true, doc: "The source part, a hash with symbol or string keys."
      style :variant, default: :outline, variants: VARIANTS,
                      doc: "A url chip's look: outline, secondary, muted, ghost, info, warning, success or destructive."
      style :size, default: :default, variants: SIZES, doc: "A url chip's padding: sm, default or lg (lg also sets text-sm)."
      option :favicon_url, ActiveModel::Type::Value.new, default: nil,
                           doc: "The favicon address: a string with %{domain}, or a lambda taking the domain. Without it nothing is fetched."

      part "assistant-ui-sources", "A url source's link (a span when the url is unsafe), or the content span inside a document badge",
           states: { "data-source-type" => { condition: "the part's source_type", values: %w[url document] } }
      part "assistant-ui-sources-icon", "The site's favicon, when favicon_url: is passed"
      part "assistant-ui-sources-icon-fallback", "The domain's first letter, shown when there is no favicon"
      part "assistant-ui-sources-title", "The title, truncated"
      part "assistant-ui-sources-document-icon", "A document source's file icon"

      def call
        if url_source?
          element_tag(href ? :a : :span, **url_root_attributes) { safe_join([ icon, title_span(display_title) ]) }
        elsif document_source?
          document_badge
        end
      end

      # The site's domain, without www., or nil.
      def domain = @domain ||= Community::AssistantUiElementsHrefHelper.host_of(url)

      # The favicon address for the domain, or nil without a domain or an
      # address to ask.
      def favicon_src
        return if domain.nil? || favicon_url.blank?

        favicon_url.respond_to?(:call) ? favicon_url.call(domain).to_s : favicon_url.to_s.gsub("%{domain}") { ERB::Util.url_encode(domain) }
      end

      def favicon? = url_source? && favicon_src.present?

      private

      def source = @source ||= part.to_h.with_indifferent_access

      def url = source[:url].presence&.to_s

      def url_source? = source[:source_type].to_s == "url" && url.present?

      def document_source? = source[:source_type].to_s == "document"

      def href = Community::AssistantUiElementsHrefHelper.safe_href(url)

      def display_title = source[:title].presence&.to_s || domain || url

      def status = source[:status].presence&.to_s || "complete"

      def part_id = source[:id].presence && "part_#{source[:id]}"

      def url_root_attributes
        attrs = { "data-source-type" => "url", "data-status" => status }
        attrs["id"] = part_id if part_id
        if href
          attrs.merge!("href" => href, "target" => "_blank", "rel" => "noopener noreferrer", "class" => css(:link))
          attrs["class"] = class_names(attrs["class"], css(:"#{variant}_hover"))
        else
          attrs["class"] = css(:static)
        end
        root_attributes(attrs).tap { |merged| merged["class"] = class_names(merged["class"], attrs["class"]) }
      end

      def icon
        return letter unless favicon?

        safe_join([
          element_tag(:img, **element_attributes(:icon, { "src" => favicon_src, "alt" => "" })),
          element_tag(:template, **element_attributes(nil, { "data-slot" => nil }, stimulus: :fallback_template)) { letter }
        ])
      end

      def letter = element_tag(:span, domain&.first&.upcase || "?", **element_attributes(:icon_fallback, { "aria-hidden" => "true" }))

      def title_span(text) = element_tag(:span, text, **element_attributes(:title))

      def document_badge
        options = { variant: :secondary, class: "assistant-ui-badge #{css(:document_badge)}",
                    data: { "status" => status, "source-type" => "document" } }
        options[:id] = part_id if part_id
        render(Poetry::Ui::Badge::Component.new(**options)) do
          element_tag(:span, **element_attributes(nil, { "data-slot" => root_slot, "data-source-type" => "document",
                                                         "class" => css(:document) })) do
            safe_join([
              element_tag(:span, **element_attributes(:document_icon)) do
                render(Poetry::Ui::Icon::Component.new(name: :"file-text", class: css(:document_svg)))
              end,
              title_span(source[:title].to_s)
            ])
          end
        end
      end
    end
  end
end
