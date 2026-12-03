# frozen_string_literal: true

require "test_helper"

class SpeakerListItemComponentTest < ViewComponent::TestCase
  test "links the speaker name" do
    render_speaker create_speaker("詹承翰")

    assert_link "詹承翰"
  end

  test "links the speaker avatar" do
    render_speaker create_speaker("詹承翰")

    assert_selector "a > img"
  end

  test "fills the card's width with the avatar" do
    render_speaker create_speaker("詹承翰")

    assert_selector "img.w-full[width='270'][height='270']"
  end

  test "keeps the avatar link out of the tab order, leaving one link per speaker" do
    render_speaker create_speaker("詹承翰")

    assert_selector "a[tabindex='-1'][aria-hidden='true'] > img"
  end

  test "shows the given speaker title" do
    render_speaker create_speaker("詹承翰", title: "唯晶科技 創辦人暨執行長")

    assert_text "唯晶科技 創辦人暨執行長"
  end

  test "leaves out the title a speaker does not have" do
    render_speaker create_speaker("詹承翰")

    assert_no_selector "article span"
  end

  private

  def create_speaker(name, title: nil)
    Speaker.create!(name:, title:, slug: "component-speaker", description: "<p>講者介紹</p>",
                    avatar: fixture_file_upload("Aotoki.jpg"))
  end

  def render_speaker(speaker)
    with_request_url("/") { render_inline(SpeakerListItemComponent.new(speaker:)) }
  end
end
