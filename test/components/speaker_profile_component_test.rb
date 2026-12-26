# frozen_string_literal: true

require "test_helper"

class SpeakerProfileComponentTest < ViewComponent::TestCase
  test "names the speaker with the page's h1 beside their picture, title and description" do
    render_profile(title: "Developer")

    assert_selector "section#speaker h1", text: "Aotoki"
    assert_selector "section#speaker img[width='384']"
    assert_selector "div:has(> h1) + div span", text: "Developer"
    assert_selector "section#speaker div.prose", text: "Bio"
  end

  test "leaves out the title a speaker does not have" do
    render_profile(title: nil)

    assert_no_selector "hr"
  end

  private

  def render_profile(**attributes)
    speaker = Speaker.create!(name: "Aotoki", slug: "aotoki", description: "<p>Bio</p>", avatar: fixture_file_upload("Aotoki.jpg"), **attributes)
    render_inline(SpeakerProfileComponent.new(speaker:, id: "speaker"))
  end
end
