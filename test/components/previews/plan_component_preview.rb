# frozen_string_literal: true

# @display theme front
# A participation plan in the home page's plan section: its name, description and sign-up button.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb
class PlanComponentPreview < ViewComponent::Preview
  # A plan with its description and button.
  def default
    render_in_plan_list(Plan.new(name: "參與方案", content: "<p>Join as a volunteer.</p>", button_label: "立即報名", button_target: "#"))
  end

  # A plan whose description holds a list and a link, shown as the plan's rich text is set on the band.
  def formatted
    content = "<p>志工分為兩組：</p><ul><li>報到組</li><li>場務組</li></ul><p>詳見<a href='#'>志工說明</a>。</p>"
    render_in_plan_list(Plan.new(name: "志工", content:, button_label: "立即報名", button_target: "#"))
  end

  # A plan on the admin theme's band, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render_in_plan_list(Plan.new(name: "參與方案", content: "<p>Join as a volunteer.</p>", button_label: "立即報名", button_target: "#"))
  end

  private

  def render_in_plan_list(plan)
    render_with_template(template: "plan_component_preview/plan_list", locals: { plan: })
  end
end
