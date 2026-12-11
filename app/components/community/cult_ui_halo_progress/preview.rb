# frozen_string_literal: true

module Community
  module CultUiHaloProgress
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 64, label: "Uploading", show_value: true)
      def indeterminate = render_component(label: "Connecting")
      def unlabelled = render_component(value: 40)
      def solid = render_component(value: 30, label: "Syncing", show_value: true, translucent: false)
      def empty = render_component(value: 0, label: "Queued", show_value: true)
      def full = render_component(value: 100, label: "Done", show_value: true)
    end
  end
end
