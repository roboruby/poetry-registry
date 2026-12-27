# frozen_string_literal: true

# The import map of one item's page: the host's own, with the controllers of
# the item, of the items it builds on and of those its demo shows, and of no
# other. An app that installed the item holds those and no more. Stimulus
# loads every controller the map names, so with the whole catalog's in it
# each demo fetched and ran some 470 files of other items.
#
# What an item builds on is what its item.yml declares. A demo that uses a
# controller of an item it does not declare gets none, and the load check
# (script/loads.rb) says so.
class ItemScripts
  # Where poetry:add writes an item's controllers, in the host and under the
  # item's files alike, and what the import map calls them.
  FOLDER = "app/javascript"
  OWNED = "controllers/community/"

  def initialize(name, importmap: Rails.application.importmap)
    @name = name
    @importmap = importmap
  end

  # What javascript_importmap_tags asks of a map.
  def to_json(resolver:)
    map = JSON.parse(@importmap.to_json(resolver: resolver))
    map["imports"].select! { |name, _| here?(name) }
    JSON.pretty_generate(map)
  end

  def preloaded_module_packages(**options)
    @importmap.preloaded_module_packages(**options).select { |_, package| here?(package.name) }
  end

  # The item and every item it builds on or shows, directly or through
  # another.
  def items
    @items ||= [ @name ].tap { |found| found.each { |name| found.concat(needs(name) - found) } }
  end

  private

  def here?(name) = !name.start_with?(OWNED) || own.include?(name)

  def own
    @own ||= items.flat_map do |item|
      folder = home(item).join("files", FOLDER)
      folder.glob("#{OWNED}**/*.js").map { |file| file.relative_path_from(folder).to_s.delete_suffix(".js") }
    end.to_set
  end

  # The names an item declares that are items of this catalog: the rest are
  # Poetry's components, which every host has.
  def needs(name)
    declared = YAML.safe_load_file(home(name).join("item.yml"))
    [ *declared["registryDependencies"], *declared["demoDependencies"] ].uniq.select { home(_1).join("item.yml").file? }
  end

  def home(name) = PilotController::ITEMS.join(name)
end
