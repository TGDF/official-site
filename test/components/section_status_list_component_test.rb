# frozen_string_literal: true

require "test_helper"

class SectionStatusListComponentTest < ViewComponent::TestCase
  test "names each section's status, marked while it is open" do
    render_inline(SectionStatusListComponent.new(site: Site.new(speakers_status: "to_be_announced")))

    assert_equal %w[一般首頁 關閉 尚未公布 關閉 關閉 關閉 關閉 關閉], page.all("dd").map { |status| status.text.strip }
    assert_selector "div", text: /講者\s*尚未公布/
    open, closed = page.all("dd span").first(2).map { |status| status[:class] }

    assert_not_equal open, closed
    assert_link "變更", href: "/admin/section_statuses/edit"
  end
end
