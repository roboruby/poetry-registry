# frozen_string_literal: true

module Community
  module CultUiLogoCarousel
    # A board of columns that each swap their logo in turn: the old logo
    # leaves upward and blurs out, the next one rises in on a spring. The
    # logos are dealt into the columns in order, round robin, and a short
    # column is filled from the start of the list, so every load shows the
    # same board. The server renders every column's whole list with only
    # the first logo showing; the controller moves which one shows, on one
    # clock for the board, every two seconds a column, the last column
    # first and each column before it 200 ms later. The clock pauses off
    # screen and in a hidden tab, and under reduced motion the columns hold
    # their first logos.
    #
    # Adapted from cult-ui's logo-carousel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version shuffles the logos at random on mount and takes no list of
    # its own; this one deals them in order and takes logos:.
    #
    # @example Three columns of the default logos
    #   <%= cult_ui_logo_carousel(column_count: 3) %>
    # @example Two columns of chosen logos
    #   <%= cult_ui_logo_carousel(logos: %i[stripe vercel nextjs openai]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_logo_carousel

      # The columns the board may have.
      MAX_COLUMNS = 12
      # The original's fourteen logos, in its order.
      DEFAULT_LOGOS = Logos::ALL.keys.freeze

      AGENT_RULES = [
        "logos: takes keys of the logos the item carries (#{DEFAULT_LOGOS.map(&:inspect).join(", ")}); a host reorders or " \
        "subsets them. The item draws no other logo.",
        "Logos keep their own colours in both schemes; the OpenAI mark is black."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-logo-carousel" do
            register
          end
        end
        on :column do
          controller(:"community--cult-ui-logo-carousel") { target :column }
        end
      end

      option :column_count, :integer, default: 2, doc: "How many columns the board has, 1 to #{MAX_COLUMNS}."
      option :logos, ActiveModel::Type::Value.new,
             doc: "The logo keys to show, in order, dealt round robin into the columns; all fourteen when blank."

      part "cult-ui-logo-carousel", "The row of columns"
      part "cult-ui-logo-carousel-column", "One column: a clipped box in which its logos take turns",
           states: { "data-index" => { condition: "always - the column's place in the row", values: %w[0 1 2] } }
      part "cult-ui-logo-carousel-logo", "One logo of a column; hidden unless it is the one showing"
      part "cult-ui-logo-carousel-graphic", "The logo's own <svg>"

      # Raises for a board the item cannot draw.
      def before_render
        raise ArgumentError, "column_count: runs from 1 to #{MAX_COLUMNS}" unless (1..MAX_COLUMNS).cover?(column_count)
        raise ArgumentError, "logos: takes an Array of logo keys" unless keys.is_a?(Array) && keys.any?

        unknown = keys - Logos::ALL.keys
        raise ArgumentError, "logos: has no logo #{unknown.map(&:inspect).join(", ")}; the item carries #{DEFAULT_LOGOS.map(&:inspect).join(", ")}" if unknown.any?
      end

      # The keys the board shows, in order.
      #
      # @return [Array<Symbol>]
      def keys = @keys ||= (logos.presence || DEFAULT_LOGOS).then { |list| list.respond_to?(:map) ? list.map { |key| key.to_s.to_sym } : list }

      # Each column's logos: the keys dealt round robin, a short column
      # filled from the start of the list.
      #
      # @return [Array<Array<Symbol>>]
      def columns
        @columns ||= begin
          dealt = Array.new(column_count) { [] }
          keys.each_with_index { |key, place| dealt[place % column_count] << key }
          longest = dealt.map(&:size).max
          dealt.each_with_index.map do |list, column|
            list + Array.new(longest - list.size) { |fill| keys[(fill + column) % keys.size] }
          end
        end
      end

      # A column's own attributes.
      def column_attributes(index)
        element_attributes(:column, { "data-index" => index })
      end

      # One logo of a column; only the first shows.
      def logo_attributes(shown)
        attributes = element_attributes(:logo)
        shown ? attributes : attributes.merge("hidden" => true)
      end

      # The logo's <svg>, its ids made of its own.
      def graphic(key)
        logo = Logos::ALL.fetch(key)
        prefix = "#{base_id}-#{@copies = (@copies || 0) + 1}-"
        markup = logo[:markup].gsub("{{id}}", prefix)
        attributes = element_attributes(:graphic)
        open = %(<svg #{logo[:attributes]} class="#{attributes["class"]}" data-slot="#{attributes["data-slot"]}" role="img" aria-label="#{ERB::Util.html_escape(logo[:name])}">)
        safe_join([ open.html_safe, markup.html_safe, "</svg>".html_safe ])
      end

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-logo-carousel")
    end
  end
end
