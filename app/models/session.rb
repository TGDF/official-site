# frozen_string_literal: true

class Session < ApplicationRecord
  acts_as_tenant :site

  translates :subject
  translates :description, backend: RichTextBackend

  has_many :session_speakers, dependent: :destroy
  has_many :speakers, through: :session_speakers

  has_many :taggings, class_name: "SessionTagging", dependent: :delete_all
  has_many :tags, through: :taggings

  belongs_to :slot, optional: true, inverse_of: :session

  default_scope -> { order(:id) }

  # What a session item shows: when and where it runs, who gives it, its tags and its description.
  DETAILS = [ :speakers, :tags, :rich_text_translations, { slot: %i[day rooms] } ].freeze
  scope :with_details, -> { includes(DETAILS).strict_loading }

  # The admin's list: each session with its speakers and the day and rooms of its slot.
  scope :with_schedule, -> { includes(:speakers, slot: %i[day rooms]).strict_loading }

  enum :language, {
    ZH: 1,
    EN: 2,
    JP: 3,
    KR: 4
  }

  enum :translated_language, {
    ZH: 1,
    EN: 2,
    JP: 3,
    KR: 4
  }, prefix: :translated

  enum :translated_type, {
    sentence: 1,
    synchronize: 2,
    subtitle: 3
  }, prefix: :translated

  validates :subject, :description, presence: true

  # Sorts sessions by when they run, those without a slot first.
  def schedule_order = slot ? [ 1, slot.day.date, slot.day_id, slot.starts_at, slot.ends_at, id ] : [ 0, id ]

  # A session counts as translated only when its translation targets a
  # different language than the original; same-language entries (e.g. a
  # Chinese talk marked as translated to Chinese) are treated as untranslated.
  def translated?
    translated_language.present? && translated_language != language
  end

  # The languages it can be followed in: the one it is given in, and the one it is translated into.
  def spoken_languages = [ language, (translated_language if translated?) ].compact

  def languages = spoken_languages.join(" → ")

  # Whether a reader of `locale` needs its languages told: it is interpreted, or not given in theirs.
  def foreign_to?(locale) = translated? || (language.present? && language != locale.to_s.first(2).upcase)
end
