# frozen_string_literal: true

# @display theme front
class NavigationComponentPreview < ViewComponent::Preview
  def default
    render(NavigationComponent.new(current_site: Site.new(name: "TGDF", domain: "preview.localhost", ticket_personal_price: 2400, ticket_group_price: 2100, ticket_student_price: 1200, ticket_buy_link: "#"), current_locale: :"zh-TW")) do |navigation|
      navigation.with_primary_item(name: "講者", path: "/speakers")
      navigation.with_primary_item(name: "議程表", path: "/agenda")
    end
  end
end
