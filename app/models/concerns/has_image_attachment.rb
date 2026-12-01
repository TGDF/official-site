# frozen_string_literal: true

module HasImageAttachment
  extend ActiveSupport::Concern

  class_methods do
    def has_one_image(field, variants: {}, default: nil, validates_presence: false)
      has_one_attached field do |attachable|
        variants.each { |name, transformations| attachable.variant name, **transformations }
      end

      attribute :"remove_#{field}", :boolean, default: false

      if validates_presence
        options = validates_presence.is_a?(Hash) ? validates_presence : {}
        # A pending removal counts as blank, so the admin form refuses to empty a
        # required image while still showing the stored one.
        validate(**options) do
          kept = public_send(field).attached? && !public_send(:"#{field}_marked_for_removal?")
          errors.add(field, :blank) unless kept
        end
      end

      # The default is an asset name, served while no image is attached.
      define_method(:"#{field}_url") do |variant = nil|
        image = public_send(field)
        next default unless image.attached?

        variant ? image.variant(variant) : image
      end

      # A file supplied in the same request is a replacement, not a removal, and wins.
      define_method(:"#{field}_marked_for_removal?") do
        public_send(:"remove_#{field}") && !public_send(field).attachment&.new_record?
      end

      # Removal stays pending until the save commits, so a rejected form or a
      # rolled-back save never destroys the only original.
      after_validation do
        next unless errors.empty?
        next unless public_send(:"#{field}_marked_for_removal?")

        (@pending_image_purges ||= Set.new) << field
      end

      after_commit do
        next unless @pending_image_purges&.delete?(field)

        public_send(:"remove_#{field}=", false)
        image = public_send(field)
        image.purge if image.attached?
      end
    end
  end
end
