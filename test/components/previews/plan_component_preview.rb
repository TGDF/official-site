# frozen_string_literal: true

# @display theme front
class PlanComponentPreview < ViewComponent::Preview
  def default
    render_with_template(locals: { plan: Plan.new(name: "參與方案", content: "<p>Join as a volunteer.</p>", button_label: "立即報名", button_target: "#") })
  end
end
