# frozen_string_literal: true

module Community
  module AssistantUiElementsDocumentReference
    # A document card for a reply's citations: a file tile, the title and
    # "N pages · M cited", then one row per anchor, a page number over the
    # quoted passage. An anchor is {page:, quote:}. Every anchor on
    # active_page: is highlighted (data-on-page), but only the first carries
    # aria-current, since several anchors can cite one page.
    #
    # With jump_url: the anchors sit in one GET form and each is a submit
    # button (name page, value N) the host answers by showing that page. The
    # controller moves the highlight to the clicked page before the form
    # submits and dispatches community--assistant-ui-elements-document-reference:jump
    # with {page}. Without it the anchors are plain rows.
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
        "anchors: is [{page:, quote:}]; several may cite one page, all are highlighted, only the first is aria-current.",
        "jump_url: makes each anchor a submit button (GET, as page); leave it off for a read-only card."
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
      option :active_page, :integer, doc: "The page being shown; its anchors are highlighted."
      option :jump_url, :string, doc: "Where an anchor submits (GET, as page). Absent: the anchors are plain rows."

      part "assistant-ui-elements-document-reference", "The card"
      part "assistant-ui-elements-document-reference-icon", "The file tile"
      part "assistant-ui-elements-document-reference-title", "The file name"
      part "assistant-ui-elements-document-reference-meta", "The page and citation counts"
      part "assistant-ui-elements-document-reference-anchor", "One cited passage",
           states: { "data-on-page" => "true on the active page's anchors" }
      part "assistant-ui-elements-document-reference-page", "The anchor's page number"
      part "assistant-ui-elements-document-reference-quote", "The quoted passage"

      private

      def jump? = jump_url.present?

      def rows
        @rows ||= Array(anchors).map { |anchor| anchor.to_h.with_indifferent_access }
      end

      def current_index = rows.index { |anchor| anchor[:page].to_i == active_page.to_i && !active_page.nil? }

      def anchor_attributes(anchor, index)
        on_page = !active_page.nil? && anchor[:page].to_i == active_page.to_i
        attrs = { class: css(:anchor), data: { slot: "#{SLOT}-anchor", page: anchor[:page], on_page: on_page.to_s } }
        attrs[:"aria-current"] = "true" if index == current_index
        attrs.merge!(type: "submit", name: "page", value: anchor[:page]) if jump?
        attrs
      end
    end
  end
end
