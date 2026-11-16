# frozen_string_literal: true

module Community
  module AssistantUiAssistantModal
    # A floating assistant: a round button fixed to the page's bottom
    # corner opens a chat window above it. The bot icon turns into a
    # chevron while the window is open. The window's header shows the
    # thread's title, a Threads toggle that lays the thread list over the
    # chat, and a New Thread link; its top corner is a handle that resizes
    # the window by dragging or with the arrow keys (Shift for bigger
    # steps), and Enter, Space or a double click resets it. The size is
    # remembered in localStorage under "aui-modal-size".
    #
    # The host owns the thread: the block is the chat, usually the
    # assistant-ui-thread block, and the threads are {id:, title:, status:,
    # updated_at:} hashes for assistant_ui_thread_list.
    #
    # Adapted from assistant-ui's assistant-modal (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A chat in the corner of every page
    #   <%= assistant_ui_assistant_modal(title: @thread&.title, threads: @threads.map(&:to_thread_hash),
    #         current_id: @thread&.id, new_url: new_thread_path, thread_url: "/threads/:id") do %>
    #     <%= render "blocks/assistant_ui_thread", state: :complete, chat_id: "modal-thread" %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_assistant_modal

      AGENT_RULES = [
        "The block is the chat itself, such as render \"blocks/assistant_ui_thread\"; the window gives it its whole body.",
        "threads: are assistant_ui_thread_list's {id:, title:, status:, updated_at:} hashes; thread_url:, rename_url:, " \
        "archive_url: and delete_url: are its templates with :id and pass straight through.",
        "new_url: is a link; title: is the current thread's title (New Chat when blank)."
      ].freeze

      requires_content "the chat, such as the assistant-ui-thread block"

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-assistant-modal" do
            register
          end
        end
      end

      option :title, :string, doc: "The current thread's title; New Chat when blank."
      option :threads, ActiveModel::Type::Value.new, default: [], doc: "The threads for the list, {id:, title:, status:, updated_at:} hashes."
      option :current_id, ActiveModel::Type::Value.new, doc: "The id of the thread on screen."
      option :new_url, :string, required: true, doc: "Where New Thread goes (a link)."
      option :thread_url, :string, required: true, doc: "A thread's page, a template with :id."
      option :rename_url, :string, doc: "The thread list's Rename target, a template with :id."
      option :archive_url, :string, doc: "The thread list's Archive target, a template with :id."
      option :delete_url, :string, doc: "The thread list's Delete target, a template with :id."
      option :open, :boolean, default: false, doc: "Server-renders the window open."

      part "assistant-ui-assistant-modal", "The root, holding the controller"
      part "assistant-ui-assistant-modal-trigger", "The fixed corner box round the round button",
           states: { "data-popup-open" => "on its inner trigger while the window is open" }
      part "assistant-ui-assistant-modal-content", "The window's body inside the popover panel"
      part "assistant-ui-assistant-modal-resize-handle", "The corner handle that resizes the window"
      part "assistant-ui-assistant-modal-header", "The title row"
      part "assistant-ui-assistant-modal-title", "The heading: the thread's title, or Threads while the list shows"
      part "assistant-ui-assistant-modal-threads", "Around the Threads toggle (aria-pressed while the list shows)"
      part "assistant-ui-assistant-modal-new", "Around the New Thread link"
      part "assistant-ui-assistant-modal-thread", "The chat's wrapper, inert while the list shows"
      part "assistant-ui-assistant-modal-thread-list", "The thread list laid over the chat"

      # Raises without the chat.
      # @api private
      def before_render
        ensure_content!
      end

      private

      def heading = title.presence || t("community.assistant_ui_assistant_modal.new_chat", default: "New Chat")

      def heading_id = @heading_id ||= poetry_instance_id("assistant-ui-assistant-modal-title")

      def trigger_label(opened)
        if opened then t("community.assistant_ui_assistant_modal.close", default: "Close Assistant")
        else t("community.assistant_ui_assistant_modal.open", default: "Open Assistant")
        end
      end

      def threads? = Array(threads).any? { |thread| thread.to_h.with_indifferent_access[:status].to_s != "archived" }

      def root_extra
        { "data-has-threads" => threads?.to_s, "data-title" => heading,
          "data-open-label" => trigger_label(false), "data-close-label" => trigger_label(true),
          "data-threads-label" => t("community.assistant_ui_assistant_modal.threads", default: "Threads") }
      end

      def popover_options
        { open:, side: :top, side_offset: 16, align: :end, label: heading, content_class: css(:panel),
          class: css(:anchor), data: { slot: "assistant-ui-assistant-modal-trigger" } }
      end

      # The tooltip's wiring for the span round the button. The button is
      # the popover's trigger and one element cannot be the trigger of both,
      # so the span is the tooltip's. Focus does not bubble, so the span
      # opens and closes the bubble on focusin and focusout.
      def hint_wiring(wiring)
        focus = "focusin->poetry--core--tooltip#focusOpen focusout->poetry--core--tooltip#blurClose"
        Poetry::Core::HTML::Attributes.merged(wiring, { data: { action: focus } }).symbolize_keys
      end

      def list_options
        { threads:, current_id:, thread_url:, rename_url:, archive_url:, delete_url: }
      end
    end
  end
end
