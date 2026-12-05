# frozen_string_literal: true

# @display theme front
# A ticket type in the ticket section: its name, price, description, terms and buy button.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/plan_list_component.rb
class PassComponentPreview < ViewComponent::Preview
  # Regular prices, with no early bird offer.
  # @param plan select {{ Settings.ticket.types }}
  def default(plan: "personal")
    render_in_plan_list(plan, site)
  end

  # During the early bird offer: the name says so, the early price shows, and the offer's deadline follows.
  # @param plan select {{ Settings.ticket.types }}
  def early_bird(plan: "personal")
    render_in_plan_list(plan, site(ticket_early_bird_due_to: 1.month.from_now))
  end

  # After the early bird offer: the regular price shows, and the past deadline stays.
  # @param plan select {{ Settings.ticket.types }}
  def early_bird_ended(plan: "personal")
    render_in_plan_list(plan, site(ticket_early_bird_due_to: 1.month.ago))
  end

  # A ticket type on the admin theme's band, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render_in_plan_list("personal", site)
  end

  private

  def site(**options)
    Site.new(ticket_personal_price: 2400, ticket_group_price: 2100, ticket_student_price: 1200,
             ticket_early_personal_price: 1800, ticket_early_group_price: 1600, ticket_early_student_price: 900,
             ticket_buy_link: "#", **options)
  end

  def render_in_plan_list(plan, site)
    render_with_template(template: "pass_component_preview/plan_list", locals: { plan:, site: })
  end
end
