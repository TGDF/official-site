# frozen_string_literal: true

class Slider < ApplicationRecord
  include HasTranslation
  include HasImageAttachment

  acts_as_tenant :site
  self.ignored_columns += %w[image]
  has_one_image :image, variants: ImageVariants::SLIDER, validates_presence: true

  enum :language, {
    'zh-TW': 0,
    en: 1
  }

  enum :page, {
    home: 0,
    indie_spaces: 1,
    night_market: 2
  }

  validates :language, presence: true
end
