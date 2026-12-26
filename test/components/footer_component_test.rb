# frozen_string_literal: true

require "test_helper"

class FooterComponentTest < ViewComponent::TestCase
  test "credits the forum for the current year" do
    render_footer

    assert_selector "footer", text: "Copyright © #{Date.current.year}"
    assert_text "台北遊戲開發者論壇"
  end

  test "links the pages the header shows, and leaves out a closed one" do
    render_footer({ name: "講者", path: "/speakers" }, { name: "議程表", path: "/agenda", visible: false })

    assert_equal %w[講者], page.all("nav[aria-label='網站頁面'] a").map(&:text)
  end

  test "has no list of pages without one" do
    render_footer

    assert_no_selector "nav"
  end

  private

  def render_footer(*items) = render_inline(FooterComponent.new(current_site: Site.new(name: "TGDF"), items:))
end
