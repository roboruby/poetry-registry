# frozen_string_literal: true

module Community
  module AssistantUiElementsWebPreview
    # Chrome around a preview: a reload button, the origin in a URL pill and
    # an open-in-new-tab button, over the content the host passes as the
    # block. It renders the block as given and enforces no isolation of its
    # own, so the caller passes an already-sandboxed frame.
    #
    # loading: true hides the content and shimmers "Loading preview". The
    # reload form's submit flips that at once in a small controller; the
    # host's reply (a replace by the root's id with loading: false) is the
    # truth. reload_url: absent leaves a reload button that does nothing, as
    # the original does without onReload; external_url: goes through
    # safe_href.
    #
    # Adapted from @assistant-ui/elements-web-preview (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces and assistant-ui-elements-href.
    #
    # @example
    #   <%= assistant_ui_elements_web_preview(origin: "https://preview.example.dev", loading: false, reload_url: reload_path, external_url: "https://example.com", id: "preview_1") do %>
    #     <iframe sandbox="" title="Preview" src="..."></iframe>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_web_preview

      CONTROLLER = :"community--assistant-ui-elements-web-preview"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      HREF = Community::AssistantUiElementsHrefHelper

      AGENT_RULES = [
        "The block is the preview frame; pass one already sandboxed. The component enforces no isolation.",
        "reload_url: is a POST target; the host replies with the root (by its id) and loading: false. external_url: is opened in a new tab through safe_href."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :submitted, on: "submit"
            action :settled, on: "turbo:submit-end"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
      end

      option :origin, :string, required: true, doc: "The address shown in the URL pill."
      option :loading, :boolean, default: false, doc: "true hides the content and shimmers a loading label."
      option :reload_url, :string, doc: "POST target of the reload button; without it the button does nothing."
      option :external_url, :string, doc: "Where the open button goes, in a new tab; without it the button does nothing."

      part "assistant-ui-elements-web-preview", "The card",
           states: { "data-loading" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-web-preview-bar", "The row of reload, URL pill and open buttons"
      part "assistant-ui-elements-web-preview-reload", "The reload button"
      part "assistant-ui-elements-web-preview-url", "The URL pill"
      part "assistant-ui-elements-web-preview-external", "The open-in-new-tab link or button"
      part "assistant-ui-elements-web-preview-body", "The area under the bar"
      part "assistant-ui-elements-web-preview-content", "The host's frame; aria-hidden while loading"
      part "assistant-ui-elements-web-preview-loading", "The loading overlay, shown while loading"

      def root_attributes
        super("data-loading" => loading ? "true" : "false")
      end

      # @api private
      def before_render
        content
      end

      private

      def external_href = HREF.safe_href(external_url)

      def reload_attributes
        element_attributes(:reload, { "aria-label" => "Reload the preview", "class" => css(:button) })
      end

      def external_attributes
        attrs = { "aria-label" => "Open the preview in a new tab", "class" => css(:button) }
        if external_href
          attrs.merge!("href" => external_href, "target" => "_blank", "rel" => "noopener noreferrer")
        else
          attrs["type"] = "button"
        end
        element_attributes(:external, attrs)
      end
    end
  end
end
