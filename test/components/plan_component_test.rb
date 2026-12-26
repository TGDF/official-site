# frozen_string_literal: true

require "test_helper"

class PlanComponentTest < ViewComponent::TestCase
  test "shows the plan with its action" do
    render_inline(PlanComponent.new(plan: Plan.new(name: "志工招募", content: "<p>Join us</p>", button_label: "報名",
                                                   button_target: "https://form.example")))

    assert_selector "h3", text: "志工招募"
    assert_text "Join us"
    assert_link "報名", href: "https://form.example"
  end

  test "leaves out the description and the action a plan does not have" do
    render_inline(PlanComponent.new(plan: Plan.new(name: "志工招募")))

    assert_selector "h3", text: "志工招募"
    assert_no_selector "a, button"
    assert_no_selector ".prose"
  end

  test "renders nothing without a name" do
    render_inline(PlanComponent.new(plan: Plan.new))

    assert_no_selector "article"
  end
end
