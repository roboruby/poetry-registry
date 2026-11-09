# frozen_string_literal: true

module Community
  module AssistantUiElementsCheckpointHistory
    # Points you can fall back to, with what each one would give back: a
    # dot, the label, when and how many files, and a Restore button that
    # posts to the host. Rows after the current checkpoint are dimmed.
    #
    # Adapted from @assistant-ui/elements-checkpoint-history (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_checkpoint_history(checkpoints: checkpoints, current_id: "c3", restore_url: "/checkpoints/:id/restore") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_checkpoint_history

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      option :checkpoints, ActiveModel::Type::Value.new, default: [], doc: "[{id:, label:, at:, files:}], oldest first."
      option :current_id, :string, doc: "The id of the current checkpoint."
      option :restore_url, :string, doc: "Where Restore posts; \":id\" is replaced by the checkpoint's id. Without it no button is drawn."

      part "assistant-ui-elements-checkpoint-history", "The list"
      part "assistant-ui-elements-checkpoint-history-title", "The heading"
      part "assistant-ui-elements-checkpoint-history-row", "One checkpoint",
           states: { "data-current" => { condition: "the row is the current checkpoint", values: %w[true false] } }
      part "assistant-ui-elements-checkpoint-history-dot", "The marker dot"
      part "assistant-ui-elements-checkpoint-history-label", "The label"
      part "assistant-ui-elements-checkpoint-history-meta", "When and how many files"
      part "assistant-ui-elements-checkpoint-history-current", "The current marker"
      part "assistant-ui-elements-checkpoint-history-restore", "The Restore button"

      private

      def rows
        list = Array(checkpoints).map { |c| c.to_h.transform_keys(&:to_sym) }
        index = list.index { |c| c[:id].to_s == current_id.to_s }
        list.each_with_index.map do |c, i|
          current = c[:id].to_s == current_id.to_s
          { id: c[:id].to_s, label: c[:label].to_s, at: c[:at].to_s, files: c[:files],
            current: current, ahead: !index.nil? && i > index }
        end
      end

      def restore_path(id) = restore_url.to_s.sub(":id", ERB::Util.url_encode(id))

      def row_class(row)
        class_names(css(:row), row[:current] ? css(:row_current) : css(:row_idle), row[:ahead] && css(:row_ahead))
      end

      def dot_class(row)
        class_names(css(:dot), row[:current] ? css(:dot_current) : (row[:ahead] ? css(:dot_ahead) : css(:dot_past)))
      end

      def mono_class = SURFACES::MONO
    end
  end
end
