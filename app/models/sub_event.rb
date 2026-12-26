# frozen_string_literal: true

# One event of a year, such as its in-person forum or its online sessions, as the home page announces it.
# Without a start date its date is undecided; without an end date it lasts one day.
class SubEvent < ApplicationRecord
  acts_as_tenant :site

  translates :name, :location

  validates :name, presence: true
  validates :starts_on, presence: true, if: :ends_on
  validates :ends_on, comparison: { greater_than_or_equal_to: :starts_on }, if: -> { starts_on && ends_on }

  scope :ordered, -> { order(:order, :id) }

  # The first and the last day with the text each is shown as; an end in the same month does not repeat
  # the month where the language leaves it out.
  def days
    return {} unless starts_on
    return { starts_on => I18n.l(starts_on, format: :month_day) } if ends_on.nil? || ends_on == starts_on

    ending = ends_on.all_month.cover?(starts_on) ? :same_month_day : :month_day
    { starts_on => I18n.l(starts_on, format: :month_day), ends_on => I18n.l(ends_on, format: ending) }
  end

  def period = days.values.join(" – ").presence || I18n.t("sub_events.undecided")
end
