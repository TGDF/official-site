# frozen_string_literal: true

# @display theme front
class PlanListComponentPreview < ViewComponent::Preview
  def default
    render(PlanListComponent.new(site: Site.new(name: "TGDF", domain: "preview.localhost", ticket_personal_price: 2400, ticket_group_price: 2100, ticket_student_price: 1200, ticket_buy_link: "#")))
  end
end
