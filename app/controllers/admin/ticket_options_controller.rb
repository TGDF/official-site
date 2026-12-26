# frozen_string_literal: true

module Admin
  class TicketOptionsController < OptionsController
    self.options = %i[ticket streaming].flat_map { SiteOption.names_in(it) }
  end
end
