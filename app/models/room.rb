# frozen_string_literal: true

class Room < ApplicationRecord
  acts_as_tenant :site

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

  # Moves the room to a column, counted from zero, and closes up the others around it. The order
  # is unique, so every room steps aside to a free value before taking its new one. A slot across
  # rooms must stay side by side, so a move that would split one is refused.
  def move_to(position)
    columns = self.class.where.not(id:).to_a.insert(position.clamp(0, self.class.count - 1), self)
    split = Slot.where(id: SlotRoom.group(:slot_id).having("count(*) > 1").select(:slot_id)).includes(:slot_rooms, :day, :session)
                .reject { |slot| side_by_side?(slot.slot_rooms.map { |slot_room| columns.index { |room| room.id == slot_room.room_id } }) }
    if split.any?
      errors.add(:order, :splits_slots, slots: split.map(&:name).to_sentence)
      return false
    end

    transaction do
      self.class.where(id: columns.map(&:id)).update_all('"order" = -"order" - 1')
      columns.each.with_index(1) { |room, order| room.update_columns(order:) }
    end
    true
  end

  private

  def side_by_side?(columns) = columns.sort.each_cons(2).all? { |a, b| b == a + 1 }
end
