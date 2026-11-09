# frozen_string_literal: true

module Community
  module AssistantUiElementsThreadList
    # A compact list of conversation threads under a "Today" heading. The
    # active row is highlighted, an unread row carries a dot until it is
    # active, and each row can show rename and delete buttons. Selecting,
    # renaming and deleting are forms: select_url: receives POST with the
    # row's thread_id and index (the row shows as active at once, before the
    # server answers), rename_url: receives GET (it opens the host's rename
    # form) and delete_url: receives DELETE. A url that is absent leaves
    # that control out, as the original does without its callback.
    #
    # Adapted from @assistant-ui/elements-thread-list (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the field and mono classes.
    #
    # @example
    #   <%= assistant_ui_elements_thread_list(threads: threads, active_index: 0, select_url: select_threads_path,
    #         rename_url: rename_threads_path, delete_url: threads_destroy_path, id: "threads") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_thread_list

      CONTROLLER = :"community--assistant-ui-elements-thread-list"
      SLOT = "assistant-ui-elements-thread-list"

      AGENT_RULES = [
        "threads: is [{id:, title:, time:, unread:}]; active_index: is the highlighted row's index (default 0).",
        "select_url: receives POST thread_id and index; rename_url: receives GET thread_id and index; " \
        "delete_url: receives DELETE thread_id and index. An absent url leaves its control out.",
        "Answer a select with a Turbo Stream replacing the list by its id: with the new active_index."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :submitted, on: "submit"
            action :finished, on: "turbo:submit-end"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :threads, ActiveModel::Type::Value.new, required: true, doc: "[{id:, title:, time:, unread:}]."
      option :active_index, :integer, default: 0, doc: "The index of the highlighted row."
      option :select_url, :string, doc: "Where selecting a row posts thread_id and index."
      option :rename_url, :string, doc: "Where the rename button sends thread_id and index (GET)."
      option :delete_url, :string, doc: "Where the delete button sends thread_id and index (DELETE)."

      part SLOT, "The list"
      part "#{SLOT}-heading", "The Today heading"
      part "#{SLOT}-row", "One thread's row", states: { "data-active" => { condition: "always", values: %w[true false] } }
      part "#{SLOT}-select", "The row's content (a button when select_url: is given)"
      part "#{SLOT}-title", "The thread title"
      part "#{SLOT}-meta", "The time and unread dot"
      part "#{SLOT}-unread", "The unread dot"
      part "#{SLOT}-actions", "The rename and delete buttons"
      part "#{SLOT}-rename", "The rename button"
      part "#{SLOT}-delete", "The delete button"

      private

      def select? = select_url.present?
      def rename? = rename_url.present?
      def delete? = delete_url.present?
      def actions? = rename? || delete?
      def two_actions? = rename? && delete?

      def active?(index) = index == active_index.to_i

      def row_class
        css(:row) + (select? ? " #{css(:row_selectable)}" : "")
      end

      def content_class
        extra =
          if !actions? then nil
          elsif select? then two_actions? ? css(:pad_hover_two) : css(:pad_hover_one)
          else two_actions? ? "pe-14" : "pe-9"
          end
        [ css(:content), extra ].compact.join(" ")
      end

      def meta_class
        [ css(:meta), (css(:meta_hide) if actions? && select?) ].compact.join(" ")
      end

      def actions_class
        [ css(:actions), (css(:actions_reveal) if select?) ].compact.join(" ")
      end

      def target_data(name, **more)
        { "#{CONTROLLER.to_s.tr("-", "_")}_target": name }.merge(more)
      end

      def slot(suffix) = "#{SLOT}-#{suffix}"

      def hidden_fields(thread, index)
        safe_join([ hidden_field_tag(:thread_id, thread[:id], id: nil), hidden_field_tag(:index, index, id: nil) ])
      end

      def icon(name)
        render(Poetry::Ui::Icon::Component.new(name: name, class: css(:icon), "aria-hidden": "true"))
      end
    end
  end
end
