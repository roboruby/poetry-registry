# frozen_string_literal: true

module Community
  module AstryxComponentSelectableCardGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Plan", description: "Billed monthly. You can change it at any time.", name: "plan", value: "pro") do |group|
          safe_join([ group.card(value: "basic", label: "Basic", class: "w-45") { "Basic, $9 a month" },
                      group.card(value: "pro", label: "Pro", class: "w-45") { "Pro, $29 a month" },
                      group.card(value: "team", label: "Team", class: "w-45") { "Team, $99 a month" } ])
        end
      end

      def vertical
        render_component(label: "Shipping speed", orientation: :vertical, name: "speed", value: "standard") do |group|
          safe_join([ group.card(value: "standard", label: "Standard", class: "max-w-105") { "Standard, free" },
                      group.card(value: "express", label: "Express", class: "max-w-105") { "Express, $8" } ])
        end
      end

      def multiple
        render_component(label: "Add-ons", type: :multiple, name: "addons", value: %w[backups]) do |group|
          safe_join([ group.card(value: "storage", label: "Extra storage", class: "w-40") { "Extra storage" },
                      group.card(value: "backups", label: "Daily backups", class: "w-40") { "Daily backups" } ])
        end
      end

      def disabled
        render_component(label: "Plan", value: "pro", disabled: true) do |group|
          safe_join([ group.card(value: "basic", label: "Basic", class: "w-40") { "Basic" },
                      group.card(value: "pro", label: "Pro", class: "w-40") { "Pro" } ])
        end
      end
    end
  end
end
