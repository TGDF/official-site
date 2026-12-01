# frozen_string_literal: true

class Plan < ApplicationRecord
  acts_as_tenant :site

  translates :name, :button_label, :button_target
  translates :content, backend: Mobility::Backends::ActiveRecord::RichText

  validates :name, presence: true

  scope :ordered, -> { order(order: :asc) }
end
