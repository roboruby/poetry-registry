# frozen_string_literal: true

module Community
  module SupabaseRealtimeMonacoNextjs
    # A collaborative code editor: everyone on the same channel edits one
    # document and sees each other's carets and selections in that person's
    # colour, live over Supabase Realtime. The server renders the document
    # the host has (value:) with its line numbers; the browser edits it in a
    # monospaced textarea and syncs it.
    #
    # The original mounts Monaco and binds it to a Yjs document through
    # y-supabase. This port ships neither: the browser speaks Realtime's
    # websocket directly (the Phoenix protocol, as the realtime cursor port
    # does) and broadcasts the whole document after each edit, the newest
    # edit winning (a Lamport clock), with carets and selections as presence
    # (awareness). Without url: and publishable_key: it opens no connection
    # and is a plain local editor. Persistence is the host's: with save_url:
    # the editor is a form and each pause in typing PATCHes the text there.
    #
    # Adapted from Supabase UI's realtime-monaco-nextjs (Apache-2.0,
    # Copyright Supabase), https://github.com/supabase/supabase.
    #
    # @example A shared snippet
    #   <%= supabase_realtime_monaco_nextjs(channel: "snippet-#{@snippet.id}", value: @snippet.body,
    #         language: "ruby", save_url: snippet_path(@snippet),
    #         url: ENV["SUPABASE_URL"], publishable_key: ENV["SUPABASE_PUBLISHABLE_KEY"]) %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_monaco_nextjs

      THEMES = %i[auto dark].freeze
      LENGTH = /\A\d+(\.\d+)?(px|rem|em|vh|svh|dvh|%)\z/

      AGENT_RULES = [
        "value: is the document the host has stored; save_url: is the host route that receives it (PATCH, param named by name:).",
        "channel: names the Realtime channel everyone editing the document joins.",
        "url: and publishable_key: are the Supabase project URL and its publishable (anon) key; without both no connection opens."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--supabase-realtime-monaco-nextjs" do
            register
            value :channel
            value :url, if: -> { url.present? }
            value :publishable_key, if: -> { publishable_key.present? }
            value :awareness
          end
        end
        on :input do
          controller :"community--supabase-realtime-monaco-nextjs" do
            target :input
            action :edited, on: :input
            action :keydown, on: :keydown
            action :scrolled, on: :scroll
          end
        end
        on :numbers do
          controller(:"community--supabase-realtime-monaco-nextjs") { target :numbers }
        end
        on :layer do
          controller(:"community--supabase-realtime-monaco-nextjs") { target :layer }
        end
        on :template do
          controller(:"community--supabase-realtime-monaco-nextjs") { target :template }
        end
      end

      option :channel, :string, required: true, doc: "The Realtime channel everyone editing this document joins."
      option :value, :string, default: "", doc: "The document as the host has it, rendered on the server."
      option :language, :string, default: "javascript", doc: "The document's language, set as data-language on the root."
      option :height, ActiveModel::Type::Value.new, default: 550, doc: "The editor's height: pixels as a number, or a CSS length."
      option :theme, :symbol, default: :auto, doc: "auto follows the page's scheme; dark keeps the editor dark on a light page."
      option :awareness, :boolean, default: true, doc: "Shares your caret and selection and shows everyone else's."
      option :save_url, :string, doc: "The host route the text is PATCHed to after each pause in typing; makes the editor a form."
      option :name, :string, default: "content", doc: "The parameter the text is sent as, with save_url:."
      option :url, :string, doc: "The Supabase project URL, https://<project>.supabase.co."
      option :publishable_key, :string, doc: "The project's publishable (anon) key."

      validates :theme, inclusion: { in: THEMES }

      part "supabase-realtime-monaco-nextjs", "The root; the controller rides here | states: data-language"
      part "supabase-realtime-monaco-nextjs-body", "The gutter and the editing surface"
      part "supabase-realtime-monaco-nextjs-gutter", "The line numbers"
      part "supabase-realtime-monaco-nextjs-input", "The textarea that holds the document"
      part "supabase-realtime-monaco-nextjs-layer", "The aria-hidden layer the remote carets and selections draw in"
      part "supabase-realtime-monaco-nextjs-caret", "One remote caret | states: data-client-id"
      part "supabase-realtime-monaco-nextjs-selection", "One line of a remote selection"

      private

      def root_attributes = super("data-language" => language, "style" => "height: #{height_css}")

      def height_css
        return "#{height.to_i}px" if height.is_a?(Numeric) || height.to_s.match?(/\A\d+\z/)

        height.to_s.match?(LENGTH) ? height.to_s : "550px"
      end

      def frame_class = class_names(css(:frame), "dark" => theme == :dark)

      def line_numbers = (1..[ value.to_s.count("\n") + 1, 1 ].max).to_a.join("\n")

      def input_attributes
        element_attributes(:input, {
          "name" => (name if save_url.present?), "aria-label" => t("community.supabase_realtime_monaco_nextjs.label", default: "Code editor"),
          "spellcheck" => "false", "autocapitalize" => "off", "autocomplete" => "off", "wrap" => "off"
        }.compact)
      end
    end
  end
end
