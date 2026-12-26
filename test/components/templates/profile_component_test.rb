# frozen_string_literal: true

require "test_helper"

module Templates
  class ProfileComponentTest < ViewComponent::TestCase
    test "names the person with the page's h1 beside their picture" do
      render_inline(ProfileComponent.new(name: "Aotoki", title: "Developer", id: "speaker")) do |page|
        page.with_media { "Avatar" }
        "Bio"
      end

      assert_selector "section#speaker h1", text: "Aotoki"
      assert_selector "section#speaker", text: "Avatar"
      assert_selector "div:has(> h1) + div span", text: "Developer"
      assert_selector "section#speaker div.prose", text: "Bio"
    end

    test "lists the sessions under their title" do
      render_inline(ProfileComponent.new(name: "Aotoki")) do |page|
        page.with_sessions(title: "Aotoki 的議程", id: "sessions") { "Talk" }
      end

      assert_selector "section#sessions > div:has(h2) + div", text: "Talk"
      assert_selector "section#sessions h2", text: "Aotoki 的議程"
    end

    test "leaves out the sessions when none are given" do
      render_inline(ProfileComponent.new(name: "Aotoki"))

      assert_no_selector "section#sessions"
    end
  end
end
