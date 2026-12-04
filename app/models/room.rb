# frozen_string_literal: true

class Room < ApplicationRecord
  acts_as_tenant :site

  has_many :sessions, dependent: :nullify

  validates :name, presence: true
  # A room's order is its column in the schedule; two rooms in one column leave
  # no answer to which rooms sit side by side.
  validates_uniqueness_to_tenant :order

  default_scope -> { order(order: :asc) }
end
