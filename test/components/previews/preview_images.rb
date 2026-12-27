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
        PreviewImages.placeholder(*transformations.values_at(:resize_to_fill, :resize_to_fit, :resize_and_pad).compact.first.first(2))
      end
    end
  end

  # A picture's hills and sun with its size, so it reads as an image and not as an empty box.
  def self.placeholder(width, height)
    svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}"><rect width="100%" height="100%" fill="#e5e7eb"/>
      <svg viewBox="0 0 120 80" width="100%" height="100%"><g fill="#9ca3af"><circle cx="82" cy="24" r="7"/><path d="M24 58 48 26 66 48 76 38 96 58Z"/></g>
      <text x="60" y="73" font-family="sans-serif" font-size="9" text-anchor="middle" fill="#6b7280">#{width} × #{height}</text></svg></svg>
    SVG
    "data:image/svg+xml,#{ERB::Util.url_encode(svg)}"
  end
end
