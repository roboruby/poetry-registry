# frozen_string_literal: true

# A pilot host made for a test. The catalog's scripts read the places
# they stand on from Catalog's constants, so a test writes a host of its
# own, puts it there for the length of a block, and keeps nothing that
# was read of another.
require "fileutils"
require "tmpdir"
require_relative "../../script/catalog"

module MadeHost
  PLACES = %i[ROOT ITEMS OUT POETRY_ROOT].freeze
  GEMFILE = %w[poetry-core poetry-ui poetry-motion poetry-charts].map { %(gem "#{_1}"\n) }.join

  # Writes +files+ (path to text) under +dir+.
  def write(dir, files)
    files.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(dir, path)))
      File.write(File.join(dir, path), text)
    end
  end

  # Writes a host under +dir+: its own +files+ and its +items+, each a
  # demo, or the files of its folder by path, where item.yml is what the
  # item declares past its name, and what stands under files/ is copied
  # into the host as poetry:add would write it.
  def host(dir, files: {}, items: {})
    write(dir, { "Gemfile" => GEMFILE }.merge(files))
    items.each do |name, folder|
      folder = { "demo.html.erb" => folder } if folder.is_a?(String)
      about = { "name" => name }.merge(folder.fetch("item.yml", {})).to_yaml
      write(File.join(dir, "registry/items", name), folder.merge("item.yml" => about))
      write(dir, folder.select { |path, _| path.start_with?("files/") }.transform_keys { _1.delete_prefix("files/") })
    end
  end

  # Runs the block with +root+ as the pilot host and +poetry+ as Poetry's
  # checkout, and puts back what stood there before.
  def standing(root, poetry: Catalog::POETRY_ROOT)
    places = PLACES.to_h { [ _1, Catalog.const_get(_1) ] }
    read = Catalog.instance_variables.to_h { [ _1, Catalog.instance_variable_get(_1) ] }
    put(ROOT: root, ITEMS: File.join(root, "registry/items"), OUT: File.join(root, "public/r"), POETRY_ROOT: poetry)
    yield
  ensure
    put(places)
    read.each { |name, value| Catalog.instance_variable_set(name, value) }
  end

  def put(places)
    places.each do |name, value|
      Catalog.send(:remove_const, name)
      Catalog.const_set(name, value)
    end
    [ Catalog, *%i[PoetryReach GroundReach DrawnReach].filter_map { Object.const_get(_1) if Object.const_defined?(_1) } ].each do |reader|
      reader.instance_variables.each { reader.remove_instance_variable(_1) }
    end
  end
end
