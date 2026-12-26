# frozen_string_literal: true

require "test_helper"

class SpeakerItemComponentTest < ViewComponent::TestCase
  test "links the speaker name" do
    render_speaker create_speaker("詹承翰")

    assert_link "詹承翰"
  end

  test "fills the card's width with the avatar" do
    render_speaker create_speaker("詹承翰")

    assert_selector "img.w-full[width='384'][height='384']"
  end

  test "stretches its one link, the name, over the card" do
    render_speaker create_speaker("詹承翰")

    assert_selector "article.relative a", count: 1
    assert_selector "a[data-stretched]", text: "詹承翰"
  end

  test "shows the given speaker title" do
    render_speaker create_speaker("詹承翰", title: "唯晶科技 創辦人暨執行長")

    assert_text "唯晶科技 創辦人暨執行長"
  end

  test "leaves out the title a speaker does not have" do
    render_speaker create_speaker("詹承翰")

    assert_no_selector "article hr"
  end

  private

  def create_speaker(name, title: nil)
    Speaker.create!(name:, title:, slug: "component-speaker", description: "<p>講者介紹</p>",
                    avatar: fixture_file_upload("Aotoki.jpg"))
  end

  def render_speaker(speaker)
    with_request_url("/") { render_inline(SpeakerItemComponent.new(speaker:)) }
  end
end
