# frozen_string_literal: true

module Community
  module EditorIsland
    # A rich text editor as a Poetry island: the server renders the shell
    # (a toolbar and the current HTML), and poetry_island mounts the
    # bundled editor module in its place when the island connects. The
    # editor writes its HTML into the hidden input name: renders inside the
    # island on every change, so the form submits what the editor holds,
    # and a morph refresh keeps the editor and what was typed.
    #
    # Adapted from Tiptap's React editor (MIT, Copyright (c) 2025, Tiptap
    # GmbH), https://github.com/ueberdosis/tiptap; the module bundles React
    # (MIT, Meta Platforms, Inc.) and ProseMirror (MIT, Marijn Haverbeke).
    #
    # @example An editor over a post's body
    #   <%= form_with(model: @post) do |form| %>
    #     <%= community_editor_island(name: "post[body]", value: @post.body) %>
    #     <%= form.submit %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :community_editor_island

      # The importmap specifier of the bundled editor module, pinned by
      # poetry:add as community/*.
      MODULE = "community/islands/editor"

      AGENT_RULES = [
        "name: is the form field the editor fills; value: is its current HTML, rendered sanitized in the shell.",
        "The item needs the poetry-island gem: poetry:install registers the island controller it mounts with."
      ].freeze

      option :name, :string, required: true, doc: "The form field name the editor's HTML submits under."
      option :value, :string, doc: "The current HTML, shown in the shell and loaded into the editor."

      part "editor-island", "The root around the island"
      part "editor-island-toolbar", "The shell's toolbar, a still copy of the editor's"
      part "editor-island-content", "The shell's content, the current HTML until the editor mounts"

      private

      # The island, a flow one: the editor takes the shell's place.
      def island
        Poetry::Island::Island::Component.new(import: MODULE, mode: :flow, name: name, value: value,
                                              class: css(:island))
      end
    end
  end
end
