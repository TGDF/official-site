# frozen_string_literal: true

class SessionTagging < ApplicationRecord
  acts_as_tenant :site

  belongs_to :session, inverse_of: :taggings
  belongs_to :tag, inverse_of: :taggings
end
