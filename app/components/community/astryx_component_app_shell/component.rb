# frozen_string_literal: true

module Community
  module AstryxComponentAppShell
    # The page shell of an application: a skip link, then a layout whose
    # header holds a banner and a top navigation bar, whose start panel
    # holds a side navigation, and whose content is the page's <main>.
    # The variant paints the navigation areas and the content: on the wash
    # round a raised surface (elevated, the default), all wash, all surface,
    # or plain with rules between them (section). height: :fill takes the
    # viewport's height and scrolls the main region and the side panel on
    # their own; :auto grows with the page, the header held at the top and
    # the side panel held under it.
    #
    # Below the breakpoint (md, 768px, by default) a media query hides the
    # side panel and the top bar's start and center regions and shows a
    # menu toggle after the bar. The bar is then one row that never wraps:
    # its heading yields first, cut with an ellipsis, and its end content
    # keeps its width, never wider than the bar, so a fluid item there
    # narrows. The toggle opens a drawer from the end edge
    # (Poetry's sheet in the astryx-component-mobile-nav look) holding the
    # bar's items as rows, a rule, then the side navigation. The controller
    # moves those nodes into the drawer as it opens and back as it closes,
    # so no id or landmark is ever in the page twice; the bar keeps an
    # inert copy of what it showed. A row followed in the drawer closes it.
    # With a side navigation and no top bar, the side navigation's header
    # and footer icons become the bar, the toggle after them.
    #
    # Adapted from Astryx's AppShell (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/AppShell/
    # (AppShell.tsx, AppShellMobileContext.tsx,
    # useCloseMobileDrawerOnActivate.ts) at v0.7.22, with the mobile bar and
    # drawer modes of TopNav/TopNav.tsx and SideNav/SideNav.tsx.
    #
    # @example An application layout: the bar and the side navigation in partials of their own
    #   <%= astryx_component_app_shell(content_padding: 6) do |shell| %>
    #     <% shell.with_top_nav { render "layouts/top_nav" } %>
    #     <% shell.with_side_nav { render "layouts/side_nav" } %>
    #     <%= yield %>
    #   <% end %>
    # @example A shell in a bounded box, with no phone mode
    #   <div class="h-96 overflow-hidden rounded-xl border">
    #     <%= astryx_component_app_shell(variant: :surface, mobile_nav: false, class: "h-full min-h-0") do %>
    #       <p class="p-4">Page content</p>
    #     <% end %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :astryx_component_app_shell

      VARIANTS = %i[elevated wash surface section].freeze
      HEIGHTS = %i[fill auto].freeze
      # The spacing scale's steps, for the content padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # Below each width the shell takes its phone form; equality is wide.
      BREAKPOINTS = { sm: 640, md: 768, lg: 1024, xl: 1280, "2xl": 1536 }.freeze

      AGENT_RULES = [
        "Use one app shell as the page's root: with_top_nav holds the astryx-component-top-nav item's bar, " \
        "with_side_nav the astryx-component-side-nav item's column, with_banner a full-width banner; " \
        "the block is the page's main content.",
        "The shell renders the <main> landmark and the skip link; never add another <main> inside it.",
        "height: :fill (the default) is the viewport's height with main scrolling on its own; inside a bounded box, " \
        "pass class: \"h-full min-h-0\".",
        "content_padding: takes a step of the spacing scale (6 is 24px); unset, main has no padding.",
        "Below breakpoint: (md by default) the side navigation and the bar's page links move into a drawer behind a " \
        "menu toggle; mobile_nav: false keeps the wide layout at every width."
      ].freeze

      renders_one :banner, doc: "Above the top bar, full width: the astryx-component-banner item's banner, container: :section."
      renders_one :top_nav, doc: "The bar across the top: the astryx-component-top-nav item's bar."
      renders_one :side_nav, doc: "The start panel beside main: the astryx-component-side-nav item's column."

      option :variant, :symbol, default: :elevated,
                                doc: "elevated: wash navigation round a surface for the content, rounded at its top-start " \
                                     "corner when both navigations show; wash: all wash; surface: all surface; " \
                                     "section: no fill, rules between the navigation and the content."
      option :height, :symbol, default: :fill,
                               doc: "fill: the viewport's height, main and the side panel scrolling on their own; " \
                                    "auto: at least the viewport's height, growing with the page."
      option :content_padding, :float, doc: "main's padding, a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10); 0 when unset."
      option :mobile_nav, :boolean, default: true,
                                    doc: "false keeps the wide layout at every width: no toggle and no drawer."
      option :breakpoint, :symbol, default: :md,
                                   doc: "The width below which the phone form shows: sm (640px), md (768px), lg (1024px), " \
                                        "xl (1280px) or 2xl (1536px)."

      validates :variant, inclusion: { in: VARIANTS }
      validates :height, inclusion: { in: HEIGHTS }
      validates :content_padding, inclusion: { in: STEPS }, allow_nil: true
      validates :breakpoint, inclusion: { in: BREAKPOINTS.keys }

      use_stimulus do
        on :root do
          controller :"community--astryx-component-app-shell" do
            register
            value :breakpoint, from: :phone_breakpoint, if: :phone?
          end
        end
        on :skip_link do
          controller(:"community--astryx-component-app-shell") { action :skip, on: :click }
        end
        on :header do
          controller(:"community--astryx-component-app-shell") { target :header }
        end
        on :main do
          controller(:"community--astryx-component-app-shell") { target :main }
        end
        on :toggle do
          controller(:"community--astryx-component-app-shell") do
            target :toggle
            action :fill, on: :click
          end
        end
        on :drawer_heading do
          controller(:"community--astryx-component-app-shell") { target :heading }
        end
        on :drawer do
          controller(:"community--astryx-component-app-shell") do
            target :drawer
            action :activate, on: :click
          end
        end
        on :drawer_items do
          controller(:"community--astryx-component-app-shell") { target :items }
        end
        on :drawer_side do
          controller(:"community--astryx-component-app-shell") { target :sideHolder }
        end
      end

      part "astryx-component-app-shell", "The shell: a column holding the skip link and the layout, painted by its variant",
           states: {
             "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
             "data-height" => { condition: "always", values: HEIGHTS.map(&:to_s) },
             "data-breakpoint" => { condition: "mobile_nav: true - below its width the phone form shows",
                                    values: BREAKPOINTS.keys.map(&:to_s) },
             "data-has-banner" => "set when the banner slot is filled; data-has-top-nav and data-has-side-nav likewise"
           }
      part "astryx-component-app-shell-skip-link", "The skip link, first in the page, shown while focused; it focuses main"
      part "astryx-component-app-shell-header", "The header region (role=banner): the banner, then the bar"
      part "astryx-component-app-shell-banner", "The banner slot's wrapper"
      part "astryx-component-app-shell-bar", "The top bar's row: the top navigation, then the toggle"
      part "astryx-component-app-shell-side", "The start panel holding the side navigation; the phone bar when there is no top bar"
      part "astryx-component-app-shell-content", "The content region's box, painted the surface; the elevated corner is drawn under it"
      part "astryx-component-app-shell-main", "The <main> landmark, focusable from the skip link"
      part "astryx-component-app-shell-drawer-heading", "In the drawer, over its header row: the heading moved there while it is open"
      part "astryx-component-app-shell-drawer", "The drawer's body, a <nav> named Navigation"
      part "astryx-component-app-shell-drawer-items", "The bar's page links, moved here as rows while the drawer is open"
      part "astryx-component-app-shell-drawer-divider", "The rule between the bar's links and the side navigation"
      part "astryx-component-app-shell-drawer-side", "The side navigation, moved here while the drawer is open"

      # The root's attributes: the variant, the height, the breakpoint and
      # the slots filled, for the stylesheet to read.
      # @api private
      def root_attributes
        super({
          "data-variant" => variant.to_s,
          "data-height" => height.to_s,
          "data-breakpoint" => phone_breakpoint,
          "data-has-banner" => (banner? && ""),
          "data-has-top-nav" => (top_nav? && ""),
          "data-has-side-nav" => (side_nav? && "")
        }.compact.reject { |_, value| value == false })
      end

      # The skip link, then the layout.
      # @api private
      def call
        element_tag(:div, safe_join([ skip_link, frame ]), **root_attributes)
      end

      private

      def phone? = mobile_nav && (top_nav? || side_nav?)
      def phone_breakpoint = (breakpoint.to_s if phone?)

      def shell_id = @shell_id ||= poetry_instance_id("astryx-component-app-shell")
      def main_id = "#{shell_id}-main"
      def drawer_id = "#{shell_id}-drawer"
      # The <dialog> Poetry's sheet renders: its root's id and -content.
      def drawer_panel_id = "#{drawer_id}-content"

      def header? = banner? || top_nav?
      # The toggle and its drawer follow the bar, or the side navigation
      # when there is no bar.
      def drawer_in_bar? = phone? && top_nav?
      def drawer_in_side? = phone? && !top_nav?

      def skip_text = t("community.astryx_component_app_shell.skip", default: "Skip to content")
      def toggle_text = t("community.astryx_component_app_shell.open", default: "Open navigation")
      def drawer_text = t("community.astryx_component_app_shell.navigation", default: "Navigation")

      def skip_link
        element_tag(:a, skip_text, **element_attributes(:skip_link, { "href" => "##{main_id}" }))
      end

      def main_attributes
        element_attributes(:main, { "id" => main_id, "tabindex" => "-1", "class" => Style::PADDING[step(content_padding) || 0] })
      end

      # The layout: the header region, the start panel and the content.
      def frame
        layout = Community::AstryxComponentLayout::Component.new(height: height, padding: 0)
        render(layout) do |regions|
          regions.with_header { header_region } if header?
          regions.with_start { side_region } if side_nav?
          element_tag(:div, element_tag(:main, content, **main_attributes), **element_attributes(:content))
        end
      end

      def header_region
        parts = []
        parts << element_tag(:div, banner, **element_attributes(:banner)) if banner?
        parts << element_tag(:div, safe_join([ top_nav, (drawer if drawer_in_bar?) ].compact), **element_attributes(:bar)) if top_nav?
        element_tag(:div, safe_join(parts), **element_attributes(:header, { "role" => "banner" }))
      end

      def side_region
        element_tag(:div, safe_join([ side_nav, (drawer if drawer_in_side?) ].compact), **element_attributes(:side))
      end

      # The toggle and its drawer: Poetry's sheet from the end edge in the
      # mobile-nav look, its title out of sight naming the panel. The body
      # holds three places the controller fills as it opens: the bar's
      # links, a rule, the side navigation; the heading sits over the
      # header row.
      def drawer
        sheet = Poetry::Ui::Sheet::Component.new(side: :right, id: drawer_id, class: "astryx-component-button contents",
                                                 content_class: "astryx-component-mobile-nav astryx-component-mobile-nav-untitled " \
                                                                "astryx-component-app-shell-panel")
        render(sheet) do |panel|
          panel.with_trigger(compose: true) { |wiring| toggle(wiring) }
          panel.with_title { drawer_text }
          safe_join([
            element_tag(:div, "", **element_attributes(:drawer_heading, { "class" => "astryx-component-top-nav" })),
            element_tag(:nav, safe_join([
              element_tag(:div, "", **element_attributes(:drawer_items)),
              element_tag(:div, "", **element_attributes(:drawer_divider, { "role" => "separator" })),
              element_tag(:div, "", **element_attributes(:drawer_side))
            ]), **element_attributes(:drawer, { "aria-label" => drawer_text }))
          ])
        end
      end

      # The ghost icon-only toggle: the controller moves the nodes in
      # first, then the sheet opens on them.
      def toggle(wiring)
        own = stimulus_attributes_for(:toggle)
        action = [ own["data-action"], wiring.dig(:data, :action) ].compact.join(" ")
        data = own.select { |key, _| key.start_with?("data-") }.transform_keys { _1.delete_prefix("data-").to_sym }
        render Poetry::Ui::Button::Component.new(
          variant: :ghost, size: :icon, label: toggle_text, class: css(:toggle),
          data: data.merge(action: action),
          "aria-controls": drawer_panel_id, "aria-expanded": "false"
        ) do
          render Poetry::Ui::Icon::Component.new(name: :menu)
        end
      end

      # The scale's own step for a value (4 for 4.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end
