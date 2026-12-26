# frozen_string_literal: true

# The options of a year at a stage, for `Site.new` or `update!`.
module SectionStatuses
  # Every section closed but the home page, which takes proposals.
  def only_proposals
    Site::SECTION_STATUSES.to_h { |section, statuses| [ :"#{section}_status", statuses.include?(:closed) ? "closed" : "call_for_submissions" ] }
  end
end
