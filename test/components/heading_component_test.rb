# frozen_string_literal: true

require "test_helper"

class HeadingComponentTest < ViewComponent::TestCase
  test "renders the heading in semibold" do
    render_inline(HeadingComponent.new(text: "About Taipei Game Developer Forum"))

    assert_selector ".font-semibold"
  end
end
