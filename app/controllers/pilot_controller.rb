# frozen_string_literal: true

# The pilot host's pages: every item's demo on one page, the way a host
# app would render it, and each demo alone on a page of its own, which is
# what script/screenshot_registry captures. A demo lives with its item,
# at registry/items/<name>/demo.html.erb.
class PilotController < ApplicationController
  ITEMS = Rails.root.join("registry/items")
  # How wide a demo's frame is: a block or a restyle is a page section, a component
  # sits in a column.
  WIDTHS = { "registry:block" => "max-w-6xl", "registry:style" => "max-w-6xl" }.freeze

  prepend_view_path ITEMS

  # GET /
  def index
    @names = names
  end

  # GET /items/:name
  def show
    @name = params[:name]
    raise ActionController::RoutingError, "no item named #{@name}" unless names.include?(@name)

    type = YAML.safe_load_file(ITEMS.join(@name, "item.yml")).fetch("type", "registry:component")
    @width = WIDTHS.fetch(type, "max-w-2xl")
    @scripts = ItemScripts.new(@name)
  end

  # GET /items/:name/together?document=KEY
  # An item's page on one shared document (registry/items/<name>/together.html.erb),
  # which its probe opens in two browsers. The record is a yrby document row named
  # for the item and the key the probe picks, so each run starts empty.
  def together
    @name = params[:name]
    page = ITEMS.join(@name, "together.html.erb")
    raise ActionController::RoutingError, "no together page for #{@name}" unless page.file? && defined?(Y::Document)

    @record = Y::Document.find_or_create_by!(key: "pilot/#{@name}/#{params.require(:document)}")
    @scripts = ItemScripts.new(@name)
  end

  # PATCH /items/:name/move
  # A demo's own form, answered. The host keeps nothing: a demo that lets a
  # person move something carries what it shows in the addresses it renders,
  # reads the request's params as it is rendered again, and is morphed into
  # its frame. A form sent with no JavaScript is sent on to the item's page
  # with the same params, where the demo reads them the same way.
  def move
    show
    respond_to do |format|
      format.turbo_stream do
        frame = render_to_string(template: "pilot/show", layout: false, formats: [ :html ])
        render turbo_stream: turbo_stream.replace("demo", html: frame, method: :morph)
      end
      format.html { redirect_to item_path(@name, **carried), status: :see_other }
    end
  end

  private

  # The items that carry a demo, by name.
  def names
    ITEMS.glob("*/demo.html.erb").map { |path| path.dirname.basename.to_s }.sort
  end

  # What a move's request says, for the item's page to read: the address's
  # own params and the form's, without the ones Rails adds to every form.
  def carried
    request.query_parameters.merge(request.request_parameters).except("authenticity_token", "_method").symbolize_keys
  end
end
