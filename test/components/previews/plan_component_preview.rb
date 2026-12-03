# frozen_string_literal: true

# @display theme front
# A participation plan in the home page's plan section: its name, description and sign-up button.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb
class PlanComponentPreview < ViewComponent::Preview
  # A plan with its description and button.
  def default
    plan = Plan.new(name: "參與方案", content: "<p>Join as a volunteer.</p>", button_label: "立即報名", button_target: "#")
    render_with_template(template: "plan_component_preview/plan_list", locals: { plan: })
  end
end
