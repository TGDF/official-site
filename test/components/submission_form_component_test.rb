# frozen_string_literal: true

require "test_helper"

class SubmissionFormComponentTest < ViewComponent::TestCase
  SRC = "https://form.jotform.me/91287937269474"

  test "embeds the form" do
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

  test "takes the entries of the indie space as it takes proposals" do
    render_form(kind: :indie_game, src: SRC)

    assert_selector "#indie-game h2", text: "獨立遊戲報名"
    assert_selector "#indie-game iframe#JotFormIFrame[src='#{SRC}'][title='報名表單']"
  end

  test "says it is not open yet, in place of an empty frame, until there is a form" do
    { proposal: "投稿尚未開始", indie_game: "報名尚未開始" }.each do |kind, sentence|
      render_form(kind:, src: "")

      assert_selector "[data-empty]", text: sentence
      assert_no_selector "iframe"
    end
  end

  private

  def render_form(kind: :proposal, **options)
    with_request_url("/") { render_inline(SubmissionFormComponent.new(kind:, **options)) }
  end
end
