# frozen_string_literal: true

# A place in the schedule: a day, a time range and the rooms it occupies. It
# shows its session, or its title when it holds a break; a slot with neither is
# kept for something not yet decided.
class Slot < ApplicationRecord
  acts_as_tenant :site

  translates :title

  belongs_to :day
  has_many :slot_rooms, dependent: :delete_all
  has_many :rooms, through: :slot_rooms
  has_one :session, dependent: :nullify

  validates :starts_at, :ends_at, presence: true
  validate :ends_after_start
  validate :rooms_side_by_side
  validate :rooms_free
  validate :session_unscheduled

  # Rooms and the session are kept until the slot saves, so the slot is checked
  # with them and the rows only change once it is valid.
  attr_writer :room_ids, :session_id

  before_save :release_rooms
  after_save :occupy_rooms, :hold_session

  scope :in_schedule, -> { includes(:day, :rooms, session: %i[speakers tags]).order(:starts_at, :ends_at, :id) }

  def room_ids = @room_ids ? Array(@room_ids).compact_blank.map(&:to_i) : slot_rooms.map(&:room_id)
  def session_id = @session_id.nil? ? session&.id : @session_id.presence&.to_i

  def heading = session&.subject.presence || title.presence

  # Names a slot holding neither a session nor a title, so admin can tell it apart.
  def period_label = "#{day&.label} - #{clock(starts_at)} ~ #{clock(ends_at)}"

  def name = heading || period_label

  def period = "#{clock(starts_at)} - #{clock(ends_at)}"

  # Another editor may take a room between the check and the write; the database
  # refuses it, and the form says so instead of failing.
  def save(**)
    super
  rescue ActiveRecord::ExclusionViolation
    errors.add(:room_ids, :taken_meanwhile)
    false
  end

  private

  def clock(time) = time&.strftime("%H:%M")

  def ends_after_start
    return if starts_at.blank? || ends_at.blank? || ends_at > starts_at

    errors.add(:ends_at, :after_start)
  end

  # A slot spans neighbouring columns of the schedule, which follow the rooms' order.
  def rooms_side_by_side
    return errors.add(:room_ids, :blank) if room_ids.empty?

    positions = room_ids.map { |id| Room.ids.index(id) }
    return errors.add(:room_ids, :invalid) if positions.include?(nil)

    errors.add(:room_ids, :not_side_by_side) unless positions.sort.each_cons(2).all? { |a, b| b == a + 1 }
  end

  def rooms_free
    return if errors.any? || day_id.blank?

    conflict = SlotRoom.includes(:room, slot: %i[day session])
                       .where(day_id:, room_id: room_ids).where.not(slot_id: id)
                       .find_by("starts_at < ? AND ends_at > ?", ends_at, starts_at)
    return unless conflict

    errors.add(:room_ids, :taken, room: conflict.room.name, date: conflict.slot.day.date.strftime("%-m/%-d"),
                                  period: conflict.slot.period.sub(" - ", "–"), name: conflict.slot.name)
  end

  def session_unscheduled
    return if session_id.nil? || session_id == session&.id

    errors.add(:session_id, :taken) unless Session.where(id: session_id, slot_id: nil).exists?
  end

  # Rooms leaving the slot go before its time changes, so the move is checked
  # only against the rooms it keeps.
  def release_rooms
    slot_rooms.where.not(room_id: room_ids).delete_all if persisted?
  end

  def occupy_rooms
    (room_ids - slot_rooms.reload.map(&:room_id)).each { |room_id| slot_rooms.create!(room_id:) }
    slot_rooms.reset
  end

  def hold_session
    return if @session_id.nil?

    Session.where(slot_id: id).where.not(id: session_id).update_all(slot_id: nil)
    Session.where(id: session_id).update_all(slot_id: id) if session_id
    reload_session
  end
end
