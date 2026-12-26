# frozen_string_literal: true

class TicketsTool < ApplicationTool
  self.title = "Tickets"
  self.section = :tickets
  self.description = <<~TEXT.squish
    How to take part in a year of the Taipei Game Developers Forum: its passes with prices and the
    link to buy them, or, for a year that lists plans or streams instead, each of them and how to join it.
    Prices are in New Taiwan dollars. Use it before telling anyone what attending costs.
  TEXT

  def read(**)
    plans = with_tenant { Plan.ordered.with_rich_text_translations.to_a }
    render(partial: "pages/index/tickets", locals: { plans: })
  end
end
