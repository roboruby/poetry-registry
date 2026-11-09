# frozen_string_literal: true

module Community
  module AssistantUiElementsComposer
    # The unified chat input: attachment chips, the text field with its
    # slash-command and @mention menus, and a toolbar holding the attach
    # button, a model menu, the context ring with its usage panel, the
    # voice button and send. While voice: is "recording" or "transcribing"
    # the field gives way to the waveform. One form_with to url: carries
    # the field and a hidden model input; attach, remove and stop are
    # buttons in that form posting to attach_url:, remove_url: (with the
    # chip's name as "attachment") and stop_url:. The server renders the
    # whole bar; the Stimulus controller filters and drives the menus,
    # keeps them inside the composer's box and inks the send button as
    # the field fills.
    #
    # Adapted from @assistant-ui/elements-composer (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_composer(url: messages_path, commands: [{ name: "summarize", description: "Summarize the thread", icon: "list" }],
    #         models: [{ name: "Opus", meta: "200k" }], usage: { system: 4, tools: 12, messages: 40, total: 200 }) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_composer

      IDENTIFIER = :"community--assistant-ui-elements-composer"
      RANGE = Community::AssistantUiElementsRangeHelper
      ATTACHMENT_ICONS = { "image" => :"file-image", "text" => :"file-text", "archive" => :"file-archive" }.freeze
      BARS = (0...14).to_a.freeze
      CIRCUMFERENCE = 2 * Math::PI * 6
      SEGMENTS = [ %w[System system], %w[Tools tools], %w[Messages messages] ].freeze

      AGENT_RULES = [
        "attachments: are {name:, meta:, state: \"uploading\"|\"done\"|\"error\", progress:, kind: \"image\"|\"text\"|\"archive\"}.",
        "commands: are {name:, description:, icon:} (a lucide name), people: {name:, role: \"agent\"|\"human\"}, models: {name:, meta:}.",
        "usage: is {system:, tools:, messages:, total:} in thousands; voice: is nil, \"recording\" or \"transcribing\" with seconds:.",
        "Every action is a URL in the one form: url: (send), attach_url:, remove_url: (param attachment), stop_url: (while streaming)."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
          end
        end
      end

      option :url, :string, required: true, doc: "Where the form posts the message (and the model)."
      option :name, :string, default: "message", doc: "The field's name."
      option :value, :string, default: "", doc: "The field's text."
      option :placeholder, :string, default: "Ask anything", doc: "The field's placeholder."
      option :attachments, ActiveModel::Type::Value.new, default: [], doc: "Chips: {name:, meta:, state:, progress:, kind:}."
      option :commands, ActiveModel::Type::Value.new, default: [], doc: "Slash commands: {name:, description:, icon:}."
      option :people, ActiveModel::Type::Value.new, default: [], doc: "Mentionable people: {name:, role:}."
      option :models, ActiveModel::Type::Value.new, default: [], doc: "Models for the model menu: {name:, meta:}."
      option :model, :string, doc: "The chosen model's name; the first model when absent."
      option :usage, ActiveModel::Type::Value.new, doc: "Context usage {system:, tools:, messages:, total:} in thousands."
      option :voice, :string, doc: "nil, \"recording\" or \"transcribing\"."
      option :seconds, :integer, default: 0, doc: "Seconds recorded, shown as 0:SS and driving the bars."
      option :streaming, :boolean, default: false, doc: "A reply is streaming: send becomes stop."
      option :attach_url, :string, doc: "Where the attach button posts; disabled without it."
      option :stop_url, :string, doc: "Where the stop button posts while streaming."
      option :remove_url, :string, doc: "Where a done chip's remove button posts its name (param attachment)."

      part "assistant-ui-elements-composer", "The composer's box, the bounds menus fit inside | states: data-streaming"
      part "assistant-ui-elements-composer-bar", "The paper surface"
      part "assistant-ui-elements-composer-input", "The text field"
      part "assistant-ui-elements-composer-menu", "A floating menu | states: data-open, data-kind=slash|mention|model"
      part "assistant-ui-elements-composer-menu-item", "A menu row | states: data-active"
      part "assistant-ui-elements-composer-attachments", "The chip row"
      part "assistant-ui-elements-composer-attachment", "A chip | states: data-state=uploading|done|error"
      part "assistant-ui-elements-composer-remove", "A done chip's remove button"
      part "assistant-ui-elements-composer-toolbar", "The toolbar under the field"
      part "assistant-ui-elements-composer-attach", "The attach button"
      part "assistant-ui-elements-composer-model-trigger", "The model menu's trigger | states: aria-expanded"
      part "assistant-ui-elements-composer-context", "The context ring"
      part "assistant-ui-elements-composer-context-panel", "The usage panel shown on hover and focus"
      part "assistant-ui-elements-composer-voice", "The waveform | states: data-recording"
      part "assistant-ui-elements-composer-voice-button", "The voice button"
      part "assistant-ui-elements-composer-send", "Send, or stop while streaming"

      def root_attributes
        attrs = {}
        attrs["data-streaming"] = "" if streaming
        super(attrs)
      end

      private

      def list(items) = Array(items).map { |item| item.to_h.with_indifferent_access }

      def attachment_list = @attachment_list ||= list(attachments)
      def command_list = @command_list ||= list(commands)
      def person_list = @person_list ||= list(people)
      def model_list = @model_list ||= list(models)

      def instance = @instance ||= poetry_instance_id("assistant-ui-elements-composer")
      def menu_id(kind) = "#{instance}-#{kind}"

      def text = value.to_s

      def recording? = voice.to_s == "recording"
      def voice? = %w[recording transcribing].include?(voice.to_s)

      def chosen_model = (model.presence || model_list.first&.dig(:name)).to_s

      # useSlashMatches: commands whose name starts with the query.
      def slash_match?(command)
        text.start_with?("/") && command[:name].to_s.start_with?(text[1..].downcase)
      end

      # useMentionMatches: people matching a trailing @word.
      def mention_query = text[/@(\w*)\z/, 1]&.downcase

      def mention_match?(person)
        query = mention_query
        !query.nil? && person[:name].to_s.downcase.start_with?(query)
      end

      def slash_matches = command_list.select { slash_match?(_1) }
      def mention_matches = person_list.select { mention_match?(_1) }

      def menu_attributes(kind, open, align: :start, label:)
        attrs = { "id" => menu_id(kind), "data-kind" => kind.to_s, "aria-label" => label,
                  "class" => class_names(css(:menu), css(align == :end ? :menu_end : :menu_start)) }
        attrs["data-open"] = "" if open
        attrs["inert"] = "" unless open
        element_attributes(:menu, attrs)
      end

      def item_attributes(active, **extra)
        attrs = { "type" => "button", "tabindex" => "-1" }.merge(extra.transform_keys(&:to_s))
        attrs["data-active"] = "" if active
        element_attributes(:menu_item, attrs)
      end

      def icon(name, klass = nil, **extra)
        render(Poetry::Ui::Icon::Component.new(name: name.to_s.to_sym, class: klass, **extra))
      end

      def attachment_icon(attachment) = ATTACHMENT_ICONS.fetch(attachment[:kind].to_s, :"file-text")

      def progress_style(attachment) = "width: #{RANGE.pct(attachment[:progress] || 0, 100).round(2)}%"

      # barHeight(bar, tick) = 5 + |sin(bar * 1.35 + tick * 0.55)| * 13, tick = seconds * 10.
      def bar_height(bar)
        return 3 unless recording?

        (5 + Math.sin(bar * 1.35 + seconds.to_i * 10 * 0.55).abs * 13).round(2)
      end

      def clock = "0:#{seconds.to_i.to_s.rjust(2, "0")}"

      # The usage, as the original's ComposerContext computes it.
      def usage_data = @usage_data ||= usage.to_h.with_indifferent_access
      def used = %i[system tools messages].sum { usage_data[_1].to_f }
      def total = usage_data[:total].to_f
      def fraction = total.zero? ? 0.0 : used / total
      def warn? = fraction > 0.85
      def percent = (fraction * 100 + 0.5).floor
      def ring_offset = (CIRCUMFERENCE * (1 - RANGE.clamp(fraction, 0, 1))).round(3)
      def number(value) = value.to_f == value.to_i ? value.to_i : value.to_f
      def segment_style(key) = "width: #{RANGE.pct(usage_data[key].to_f, total).round(2)}%"

      def ink? = streaming || text.strip.present?

      def send_attributes
        stop = streaming && stop_url.present?
        attrs = { "type" => stop || !streaming ? "submit" : "button",
                  "aria-label" => streaming ? "Stop generating" : "Send message",
                  "class" => class_names(css(:send), css(ink? ? :send_ink : :send_idle)),
                  "data-ink-class" => css(:send_ink), "data-idle-class" => css(:send_idle) }
        attrs.merge!("formaction" => stop_url, "formmethod" => "post", "formnovalidate" => true) if stop
        element_attributes(:send, attrs)
      end

      def attach_attributes
        attrs = { "aria-label" => "Add attachment" }
        if attach_url.present?
          attrs.merge!("type" => "submit", "formaction" => attach_url, "formmethod" => "post", "formnovalidate" => true)
        else
          attrs.merge!("type" => "button", "disabled" => true)
        end
        element_attributes(:attach, attrs)
      end

      def remove_attributes(attachment)
        element_attributes(:remove, { "type" => "submit", "formaction" => remove_url, "formmethod" => "post", "formnovalidate" => true,
                                    "name" => "attachment", "value" => attachment[:name].to_s,
                                    "aria-label" => "Remove #{attachment[:name]}" })
      end
    end
  end
end
