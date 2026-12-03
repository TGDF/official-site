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

  test "shows the given speaker title" do
    render_speaker create_speaker("詹承翰", title: "唯晶科技 創辦人暨執行長")

    assert_text "唯晶科技 創辦人暨執行長"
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
