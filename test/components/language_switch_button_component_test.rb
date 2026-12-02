# frozen_string_literal: true

require "test_helper"

class LanguageSwitchButtonComponentTest < ViewComponent::TestCase
  test "links to English without a locale" do
    render_button(nil)

    assert_link "English", href: "/en"
  end

  test "links to Traditional Chinese when the locale is en" do
    render_button(:en)

    assert_link "繁體中文", href: "/zh-TW"
  end

  private

  def render_button(locale)
    with_request_url("/") { render_inline(LanguageSwitchButtonComponent.new(current_locale: locale)) }
  end
end
