# frozen_string_literal: true

class Room < ApplicationRecord
  acts_as_tenant :site

  has_many :sessions, dependent: :nullify
  has_many :slot_rooms
  has_many :slots, through: :slot_rooms

  # Removing a room would silently change the published schedule, so a room any
  # slot occupies stays until those slots move.
  before_destroy(prepend: true) do
    next if slots.none?

    errors.add(:slots, :occupied, slots: slots.includes(:day, :session).map(&:name).to_sentence)
    throw :abort
  end

  validates :name, presence: true
  # A room's order is its column in the schedule; two rooms in one column leave
  # no answer to which rooms sit side by side.
  validates_uniqueness_to_tenant :order

  default_scope -> { order(order: :asc) }
end
