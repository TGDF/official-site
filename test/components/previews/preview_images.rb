# frozen_string_literal: true

# Preview records are never saved, so their images are placeholders sized like the variant
# the component asks for, which keeps each preview's proportions those of the page.
module PreviewImages
  private

  def with_image(record, field)
    variants = record.class.reflect_on_attachment(field).named_variants
    record.tap do |r|
      r.define_singleton_method(:"#{field}_url") do |variant = nil|
        transformations = (variants[variant] || variants.values.first).transformations
        PreviewImages.placeholder(*transformations.values_at(:resize_to_fill, :resize_to_fit).compact.first)
      end
    end
  end

  def self.placeholder(width, height)
    svg = %(<svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}"><rect width="100%" height="100%" fill="#d1d5db"/></svg>)
    "data:image/svg+xml,#{ERB::Util.url_encode(svg)}"
  end
end
