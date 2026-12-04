# frozen_string_literal: true

class Tag < ApplicationRecord
  # One vocabulary shared by every year: a tag belongs to no site, so no tenant
  # scope may hide it.
  translates :name

  has_many :taggings, class_name: "SessionTagging", dependent: :destroy
  has_many :sessions, through: :taggings
end
