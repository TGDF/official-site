# frozen_string_literal: true

require "test_helper"

class FooterComponentTest < ViewComponent::TestCase
  test "credits the forum for the current year" do
    render_inline(FooterComponent.new)

    assert_selector "footer", text: "Copyright © #{Date.current.year}"
    assert_text "台北遊戲開發者論壇"
  end

  test "places itself below the page with the shell's footer margin" do
    render_inline(FooterComponent.new)

    assert_equal look(:text, tone: :subtle, align: :center, class: look(:shell, :footer)).split.sort, page.find("footer")[:class].split.sort
  end

  private

  # The classes the registry gives a look, as the component asks for them.
  def look(...) = ApplicationController.helpers.look(...)
end
