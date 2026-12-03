# frozen_string_literal: true

# @display theme front
class PassComponentPreview < ViewComponent::Preview
  # @param plan select { choices: [personal, group, student] }
  def default(plan: "personal")
    render_with_template(locals: { plan:, site: Site.new(name: "TGDF", domain: "preview.localhost", ticket_personal_price: 2400, ticket_group_price: 2100, ticket_student_price: 1200, ticket_buy_link: "#") })
  end
end
