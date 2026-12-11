# frozen_string_literal: true

module Community
  module AstryxComponentTokenizer
    class Preview < Poetry::Core::Preview::Base
      TAGS = %w[Design Engineering Marketing Product Research Sales].map { |name| { id: name.downcase, label: name } }.freeze
      PEOPLE = [ "Alice Johnson", "Bob Smith", "Charlie Brown", "Diana Prince", "Eve Williams", "Frank Miller" ]
               .map { |name| { id: name.split.first.downcase, label: name } }.freeze

      def default
        render_component(id: "preview-tags", name: "tags", label: "Tags", placeholder: "Search...", items: TAGS,
                         value: %w[design engineering])
      end

      def clear_all
        render_component(id: "preview-members", name: "members", label: "Team Members", placeholder: "Search people...",
                         items: PEOPLE, value: %w[alice bob], clear: true, start_icon: :search)
      end

      def max_entries
        render_component(id: "preview-skills", name: "skills", label: "Top Skills", items: TAGS, value: %w[design],
                         max_entries: 3, max_menu_items: 4, min_query_length: 2, description: "Choose up to 3 skills")
      end

      def creatable
        render_component(id: "preview-labels", name: "labels", label: "Labels", items: TAGS, create: true,
                         entries_on_focus: true, placeholder: "Search or type a new label...")
      end

      def overflow
        render_component(id: "preview-overflow", name: "people", label: "Inline Overflow", items: PEOPLE,
                         value: PEOPLE.map { it[:id] }, token_overflow: :unfocused_inline)
      end

      def error
        render_component(id: "preview-reviewers", label: "Reviewers", items: PEOPLE, status: :error, required: true,
                         status_message: "At least one reviewer is required", loading: true)
      end

      def disabled
        render_component(id: "preview-locked", name: "locked", label: "Disabled", items: PEOPLE, value: %w[alice charlie],
                         disabled: true, disabled_message: "You need the Editor role to change this")
      end
    end
  end
end
