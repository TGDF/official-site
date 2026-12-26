# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# The home page's plan section: the ticket types, the streaming tracks, or the site's own plans.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb
class PlanListComponentPreview < ViewComponent::Preview
  # A pass for each ticket type; while the event streams, a card for each stream takes their place.
  def default
    render(PlanListComponent.new(site: site))
  end

  # A year with neither plans nor prices yet.
  def empty
    render(PlanListComponent.new(site: Site.new))
  end

  # A site with its own plans, which replace the tickets.
  def participate
    plans = [
      Plan.new(name: "志工", content: "<p>Join as a volunteer.</p>", button_label: "立即報名", button_target: "#"),
      Plan.new(name: "講者", content: "<p>Share your work on stage.</p>", button_label: "投稿", button_target: "#")
    ]
    render_with_template(locals: { site:, plans: })
  end

  private

  def site
    Site.new(ticket_personal_price: 2400, ticket_group_price: 2100, ticket_student_price: 1200, ticket_buy_link: "#")
  end
end
