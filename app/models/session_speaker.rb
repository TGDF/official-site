# frozen_string_literal: true

class SessionSpeaker < ApplicationRecord
  acts_as_tenant :site

  belongs_to :session
  belongs_to :speaker
end
