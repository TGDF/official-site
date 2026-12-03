# frozen_string_literal: true

require "test_helper"

class FooterComponentTest < ViewComponent::TestCase
  test "credits the forum for the current year" do
    render_inline(FooterComponent.new)

    assert_selector "footer", text: "Copyright © #{Date.current.year}"
    assert_text "台北遊戲開發者論壇"
  end

  test "takes its placement from the caller" do
    render_inline(FooterComponent.new(class: "mt-12"))

    assert_selector "footer.mt-12.text-center"
  end
end
