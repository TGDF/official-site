# frozen_string_literal: true

class Day < ApplicationRecord
  acts_as_tenant :site

  has_many :slots, dependent: :destroy

  # The agenda: each day's slots with their rooms and the session each holds, with its tags and its
  # speakers and their pictures.
  scope :with_schedule, -> { includes(slots: [ :slot_rooms, :rooms, { session: [ :tags, { speakers: { avatar_attachment: :blob } } ] } ]).order(:date, :id).strict_loading }

  validates :label, presence: true

  # Its slots in the order they run, those that start together by their first room.
  def timetable = slots.sort_by { |slot| [ slot.starts_at, slot.rooms.map(&:order).min || 0 ] }

  def name
    "#{label} (#{date})"
  end
end
