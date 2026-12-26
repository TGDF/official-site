# frozen_string_literal: true

module Admin
  class ProposalOptionsController < OptionsController
    self.options = %i[cfp_form_url cfp_description]
  end
end
