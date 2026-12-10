# frozen_string_literal: true

# A year that lists plans offers those; one without plans sells the passes its site options price.
class TicketsQuery
  def plans = Plan.ordered.with_rich_text_translations
end
