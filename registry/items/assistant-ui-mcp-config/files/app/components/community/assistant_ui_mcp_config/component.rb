# frozen_string_literal: true

module Community
  module AssistantUiMcpConfig
    # The MCP servers dialog: an outline "MCP servers" button opening a
    # dialog that lists the app's connectors and the person's custom
    # servers, each a card with its icon, name and a status badge, the
    # last error, and the actions its state allows (Connect, Authorize,
    # Disconnect, and Remove on a custom server), then an Add server
    # button that unfolds the new-server form (name, URL, auth).
    #
    # The host owns the MCP connections: servers: is their state, and
    # every action is a form posting to a URL the host passes, with the
    # server's id as server_id. A host re-renders the dialog (or replaces
    # a card, DOM id mcp_server_<id>, by Turbo Stream) with the new state;
    # each card's status region carries what to announce, and the
    # controller announces it when the card's status or error changes, as
    # the original's ServerAnnouncement does, then clears it after a second.
    #
    # Adapted from assistant-ui's mcp-config (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # The status labels and badge variants are its elements-mcp-config-state.
    #
    # @example The dialog in a chat header
    #   <%= assistant_ui_mcp_config(servers: @mcp_servers.map(&:to_h),
    #         connect_url: mcp_connections_path, disconnect_url: mcp_disconnections_path,
    #         remove_url: mcp_server_path(:id), add_url: mcp_servers_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_mcp_config

      STATUS_LABEL = {
        "connected" => "Connected", "connecting" => "Connecting…", "auth_required" => "Auth required",
        "auth_pending" => "Authorizing…", "error" => "Error", "disconnected" => "Disconnected"
      }.freeze

      STATUS_VARIANT = {
        "connected" => :default, "connecting" => :secondary, "auth_required" => :secondary,
        "auth_pending" => :secondary, "error" => :destructive, "disconnected" => :secondary
      }.freeze

      AUTH_CHOICES = [ [ "None", "none" ], [ "Bearer token", "bearer" ], [ "OAuth", "oauth" ] ].freeze

      AGENT_RULES = [
        "servers: is an array of hashes {id:, name:, kind: \"connector\" | \"custom\", icon:, connection_state:, last_error:, authorization_url:}; " \
        "connection_state is connected, connecting, auth_required, auth_pending, error or disconnected.",
        "Each action posts to its URL with server_id; leave a URL out and its button is not shown.",
        "To show the add form again with what was typed and why it failed, pass add_values: and add_error:."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-mcp-config" do
            register
          end
        end
        on :card do
          controller :"community--assistant-ui-mcp-config" do
            target :card
          end
        end
        on :add_trigger do
          controller :"community--assistant-ui-mcp-config" do
            target :trigger
            action :open, on: :click
          end
        end
        on :add_form do
          controller :"community--assistant-ui-mcp-config" do
            target :form
            action :auth_changed, on: :change
            action :submitted, on: :submit
          end
        end
        on :add_close do
          controller :"community--assistant-ui-mcp-config" do
            action :close, on: :click
          end
        end
      end

      option :servers, ActiveModel::Type::Value.new, default: [], doc: "The servers' state, connectors and custom servers (see AGENT_RULES)."
      option :connect_url, :string, doc: "POSTed server_id to connect a server."
      option :disconnect_url, :string, doc: "POSTed server_id to disconnect a server."
      option :remove_url, :string, doc: "DELETEd server_id to remove a custom server."
      option :add_url, :string, doc: "POSTed server[name], server[url], server[auth] and server[token] to add a custom server."
      option :add_values, ActiveModel::Type::Value.new, doc: "What the add form shows again: {name:, url:, auth:}."
      option :add_error, :string, doc: "Why the last add failed; the form opens with it."

      part "assistant-ui-mcp-config", "The root around the trigger and the dialog"
      part "assistant-ui-mcp-config-trigger", "The MCP servers button"
      part "assistant-ui-mcp-config-server", "One server card | states: data-connection-state"
      part "assistant-ui-mcp-config-add", "The custom servers section, holding the add trigger and form"
      part "assistant-ui-mcp-config-add-form", "The new-server form | states: hidden while folded"
      part "assistant-ui-mcp-config-announcement", "A card's polite status region; data-status and data-error hold what a change announces"

      private

      def all_servers
        @all_servers ||= Array(servers).map do |raw|
          server = raw.to_h.with_indifferent_access
          state = server[:connection_state].to_s.underscore.presence || "disconnected"
          state = "disconnected" unless STATUS_LABEL.key?(state)
          error = server[:last_error]
          error = error.to_h.with_indifferent_access[:message] if error.respond_to?(:to_h) && !error.is_a?(String)
          server.merge(state:, error_message: error.presence, custom: server[:kind].to_s == "custom",
                       oauth_href: Community::AssistantUiElementsHrefHelper.safe_href(server[:authorization_url]),
                       icon_src: Community::AssistantUiElementsHrefHelper.safe_href(server[:icon]))
        end
      end

      def connectors = all_servers.reject { _1[:custom] }
      def custom_servers = all_servers.select { _1[:custom] }

      def status_label(server) = STATUS_LABEL.fetch(server[:state])
      def status_variant(server) = STATUS_VARIANT.fetch(server[:state])

      def connectable?(server) = connect_url.present? && %w[disconnected error].include?(server[:state])
      def authorizable?(server) = server[:oauth_href] && %w[auth_required auth_pending].include?(server[:state])
      def disconnectable?(server) = disconnect_url.present? && %w[connected connecting].include?(server[:state])
      def removable?(server) = server[:custom] && remove_url.present?

      def card_attributes(server)
        attrs = { class: css(:card), data: { slot: "assistant-ui-mcp-config-server", connection_state: server[:state] } }
        attrs[:id] = "mcp_server_#{server[:id]}" if server[:id].present?
        Poetry::Core::HTML::Attributes.merged(attrs, stimulus_attributes_for(:card))
      end

      # The original's announcement texts: the status label, and "Error:"
      # with the message.
      def announcement_attributes(server)
        { role: "status", class: "sr-only",
          data: { slot: "assistant-ui-mcp-config-announcement", status: status_label(server),
                  error: server[:error_message] && "#{STATUS_LABEL["error"]}: #{server[:error_message]}" } }
      end

      def section_attributes(kind)
        { class: css(:section), data: { slot: kind == :custom ? "assistant-ui-mcp-config-add" : "assistant-ui-mcp-config-connectors" } }
      end

      def add_form_attributes
        own = { hidden: !form_open?, class: css(:add_form), data: { slot: "assistant-ui-mcp-config-add-form" } }
        Poetry::Core::HTML::Attributes.merged(own, stimulus_attributes_for(:add_form))
      end

      def dialog_key = @dialog_key ||= poetry_instance_id("mcp-config")

      def values = (add_values || {}).to_h.with_indifferent_access
      def form_open? = add_error.present?
      def bearer? = values[:auth].to_s == "bearer"
      def form_namespace = @form_namespace ||= poetry_instance_id("mcp-add")

      def server_form(url, method, server, &)
        form_with(url:, method:, class: "contents") do
          safe_join([ hidden_field_tag(:server_id, server[:id], id: nil), capture(&) ])
        end
      end

      def key_for(server, action) = server[:id].present? ? { key: "mcp-#{server[:id]}-#{action}" } : {}
    end
  end
end
