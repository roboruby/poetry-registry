# frozen_string_literal: true

module Community
  module AssistantUiElementsDocumentReference
    # A document card for a reply's citations: a file tile, the title and
    # "N pages · M cited", then one row per anchor, a page number over the
    # quoted passage. An anchor is {page:, quote:}. One anchor is current
    # (aria-current, data-current) and takes the highlight: the first on
    # active_page:, or the one the reader clicked when several cite that
    # page. Every anchor on the page still carries data-on-page.
    #
    # With jump_url: the anchors sit in one GET form and each is a submit
    # button (name page, value N) the host answers by showing that page. The
    # controller makes the clicked anchor the current one before the form
    # submits, writes its index into the form's anchor field and dispatches
    # community--assistant-ui-elements-document-reference:jump with {page,
    # anchor}. The host passes that index back as active_anchor: and the
    # clicked anchor stays current while it is on the active page. Without
    # jump_url: the anchors are plain rows.
    #
    # Adapted from @assistant-ui/elements-document-reference (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_document_reference(title: "MSA.pdf", pages: 42, anchors: anchors, active_page: 17, jump_url: jump_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_document_reference

      SLOT = "assistant-ui-elements-document-reference"
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "anchors: is [{page:, quote:}]; several may cite one page, and one is current and highlighted: the first on active_page:, " \
        "or the one at active_anchor: (its index) when that anchor is on the active page.",
        "jump_url: makes each anchor a submit button (GET, as page, with the clicked anchor's index as anchor); pass params[:anchor] back " \
        "as active_anchor:. Leave jump_url: off for a read-only card."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-document-reference" do
            register if: :jump?
            action :jump, on: :click, if: :jump?
          end
        end
      end

      option :title, :string, doc: "The document's file name."
      option :pages, :integer, default: 0, doc: "How many pages the document has."
      option :anchors, ActiveModel::Type::Value.new, default: [], doc: "The cited passages: [{page:, quote:}]."
      option :active_page, :integer, doc: "The page being shown; its first anchor is the current one."
      option :active_anchor, :integer, doc: "The index of the anchor the reader clicked (the form's anchor); current while it is on the active page."
      option :jump_url, :string, doc: "Where an anchor submits (GET, as page and anchor). Absent: the anchors are plain rows."

      part "assistant-ui-elements-document-reference", "The card"
      part "assistant-ui-elements-document-reference-icon", "The file tile"
      part "assistant-ui-elements-document-reference-title", "The file name"
      part "assistant-ui-elements-document-reference-meta", "The page and citation counts"
      part "assistant-ui-elements-document-reference-anchor", "One cited passage",
           states: { "data-current" => "true on the one current anchor, which is highlighted",
                     "data-on-page" => "true on the active page's anchors" }
      part "assistant-ui-elements-document-reference-page", "The anchor's page number"
      part "assistant-ui-elements-document-reference-quote", "The quoted passage"

      private

      def jump? = jump_url.present?

      def rows
        @rows ||= Array(anchors).map { |anchor| anchor.to_h.with_indifferent_access }
      end

      def on_page?(anchor) = !active_page.nil? && anchor[:page].to_i == active_page.to_i

      # The clicked anchor's index, while that anchor is on the active page.
      def picked_index
        return if active_anchor.nil? || active_anchor.negative?

        active_anchor if rows[active_anchor] && on_page?(rows[active_anchor])
      end

      def current_index = picked_index || rows.index { |anchor| on_page?(anchor) }

      def anchor_attributes(anchor, index)
        current = index == current_index
        attrs = { class: css(:anchor),
                  data: { slot: "#{SLOT}-anchor", page: anchor[:page], index: index, on_page: on_page?(anchor).to_s, current: current.to_s } }
        attrs[:"aria-current"] = "true" if current
        attrs.merge!(type: "submit", name: "page", value: anchor[:page]) if jump?
        attrs
      end
    end
  end
end
