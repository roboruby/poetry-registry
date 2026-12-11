# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentMetadataList
    # A read-only list of labelled values: Poetry's metadata list (a real
    # <dl>, each item a <dt> label and a <dd> value) laid out in one column,
    # in several, or in a wrapping row, under an optional title and with a
    # Show more toggle when it holds more items than max_items:.
    #
    # The block takes the list: list.item(label:, icon:) { value } adds one
    # item, a muted label (after a 16px icon when icon: is given) and the
    # value the block renders. With labels at the start, every label sits in
    # one shared track as wide as the widest label (or label_width:), its
    # value beside it on the same baseline, rows 8px apart. With labels on
    # top, each item stacks its label 2px over its value. columns: :multi
    # fits as many 280px columns as the width holds and a count gives that
    # many; both put labels on top unless label_position: says otherwise.
    # orientation: :horizontal lays the items in a row that wraps, labels on
    # top, and ignores columns:, label_position: and max_items:.
    #
    # With max_items: and more items than that, the rest render hidden and a
    # Show more button after the list, which names the list it controls
    # (aria-controls) and its state (aria-expanded), shows them and turns to
    # Show less; focus stays on it.
    #
    # Adapted from Astryx's MetadataList and MetadataListItem (MIT, Copyright
    # (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/MetadataList/MetadataList.tsx, MetadataListItem.tsx
    # and MetadataListContext.tsx at v0.7.22. A count of columns and a label
    # width are runtime values there: here they are a track template written
    # in a <style> block carrying the page's Content Security Policy nonce,
    # built from numbers and fixed words alone.
    #
    # @example A record's details, labels at the start
    #   <%= astryx_component_metadata_list(title: "Deployment") do |list| %>
    #     <%= list.item(label: "Environment", icon: :server) { "Production" } %>
    #     <%= list.item(label: "Version") { "v2.14.0" } %>
    #   <% end %>
    # @example Six facts, three shown until Show more
    #   <%= astryx_component_metadata_list(max_items: 3, label: "Project") do |list| %>
    #     <% facts.each do |name, value| %>
    #       <%= list.item(label: name) { value } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_metadata_list

      ORIENTATIONS = %i[vertical horizontal].freeze
      LABEL_POSITIONS = %i[start top].freeze
      COLUMN_WORDS = %i[single multi].freeze
      # A label width given as text: a number and one unit, nothing else.
      WIDTH = /\A\d{1,4}(?:\.\d{1,3})?(?:px|rem|em|ch|%)\z/

      AGENT_RULES = [
        "Add each fact with list.item(label: ...) { value } inside the block; the value block takes any markup (a badge, a link, tokens).",
        "Labels sit at the start in one column and on top with columns: :multi or a count; pass label_position: to choose.",
        "orientation: :horizontal is a wrapping row of stacked items, not labels beside values.",
        "max_items: hides the rest behind a Show more button; give the list a label: when nothing else names it."
      ].freeze

      requires_content "the items: list.item(label: ...) { value } for each"

      renders_one :heading, doc: "Rich content in title:'s place, such as a heading element that gives the list a place in the page outline."

      use_stimulus do
        on :root do
          controller :"community--astryx-component-metadata-list", if: :collapsible? do
            register
            value :more_label, from: :more_text
            value :less_label, from: :less_text
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :toggle do
          controller :"community--astryx-component-metadata-list" do
            target :toggle
            action :toggle, on: :click
          end
        end
        on :row do
          controller(:"community--astryx-component-metadata-list") { target :row }
        end
      end

      option :columns, ActiveModel::Type::Value.new, default: :single,
                                                     doc: ":single (the default), :multi (as many 280px columns as fit) or a count."
      option :label_position, :symbol,
             doc: ":start (beside the value) or :top (above it). Unset, :start in one column and :top in several."
      option :label_width, ActiveModel::Type::Value.new,
             doc: "The label track's width with labels at the start: pixels (120) or a length (\"10rem\", \"30%\")."
      option :max_items, :integer, doc: "Shows this many items and hides the rest behind a Show more button."
      option :orientation, :symbol, default: :vertical,
                                    doc: ":vertical (rows or columns) or :horizontal (a row of stacked items that wraps)."
      option :title, :string, doc: "Text above the list. It does not name the list: pass label: or with_heading for that."
      option :label, :string, doc: "Names the list for assistive technology (aria-label on the <dl>)."
      option :labelled_by, :string, doc: "The id of the element that names the list (aria-labelledby on the <dl>)."
      option :described_by, :string, doc: "The id of the element that describes the list (aria-describedby on the <dl>)."

      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :label_position, inclusion: { in: LABEL_POSITIONS }, allow_nil: true
      validates :max_items, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

      part "astryx-component-metadata-list", "The column holding the title, Poetry's metadata list and the toggle",
           states: {
             "data-columns" => "always: single, multi or the count",
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
             "data-label-position" => { condition: "always: the position in force (top when horizontal)", values: LABEL_POSITIONS.map(&:to_s) },
             "data-astryx-component-metadata-list-tracks" => "set with a count of columns or a label width: the name its <style> block is scoped to"
           },
           vars: {
             "--astryx-component-metadata-list-columns" => "On the <dl>: the track template the <style> block computes from columns: or label_width:"
           }
      part "astryx-component-metadata-list-title", "The title above the list (title: or with_heading)"
      part "astryx-component-metadata-list-icon", "An item's icon before its label, 16px in the muted colour"
      part "astryx-component-metadata-list-toggle", "The Show more / Show less button after the list"

      # Reads the block first, which adds the items and fills the heading,
      # and raises without one.
      # @api private
      def before_render
        ensure_content!
        content
        raise ArgumentError, "astryx_component_metadata_list needs at least one list.item" if entries.empty?
      end

      # The <style> block for a computed template, then the column of title,
      # list and toggle.
      # @api private
      def call
        root = element_tag(:div, safe_join([ title_tag, list_tag, toggle_tag ].compact), **root_attributes)
        sheet = tracks_style
        sheet ? safe_join([ sheet, root ]) : root
      end

      # One item: its label (after the icon) and the value its block renders.
      # Attributes given (id, class, data, aria) land on the item's element,
      # the <div> that holds the pair.
      #
      # @param label [String] the label, the <dt>
      # @param icon [Symbol, String, ActiveSupport::SafeBuffer, nil] a Lucide name drawn at 16px, or markup of the host's
      # @param attributes [Hash] the item element's own attributes
      # @return [nil] the item renders inside the list
      def item(label:, icon: nil, **attributes, &block)
        value = block ? helpers.capture(&block) : ""
        entries << { label: label.to_s, icon: icon, value: value, attributes: attributes }
        nil
      end

      # The root's attributes: the layout as the original reflects it, and
      # the name its <style> block is scoped to.
      # @api private
      def root_attributes
        attrs = { "data-columns" => columns_value.to_s, "data-orientation" => orientation.to_s,
                  "data-label-position" => position.to_s }
        attrs["data-astryx-component-metadata-list-tracks"] = tracks_scope if template
        super(attrs)
      end

      private

      def entries = @entries ||= []

      def horizontal? = orientation == :horizontal

      # :single, :multi or a count, as given; refused otherwise.
      def columns_value
        return @columns_value if defined?(@columns_value)

        @columns_value = read_columns || :single
      end

      def read_columns
        return columns if columns.is_a?(Integer)
        return columns.to_sym if (columns.is_a?(Symbol) || columns.is_a?(String)) && COLUMN_WORDS.include?(columns.to_sym)

        refuse("columns: #{columns.inspect[0, 40]} is not :single, :multi or a count")
      end

      # More than one column, which puts labels on top unless told.
      def multi? = columns_value == :multi || (columns_value.is_a?(Integer) && columns_value > 1)

      # The label position in force: on top in a horizontal row.
      def position
        return :top if horizontal?

        label_position || (multi? ? :top : :start)
      end

      # The original's track template for a count of columns, or for a label
      # width at the start; nil where the stylesheet's own tracks hold.
      def template
        return @template if defined?(@template)

        @template = computed_template
      end

      def computed_template
        return if horizontal?

        stacked = position == :top
        if columns_value.is_a?(Integer) && columns_value > 1
          return stacked ? "repeat(#{columns_value}, 1fr)" : "repeat(#{columns_value}, auto minmax(0, 1fr))"
        end
        return if stacked || width_value.nil?

        "#{width_value} minmax(0, 1fr)"
      end

      # The label width as CSS: pixels for a number, a length as written.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = read_width
      end

      def read_width
        return if label_width.nil?
        if label_width.is_a?(Numeric) && label_width.real? && label_width.to_f.finite? && !label_width.negative?
          return "#{label_width.is_a?(Integer) ? label_width : label_width.to_f.round(3)}px"
        end
        return label_width if label_width.is_a?(String) && label_width.match?(WIDTH)

        refuse("label_width: #{label_width.inspect[0, 40]} is not a number of pixels or a length")
      end

      def collapsible? = !horizontal? && !max_items.nil? && entries.size > max_items

      def list_id = @list_id ||= "#{poetry_instance_id("astryx-component-metadata-list")}-list"

      def more_text = t("community.astryx_component_metadata_list.show_more", default: "Show more")

      def less_text = t("community.astryx_component_metadata_list.show_less", default: "Show less")

      def title_tag
        return unless heading? || title.present?

        element_tag(:div, heading? ? heading.to_s : title, **element_attributes(:title))
      end

      # Poetry's metadata list, its items in order and those past max_items:
      # hidden. Poetry's horizontal is its label beside the value.
      def list_tag
        aria = { label: label.presence, labelledby: labelled_by.presence, describedby: described_by.presence }.compact
        list = Poetry::Ui::MetadataList::Component.new(
          orientation: position == :start ? :horizontal : :vertical, columns: poetry_columns,
          id: list_id, aria: aria
        )
        render(list) do |dl|
          entries.each_with_index do |entry, index|
            dl.with_item(label: label_content(entry), **row_attributes(entry, index)) { entry[:value] }
          end
          nil
        end
      end

      # Poetry's column word nearest the count, for a theme that reads it.
      def poetry_columns = { 2 => :two, 3 => :three }.fetch(columns_value, :one)

      def row_attributes(entry, index)
        attrs = entry[:attributes].dup
        return attrs unless collapsible? && index >= max_items

        attrs.merge(stimulus_attributes_for(:row)).merge(hidden: true)
      end

      def label_content(entry)
        icon = entry[:icon]
        return entry[:label] if icon.blank?

        glyph = icon.is_a?(ActiveSupport::SafeBuffer) ? icon : render(Poetry::Ui::Icon::Component.new(name: icon.to_sym))
        safe_join([ element_tag(:span, glyph, **element_attributes(:icon)), entry[:label] ])
      end

      def toggle_tag
        return unless collapsible?

        element_tag(:button, more_text,
                    **element_attributes(:toggle, { "type" => "button", "aria-controls" => list_id, "aria-expanded" => "false" }))
      end

      # The tracks' <style> block, scoped to the list. Every value in it is
      # built here from numbers and fixed words, so nothing a caller passes
      # can close the rule or the element.
      def tracks_style
        return unless template

        scope = "[data-astryx-component-metadata-list-tracks=\"#{tracks_scope}\"] > [data-slot=\"metadata-list\"]"
        sheet = "#{scope} { --astryx-component-metadata-list-columns: #{template}; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- numbers and fixed words alone
      end

      # Named for the template, so two lists with the same tracks share one
      # name and a render names it the same every time.
      def tracks_scope = @tracks_scope ||= Digest::SHA256.hexdigest(template)[0, 12]

      # Raises in development and test; logs elsewhere and leaves the value
      # unset.
      def refuse(message)
        message = "astryx_component_metadata_list #{message}"
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in (a broadcast rendered in a
      # job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
