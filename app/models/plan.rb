# frozen_string_literal: true

class Plan < ApplicationRecord
  acts_as_tenant :site

  translates :name, :button_label, :button_target
  translates :content, backend: RichTextBackend

  validates :name, presence: true

  scope :ordered, -> { order(order: :asc) }
end
