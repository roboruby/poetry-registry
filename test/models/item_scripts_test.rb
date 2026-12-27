# frozen_string_literal: true

require "test_helper"

# Which controllers an item's page names: those of the item, of what it
# builds on and of what its demo shows, and of no other item.
class ItemScriptsTest < ActiveSupport::TestCase
  RESOLVER = ApplicationController.helpers
  # An item with a controller of its own that builds on no other; one whose
  # demo alone shows another item; one that builds on others that do.
  ALONE = "assistant-ui-diff-viewer"
  SHOWS = "liquid-glass-slide-to-confirm"
  BLOCK = "astryx-template-table-filter"

  test "a page names the controllers of its own item and no other item's" do
    assert_equal %w[controllers/community/assistant_ui_diff_viewer_controller], community(ALONE)
  end

  test "it names those of an item only its demo shows, and the modules they import" do
    named = community(SHOWS)

    assert_includes named, "controllers/community/liquid_glass_slide_to_confirm_controller"
    assert_includes named, "controllers/community/liquid_glass_sweep_controller"
    assert_includes named, "controllers/community/liquid_glass_liquid_glass/engine"
  end

  test "it names those of an item reached through another" do
    direct = YAML.safe_load_file(PilotController::ITEMS.join(BLOCK, "item.yml")).fetch("registryDependencies")
    through = ItemScripts.new(BLOCK).items - direct - [ BLOCK ]

    assert_predicate through, :any?
    assert_equal ItemScripts.new(BLOCK).items, ItemScripts.new(BLOCK).items.uniq
  end

  test "what is no item's own stays, as every host has it" do
    all = names(Rails.application.importmap)

    assert_equal all.grep_v(/\A#{ItemScripts::OWNED}/), names(ItemScripts.new(ALONE)).grep_v(/\A#{ItemScripts::OWNED}/)
    assert_operator all.grep(/\A#{ItemScripts::OWNED}/).size, :>, 400
  end

  test "it preloads what it names and nothing besides" do
    map = ItemScripts.new(SHOWS)
    preloaded = map.preloaded_module_packages(resolver: RESOLVER, entry_point: "application").values.map(&:name)

    assert_equal community(SHOWS), preloaded.grep(/\A#{ItemScripts::OWNED}/).sort
    assert_empty preloaded - names(map)
  end

  private

  def names(map) = JSON.parse(map.to_json(resolver: RESOLVER)).fetch("imports").keys
  def community(item) = names(ItemScripts.new(item)).grep(/\A#{ItemScripts::OWNED}/).sort
end
