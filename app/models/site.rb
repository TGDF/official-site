# frozen_string_literal: true

class Site < ApplicationRecord
  include HasImageAttachment

  translates :name
  translates :description, :indie_space_description, backend: RichTextBackend
  has_rich_text :cfp_description

  has_one_image :logo, variants: ImageVariants::SITE_LOGO, default: "logo.png"
  has_one_image :figure, variants: ImageVariants::SITE_FIGURE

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

  # The parts of a year's site an administrator opens, each with the statuses it can take, stored in the option
  # `<section>_status` (docs/multi-tenancy.md#site-sections). The home page never closes.
  SECTION_STATUSES = {
    home: %i[call_for_submissions open],
    agenda: %i[closed call_for_submissions to_be_announced open],
    speakers: %i[closed to_be_announced open],
    indie_spaces: %i[closed call_for_submissions open],
    night_market: %i[closed open],
    news: %i[closed open],
    sponsors: %i[closed open],
    tickets: %i[closed open]
  }.freeze
  SECTION_STATUSES.each { |section, statuses| validates :"#{section}_status", inclusion: { in: statuses.map(&:to_s) }, allow_blank: true }

  # Until it is set to a status it can take, a section is closed, and the home page is open.
  def section_status(section)
    return :open if section == :code_of_conduct

    statuses = SECTION_STATUSES.fetch(section) { raise ArgumentError, "Unknown section #{section.inspect}" }
    set = public_send(:"#{section}_status")
    statuses.find { |status| status.to_s == set } || (statuses.include?(:closed) ? :closed : :open)
  end

  # Whether the year shows a section to the public. The navigation, the pages, their Markdown, the MCP
  # tools and the sitemap all ask this, so a closed section is hidden from every one of them.
  def open?(section) = section_status(section) != :closed

  # Whether an open section takes entries, proposals or indie games, in place of its own content.
  def calls_for_submissions?(section) = section_status(section) == :call_for_submissions

  # Whether what a section holds may show, on its own page and wherever another page names it. An agenda taking
  # proposals has no page of its own to show, but a speaker's page may tell when they speak.
  def announced?(section) = %i[closed to_be_announced].exclude?(section_status(section))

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
