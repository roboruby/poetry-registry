# frozen_string_literal: true

module Community
  module AssistantUiThreadList
    # The sidebar list of a person's conversations: a New Thread button, a
    # search field that filters the list as they type, and the threads
    # grouped by last activity (Today, Yesterday, Earlier), newest first.
    # Each thread is a link to it (aria-current on the current one) with a
    # More menu: Rename swaps the title for an inline field that posts on
    # Enter or blur and restores on Escape; Archive and Delete post to the
    # host. loading: true shows the skeleton rows instead of the threads.
    #
    # The host owns the threads: pass them as {id:, title:, status:,
    # updated_at:} hashes (string or symbol keys; running: true shows the
    # spinner). Archived threads are left out, as the original lists only
    # regular ones. Every per-thread URL is a template whose :id the
    # component replaces with the thread's id.
    #
    # Adapted from assistant-ui's thread-list (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The sidebar of a chat page
    #   <%= assistant_ui_thread_list(threads: @threads.map(&:to_thread_hash), current_id: @thread&.id,
    #         new_url: new_thread_path, thread_url: "/threads/:id", rename_url: "/threads/:id",
    #         archive_url: "/threads/:id/archive", delete_url: "/threads/:id") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_thread_list

      AGENT_RULES = [
        "threads: is an array of {id:, title:, status: \"regular\" | \"archived\", updated_at:} hashes; archived ones are not listed.",
        "thread_url:, rename_url:, archive_url: and delete_url: are templates with :id, such as \"/threads/:id\".",
        "Rename sends PATCH with title; Archive POST; Delete DELETE. Leave a URL out to drop its menu item."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-thread-list" do
            register
          end
        end
        on :search do
          controller :"community--assistant-ui-thread-list" do
            target :search
            action :filter, on: :input
          end
        end
        on :rename_input do
          controller :"community--assistant-ui-thread-list" do
            action :rename_keydown, on: :keydown
            action :rename_blur, on: :blur
          end
        end
      end

      option :threads, ActiveModel::Type::Value.new, default: [], doc: "The threads, {id:, title:, status:, updated_at:} hashes, in the host's order."
      option :current_id, ActiveModel::Type::Value.new, doc: "The id of the thread on screen; nil marks New Thread active."
      option :loading, :boolean, default: false, doc: "Shows five skeleton rows in place of the threads."
      option :today, ActiveModel::Type::Value.new, doc: "The day the date groups count from; Date.current by default."
      option :new_url, :string, doc: "Where New Thread goes (a link)."
      option :thread_url, :string, required: true, doc: "A thread's page, a template with :id."
      option :rename_url, :string, doc: "Where Rename sends PATCH with the title param, a template with :id."
      option :archive_url, :string, doc: "Where Archive posts, a template with :id."
      option :delete_url, :string, doc: "Where Delete sends DELETE, a template with :id."

      part "assistant-ui-thread-list", "The list root: New Thread, the search and the items"
      part "assistant-ui-thread-list-new", "The New Thread button", states: { "data-active" => "no thread is current" }
      part "assistant-ui-thread-list-search", "The search field and its icon"
      part "assistant-ui-thread-list-items", "The skeleton or the grouped threads"
      part "assistant-ui-thread-list-group", "One date group, hidden while search leaves it empty"
      part "assistant-ui-thread-list-group-label", "A group's heading: Today, Yesterday or Earlier"
      part "assistant-ui-thread-list-item", "One thread's row, DOM id thread_list_item_<id>",
           states: { "data-active" => "the current thread", "data-renaming" => "the inline rename is open",
                     "data-status" => { condition: "running while the thread's run goes on", values: %w[running regular] } }
      part "assistant-ui-thread-list-item-trigger", "The link to the thread"
      part "assistant-ui-thread-list-item-title", "The title, New Chat when it has none"
      part "assistant-ui-thread-list-item-rename", "The inline rename form"
      part "assistant-ui-thread-list-empty", "No threads found, shown when search matches nothing"
      part "assistant-ui-thread-list-skeleton", "The loading rows"

      private

      # The listed threads, indifferent keys, archived ones left out.
      def rows
        @rows ||= Array(threads).map { |thread| thread.to_h.with_indifferent_access }
                                .reject { |thread| thread[:status].to_s == "archived" }
      end

      # [label, rows] pairs, newest first; [[nil, rows]] in the host's order
      # when no thread carries a date (the original's ungrouped list).
      def groups
        @groups ||= begin
          dated = rows.map { |row| [ row, time_of(row[:updated_at]) ] }
          if dated.none? { |_, time| time }
            [ [ nil, rows ] ]
          else
            start_today = day.in_time_zone
            start_yesterday = (day - 1).in_time_zone
            sorted = dated.each_with_index.sort_by { |(_, time), index| [ -(time&.to_f || Float::INFINITY), index ] }.map(&:first)
            sorted.chunk_while { |(_, a), (_, b)| label_for(a, start_today, start_yesterday) == label_for(b, start_today, start_yesterday) }
                  .map { |chunk| [ label_for(chunk.first.last, start_today, start_yesterday), chunk.map(&:first) ] }
          end
        end
      end

      def day = (today.respond_to?(:to_date) ? today.to_date : nil) || Date.current

      def label_for(time, start_today, start_yesterday)
        if time.nil? || time >= start_today then t("community.assistant_ui_thread_list.today", default: "Today")
        elsif time >= start_yesterday then t("community.assistant_ui_thread_list.yesterday", default: "Yesterday")
        else t("community.assistant_ui_thread_list.earlier", default: "Earlier")
        end
      end

      def time_of(value)
        case value
        when nil, "" then nil
        when Date then value.in_time_zone
        when Time, DateTime, ActiveSupport::TimeWithZone then value
        else Time.zone.parse(value.to_s)
        end
      rescue ArgumentError
        nil
      end

      def list_id = @list_id ||= poetry_instance_id("assistant-ui-thread-list")

      def group_label_id(label) = "#{list_id}-#{label.to_s.parameterize}"

      def title_of(row) = row[:title].presence || t("community.assistant_ui_thread_list.new_chat", default: "New Chat")

      def current?(row) = current_id.present? && row[:id].to_s == current_id.to_s

      def url_for_thread(template, row) = template.to_s.gsub(":id", ERB::Util.url_encode(row[:id].to_s))

      def menu? = [ rename_url, archive_url, delete_url ].any?(&:present?)

      def row_attributes(row)
        attrs = { "id" => "thread_list_item_#{row[:id]}", "class" => css(:item), "data-slot" => "assistant-ui-thread-list-item",
                  "data-thread-id" => row[:id].to_s, "data-thread-title" => title_of(row), "data-thread-title-raw" => row[:title].to_s,
                  "data-status" => row[:running] ? "running" : "regular" }
        attrs["data-active"] = "" if current?(row)
        attrs
      end

      def trigger_attributes(row)
        attrs = { "href" => url_for_thread(thread_url, row), "class" => css(:trigger), "data-slot" => "assistant-ui-thread-list-item-trigger" }
        attrs["aria-current"] = "page" if current?(row)
        attrs
      end

      def new_attributes
        attrs = { href: new_url, variant: :ghost, size: :sm, class: css(:new), "data-slot" => "assistant-ui-thread-list-new" }
        attrs["data-active"] = "" if current_id.blank?
        attrs
      end
    end
  end
end
