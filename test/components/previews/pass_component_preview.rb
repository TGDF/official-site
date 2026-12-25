# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 460px
# A ticket type in the ticket section: its name, price, description, terms and buy button.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/plan_list_component.rb
class PassComponentPreview < ViewComponent::Preview
  # Regular prices, with no early bird offer.
  def default
    render_on_strip(site)
  end

  # During the early bird offer: the name says so, the early price shows, and the offer's deadline follows.
  def early_bird
    render_on_strip(site(ticket_early_bird_due_to: 1.month.from_now))
  end

  # After the early bird offer: the regular price shows, and the past deadline stays.
  def early_bird_ended
    render_on_strip(site(ticket_early_bird_due_to: 1.month.ago))
  end

  private

  def site(**options)
    Site.new(ticket_personal_price: 2400, ticket_group_price: 2100, ticket_student_price: 1200,
             ticket_early_personal_price: 1800, ticket_early_group_price: 1600, ticket_early_student_price: 900,
             ticket_buy_link: "#", **options)
  end

  def render_on_strip(site)
    render_with_template(template: "pass_component_preview/on_strip", locals: { plan: "personal", site: })
  end
end
