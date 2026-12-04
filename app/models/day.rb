# frozen_string_literal: true

class Day < ApplicationRecord
  acts_as_tenant :site

  has_many :slots, dependent: :destroy

  validates :label, presence: true

  def name
    "#{label} (#{date})"
  end
end
