# frozen_string_literal: true

require "test_helper"

class ProposalFormComponentTest < ViewComponent::TestCase
  SRC = "https://form.jotform.me/91287937269474"

  test "embeds the proposal form" do
    render_form(src: SRC)

    assert_selector "#proposal iframe#JotFormIFrame[src='#{SRC}'][scrolling=no][style='--embed-height: 539px']"
  end

  test "shows the given description" do
    render_form(src: SRC, description: "Hello World")

    assert_text "Hello World"
  end

  test "names the form with a heading" do
    render_form(src: SRC)

    assert_selector "#proposal h2", text: "講者投稿"
  end

  private

  def render_form(**options)
    with_request_url("/") { render_inline(ProposalFormComponent.new(**options)) }
  end
end
