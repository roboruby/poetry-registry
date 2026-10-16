# frozen_string_literal: true

module Community
  module EditorIsland
    # A rich text editor that runs as a client island: the server renders a
    # shell holding the content, and the island controller imports the
    # bundled editor module and mounts it beside the shell, which then
    # hides. The editor writes its HTML into the hidden input named by
    # input: on every change, so the form submits what the editor holds.
    #
    # Adapted from Tiptap's React editor (MIT, Copyright (c) 2025, Tiptap
    # GmbH), https://github.com/ueberdosis/tiptap; the module bundles React
    # (MIT, Meta Platforms, Inc.) and ProseMirror (MIT, Marijn Haverbeke).
    #
    # @example An editor over a post's body
    #   <%= form.hidden_field :body, id: "post_body" %>
    #   <%= community_editor_island(input: "post_body") do %>
    #     <%= sanitize(post.body) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :community_editor_island

      # The importmap specifier of the bundled editor module.
      MODULE = "community/islands/editor"

      AGENT_RULES = [
        "input: names a hidden input in the same form; the editor writes its HTML there on every change.",
        "The block is the server-rendered content the island takes over; render the same HTML the input holds."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--island" do
            register
            value :src, MODULE
            value :flow, true
          end
        end
        on :shell do
          controller :"community--island" do
            target :shell
          end
        end
      end

      option :input, :string, required: true, doc: "The id of the hidden input the editor's HTML lands in."

      part "editor-island", "The island root: the shell, then the mounted editor"
      part "editor-island-shell", "The server-rendered editor the island takes over"

      private

      # The props the module mounts with.
      def props = { input: input }

      # The props as a JSON script's content: no <, > or & survives, so a
      # closing script tag inside a value cannot end the script early.
      def props_json = ERB::Util.json_escape(props.to_json).html_safe
    end
  end
end
