# frozen_string_literal: true

class Day < ApplicationRecord
  acts_as_tenant :site

  has_many :slots, dependent: :destroy

  # The agenda: each day's slots with their rooms and the session each holds, with its tags and its
  # speakers and their pictures.
  scope :with_schedule, -> { includes(slots: [ :slot_rooms, :rooms, { session: [ :tags, { speakers: { avatar_attachment: :blob } } ] } ]).strict_loading }

  validates :label, presence: true

  def name
    "#{label} (#{date})"
  end
end
