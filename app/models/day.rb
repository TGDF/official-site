# frozen_string_literal: true

class Day < ApplicationRecord
  acts_as_tenant :site

  has_many :slots, dependent: :destroy

  # The agenda: each day's slots with their rooms and the session each holds, with its speakers and tags.
  scope :with_schedule, -> { includes(slots: [ :slot_rooms, :rooms, { session: %i[speakers tags] } ]).strict_loading }

  validates :label, presence: true

  def name
    "#{label} (#{date})"
  end
end
