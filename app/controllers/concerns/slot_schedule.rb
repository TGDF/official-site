# frozen_string_literal: true

# The schedule moves from time rows to slots behind the :slots flag, so turning
# it off brings the old schedule back without a deploy.
module SlotSchedule
  extend ActiveSupport::Concern

  FLAG = :slots

  def slot_schedule? = Flipper.enabled?(FLAG)

  included do
    helper_method :slot_schedule?
  end
end
