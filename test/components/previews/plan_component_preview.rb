# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 460px
# A participation plan in the home page's plan section: its name, description and sign-up button.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb
class PlanComponentPreview < ViewComponent::Preview
  # A plan with its description and button.
  def default
    render_on_strip(Plan.new(name: "參與方案", content: "<p>Join as a volunteer.</p>", button_label: "立即報名", button_target: "#"))
  end

  # A plan whose description holds a list and a link, shown as the plan's rich text is set on the strip.
  def formatted
    content = "<p>志工分為兩組：</p><ul><li>報到組</li><li>場務組</li></ul><p>詳見<a href='#'>志工說明</a>。</p>"
    render_on_strip(Plan.new(name: "志工", content:, button_label: "立即報名", button_target: "#"))
  end

  private

  def render_on_strip(plan)
    render_with_template(template: "plan_component_preview/on_strip", locals: { plan: })
  end
end
