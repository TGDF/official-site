# frozen_string_literal: true

class AdminUser < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable,
         :rememberable, :trackable, :validatable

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
