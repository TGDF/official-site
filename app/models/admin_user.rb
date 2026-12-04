# frozen_string_literal: true

class AdminUser < ApplicationRecord
  # Administrators sign in with passkeys only, so no password can be guessed or reused.
  devise :passkey_authenticatable, :trackable

  # Devise ties each session to this salt; a new token signs the administrator out everywhere.
  has_secure_token :session_token

  # An enrollment link signs in once: signing in raises sign_in_count, and a reset
  # replaces session_token.
  generates_token_for :enrollment, expires_in: 24.hours do
    [ session_token, sign_in_count ]
  end

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: Devise.email_regexp }

  # Administrators are deactivated, never deleted, so every news keeps its author.
  has_many :news, as: :author, dependent: :restrict_with_error, inverse_of: :author

  scope :active, -> { where(deactivated_at: nil) }
  scope :super_admins, -> { where(super_admin: true) }

  validate :keeps_an_active_super_admin, on: :update

  # TODO: Add display name field
  def display_name
    email.split("@").first
  end

  def avatar(size: 100)
    hash = Digest::MD5.hexdigest(email)
    "https://www.gravatar.com/avatar/#{hash}?s=#{size}"
  end

  def authenticatable_salt = session_token

  # Ends every session and enrollment link, so a lost device or a leaked link is cut off.
  def reset_sign_in!
    transaction do
      webauthn_credentials.destroy_all
      regenerate_session_token
    end
  end

  def deactivated?
    deactivated_at.present?
  end

  def deactivate
    update(deactivated_at: Time.current)
  end

  def reactivate
    update(deactivated_at: nil)
  end

  # Devise asks on every request, so a deactivated administrator is signed out at the next one.
  def active_for_authentication?
    super && !deactivated?
  end

  def inactive_message
    deactivated? ? :deactivated : super
  end

  private

  def active_super_admin?
    super_admin? && !deactivated?
  end

  def keeps_an_active_super_admin
    was_active_super_admin = super_admin_was && deactivated_at_was.nil?
    return if !was_active_super_admin || active_super_admin?
    return if AdminUser.active.super_admins.where.not(id:).exists?

    errors.add(:super_admin, :last_one_active)
  end
end
