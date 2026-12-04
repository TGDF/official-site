# frozen_string_literal: true

class Day < ApplicationRecord
  acts_as_tenant :site

  has_many :times, class_name: "AgendaTime", inverse_of: :day,
                   dependent: :destroy, foreign_key: :day_id
  has_many :slots, dependent: :destroy

  validates :label, presence: true

  def name
    "#{label} (#{date})"
  end
end
