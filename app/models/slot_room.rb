# frozen_string_literal: true

# One room a slot occupies. It carries a copy of its slot's day and time so the
# database can refuse two slots in one room at once; a composite foreign key
# keeps the copy equal to the slot.
class SlotRoom < ApplicationRecord
  acts_as_tenant :site

  belongs_to :slot
  belongs_to :room

  before_validation { self.day_id, self.starts_at, self.ends_at = slot.day_id, slot.starts_at, slot.ends_at }
end
