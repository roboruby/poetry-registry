# frozen_string_literal: true

require "test_helper"
require "tmpdir"

# The pilot host's answer to a demo's own form (PATCH items/:name/move), on
# an item made for the test: a demo that shows what the request said.
class PilotControllerMoveTest < ActionDispatch::IntegrationTest
  STREAM = "text/vnd.turbo-stream.html"

  setup do
    @items = Pathname(Dir.mktmpdir("pilot-items"))
    @items.join("pilot-move").mkpath
    @items.join("pilot-move/item.yml").write("type: registry:style\n")
    @items.join("pilot-move/demo.html.erb").write(<<~ERB)
      <p data-word><%= params[:word] %></p>
      <p data-position><%= params[:position] %></p>
    ERB
    @paths = PilotController.view_paths
    PilotController.prepend_view_path(@items)
  end

  teardown do
    PilotController.view_paths = @paths
    FileUtils.remove_entry(@items)
  end

  test "a move asked for as a stream is answered by the demo, rendered again with the request in reach and morphed into its frame" do
    on_the_made_item do
      patch "/items/pilot-move/move?word=budget", params: { position: "first" }, headers: { "Accept" => STREAM }
    end

    assert_response :success
    assert_equal STREAM, response.media_type
    stream = Nokogiri::HTML5.fragment(response.body).at_css("turbo-stream")

    assert_equal %w[replace morph demo], %w[action method target].map { stream[_1] }
    frame = Nokogiri::HTML5.fragment(stream.at_css("template").inner_html).at_css("#demo")

    assert_includes frame["class"].split, "max-w-6xl"
    assert_equal "budget", frame.at_css("[data-word]").text
    assert_equal "first", frame.at_css("[data-position]").text
  end

  test "a move sent as a plain form goes on to the item's page with what it said, and without what Rails adds to a form" do
    on_the_made_item do
      patch "/items/pilot-move/move?word=budget", params: { position: "first", authenticity_token: "token", _method: "patch" }

      assert_response :see_other
      assert_equal "/items/pilot-move?position=first&word=budget", URI(response.location).request_uri
      follow_redirect!
    end

    assert_response :success
    assert_equal "budget", css_select("#demo [data-word]").text
    assert_equal "first", css_select("#demo [data-position]").text
  end

  test "a move for an item the host holds no demo of is not found" do
    on_the_made_item { patch "/items/no-such-item/move", headers: { "Accept" => STREAM } }

    assert_response :not_found
  end

  test "the page of an item answers no write: only its move address does" do
    on_the_made_item { patch "/items/pilot-move" }

    assert_response :not_found
  end

  private

  # Runs the block with the made item as the host's only item.
  def on_the_made_item(&)
    stub_const(PilotController, :ITEMS, @items, &)
  end
end
