# frozen_string_literal: true

module Community
  module SupabaseRealtimeMonacoNextjs
    # A collaborative code editor: everyone holding a grant for one record's
    # document edits it at once and sees each other's carets and selections,
    # each in that person's colour. The server renders the document's text
    # with its line numbers; the browser mounts the original's editor over
    # it as a client island (supabase-realtime-monaco-react), with syntax
    # highlighting, and syncs every keystroke through yrby, which saves each
    # update in the host's database before it is acknowledged.
    #
    # record: and field: name the document (the record's model declares
    # it with has_collaborative_document). Without them, or in a host
    # without yrby, it is a plain local editor of value: and opens no
    # connection.
    #
    # Adapted from Supabase UI's realtime-monaco-nextjs (Apache-2.0,
    # Copyright 2024 Supabase), https://github.com/supabase/supabase. The
    # original syncs over Supabase Realtime; the port syncs through yrby.
    #
    # @example A shared snippet, on a page where the user may edit it
    #   <%= supabase_realtime_monaco_nextjs(record: @snippet, field: :body, language: "sql",
    #         user: { name: current_user.name }, expires_in: 10.minutes, refresh: grant_snippet_path(@snippet)) %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_monaco_nextjs

      THEMES = %i[auto light dark].freeze
      LENGTH = /\A\d+(\.\d+)?(px|rem|em|vh|svh|dvh|%)\z/
      # The island's module, from the item this one builds on.
      ISLAND = "community/islands/supabase_realtime_monaco_react"
      # The document's Y.Text, named as the original names it.
      TEXT = "monaco"

      AGENT_RULES = [
        "record: and field: grant write access to the record's document: render it only on pages where the user may edit the record.",
        "Seed a new document from Ruby (record.collaborative_document(:body).edit { |doc| doc.get_text(\"monaco\").push(text) }), " \
        "never from the browser: two clients seeding one empty document double its text.",
        "Without record: and field:, or without yrby in the host, it is a local editor of value:; name: makes it a form field."
      ].freeze

      option :record, ActiveModel::Type::Value.new, doc: "The record whose document this is; its model declares has_collaborative_document."
      option :field, :string, doc: "The record's collaborative document, as has_collaborative_document names it (:body)."
      option :expires_in, ActiveModel::Type::Value.new, doc: "How long the grant lasts (10.minutes); yrby's default is a month."
      option :refresh, :string, doc: "A same-origin URL answering { grant: } for this document, fetched when a grant is rejected."
      option :user, ActiveModel::Type::Value.new, default: {}.freeze,
                                                  doc: "This person's caret: { name:, color: }, the colour as hsl(h, s%, l%); random when blank."
      option :value, :string, default: "", doc: "The text of a local editor, with no document."
      option :language, :string, default: "plaintext", doc: "The editor's language id (plaintext, sql, ruby, javascript, ...)."
      option :height, ActiveModel::Type::Value.new, default: 550, doc: "The editor's height: pixels as a number, or a CSS length."
      option :theme, :symbol, default: :auto, doc: "auto follows the page's scheme; light and dark keep the editor so."
      option :name, :string, doc: "A form field name: the editor writes its text to a hidden input of that name."
      option :label, :string, doc: "The editor's accessible name; \"Code editor\" when blank."

      validates :theme, inclusion: { in: THEMES }

      part "supabase-realtime-monaco-nextjs", "The root, at the given height | states: data-language, data-collaborative"
      part "supabase-realtime-monaco-nextjs-shell", "The server's text with its line numbers, until the editor is up"
      part "supabase-realtime-monaco-nextjs-gutter", "The shell's line numbers"
      part "supabase-realtime-monaco-nextjs-code", "The shell's text"

      private

      def root_attributes
        super("data-language" => language, "data-collaborative" => (document ? "" : nil), "style" => "height: #{height_css}")
      end

      # The record's document, when a record and field are given and the
      # host has yrby; nil otherwise, and then nothing of yrby is touched.
      def document
        return @document if defined?(@document)

        @document = (record.collaborative_document(field) if field.present? && record.respond_to?(:collaborative_document))
      end

      # The text the server has: the document's, rebuilt from its rows, or value:.
      def text
        @text ||= document ? document.y_doc.read_text(TEXT).to_s : value.to_s
      end

      def island_props
        {
          value: text, language:, theme: theme.to_s, label: editor_label,
          user: user.to_h.slice(:name, :color, "name", "color").presence,
          document: (document && { grant: document.grant(expires_in:), name: field.to_s, channel: document.channel, refresh: }.compact)
        }.compact
      end

      def editor_label = label.presence || t("community.supabase_realtime_monaco_nextjs.label", default: "Code editor")

      def height_css
        return "#{height.to_i}px" if height.is_a?(Numeric) || height.to_s.match?(/\A\d+\z/)

        height.to_s.match?(LENGTH) ? height.to_s : "550px"
      end

      def shell_class = class_names(css(:shell), "dark" => theme == :dark)

      def line_numbers = (1..[ text.count("\n") + 1, 1 ].max).to_a.join("\n")
    end
  end
end
