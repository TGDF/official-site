# frozen_string_literal: true

class Site < ApplicationRecord
  include HasImageAttachment

  translates :name
  translates :description, :indie_space_description, backend: RichTextBackend
  has_rich_text :cfp_description

  has_one_image :logo, variants: ImageVariants::SITE_LOGO, default: "logo.png"
  has_one_image :figure, variants: ImageVariants::SITE_FIGURE, default: "about/about-img.jpg"

  SiteOption.each do |option|
    store_attribute :options, option[:name], option[:type]
  end

  # The front theme's colour slots a site may set (docs/design-system.md#themes), each a hex colour
  # as the admin's colour picker writes it.
  THEME_COLORS = SiteOption.names_in(:theme).freeze
  COLOR = /\A#(?:\h{3}|\h{6})\z/

  validates :name, :domain, presence: true
  validates(*THEME_COLORS, format: { with: COLOR }, allow_blank: true)
  validates :domain, format: /\A[a-z0-9]+([-.]{1}[a-z0-9]+)*\.[a-z]+\z/ix, uniqueness: true

  scope :recent, -> { order(updated_at: :desc) }
  default_scope -> { order(created_at: :desc) }

  # The parts of a year's site that its options open, close or turn into a call for proposals.
  SECTIONS = %i[home news speakers agenda sponsors tickets indie_spaces night_market code_of_conduct].freeze

  # Whether the year shows a section to the public. The navigation, the pages, their Markdown, the MCP
  # tools and the sitemap all ask this, so a closed section is hidden from every one of them.
  def open?(section)
    case section
    when :home, :code_of_conduct then true
    when :news, :speakers, :agenda, :sponsors, :tickets then !cfp_only_mode?
    when :indie_spaces then !cfp_only_mode? && !indie_space_disabled?
    when :night_market then !cfp_only_mode? && night_market_enabled?
    else raise ArgumentError, "Unknown section #{section.inspect}"
    end
  end

  # Whether an open section shows the year's call for proposals in place of its own content.
  def calls_for_proposals?(section)
    case section
    when :home then cfp_only_mode?
    when :agenda then cfp_on_agenda_mode?
    when *SECTIONS then false
    else raise ArgumentError, "Unknown section #{section.inspect}"
    end
  end

  # Where the year sells its tickets: nowhere while the section is closed or once the event streams.
  def ticket_sale_url
    ticket_buy_link.presence if open?(:tickets) && !streaming_enabled?
  end

  # The crop of a slide at a size, on the front and in the admin alike: 2:1, or the ratio the key
  # visuals of the years before it are drawn at.
  def slider_variant(size = :large)
    slider_two_to_one? ? size : :"legacy_#{size}"
  end

  # The theme slots this site sets, as `{ "brand" => "#fb2c36" }`.
  def palette
    THEME_COLORS.filter_map do |name|
      color = public_send(name)
      [ name.to_s.delete_prefix("theme_").dasherize, color ] if color.present?
    end.to_h
  end
end
