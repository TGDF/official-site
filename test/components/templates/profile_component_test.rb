# frozen_string_literal: true

require "test_helper"

module Templates
  class ProfileComponentTest < ViewComponent::TestCase
    test "places the person above their sessions, under their title" do
      render_inline(ProfileComponent.new) do |page|
        page.with_sessions(title: "Aotoki 的議程", id: "sessions") { "Talk" }
        "Aotoki"
      end

      assert_selector "div:has(+ section#sessions)", text: "Aotoki"
      assert_selector "section#sessions > div:has(h2) + div", text: "Talk"
      assert_selector "section#sessions h2", text: "Aotoki 的議程"
    end

    test "leaves out the sessions when none are given" do
      render_inline(ProfileComponent.new) { "Aotoki" }

      assert_no_selector "section"
    end
  end
end
