# frozen_string_literal: true

require "test_helper"

class SiteTest < ActiveSupport::TestCase
  test "requires a name" do
    site = Site.new(name: nil)

    assert_not site.valid?
    assert site.errors.added?(:name, :blank)
  end

  test "requires a domain" do
    [ "", nil ].each do |domain|
      site = Site.new(domain:)

      assert_not site.valid?
      assert site.errors.added?(:domain, :blank)
    end
  end

  test "allows a domain name as the domain" do
    assert_empty errors_for(domain: "tgdf.tw")
  end

  test "refuses a domain starting with a hyphen" do
    assert_not_empty errors_for(domain: "-other.tgdf.tw")
  end

  test "requires a unique domain" do
    existing = sites(:other)

    duplicate = Site.new(domain: existing.domain)
    duplicate.validate
    assert duplicate.errors.added?(:domain, :taken, value: existing.domain)

    swapcased = Site.new(domain: existing.domain.swapcase)
    swapcased.validate
    assert_not swapcased.errors.added?(:domain, :taken, value: existing.domain.swapcase)
  end

  test "destroy removes the rows of its year" do
    other = create_years

    assert_changes -> { rows_of(other) }, to: 0 do
      other.destroy!
    end
  end

  test "destroy leaves the rows of other years" do
    other = create_years

    assert_no_changes -> { rows_of(sites(:main)) } do
      other.destroy!
    end
  end


  test "accepts a hex colour for a theme slot" do
    [ "#fff", "#e11d48", "#FB2C36" ].each do |color|
      assert_empty errors_for(theme_brand: color), color
    end
  end

  test "refuses a theme colour that could carry other CSS" do
    [ "red", "#e11d48; color: red", "#e11d4", "url(x)", "oklch(0.637 0.237 25.331)" ].each do |color|
      assert_not_empty errors_for(theme_brand: color), color
    end
  end

  test "leaves a theme slot it does not set out of its palette" do
    site = Site.new(theme_brand: "#fb2c36", theme_on_brand: "", theme_secondary_foreground: "#fff")

    assert_equal({ "brand" => "#fb2c36", "secondary-foreground" => "#fff" }, site.palette)
  end

  test "opens every section but the night market by default" do
    site = Site.new

    assert_equal %i[home news speakers agenda sponsors tickets indie_spaces code_of_conduct], opened(site)
  end

  test "opens only the home page and the code of conduct while the year only calls for proposals" do
    site = Site.new(cfp_only_mode: true, night_market_enabled: true)

    assert_equal %i[home code_of_conduct], opened(site)
  end

  test "closes the indie space it disables and opens the night market it enables" do
    site = Site.new(indie_space_disabled: true, night_market_enabled: true)

    assert_not site.open?(:indie_spaces)
    assert site.open?(:night_market)
  end

  test "calls for proposals on the home page or the agenda as its options say" do
    assert_empty proposing(Site.new)
    assert_equal %i[home], proposing(Site.new(cfp_only_mode: true))
    assert_equal %i[agenda], proposing(Site.new(cfp_on_agenda_mode: true))
  end

  test "refuses a section it does not know" do
    assert_raises(ArgumentError) { Site.new.open?(:tikcets) }
    assert_raises(ArgumentError) { Site.new.calls_for_proposals?(:tikcets) }
  end

  private

  def opened(site) = Site::SECTIONS.select { |section| site.open?(section) }

  def proposing(site) = Site::SECTIONS.select { |section| site.calls_for_proposals?(section) }

  # The errors the attribute gets when it holds the value.
  def errors_for(**attributes)
    attribute, = attributes.keys
    Site.new(attributes).tap(&:validate).errors[attribute]
  end

  # Gives the main site and another site the data of a year; returns the other site.
  def create_years
    year_data
    Site.create!(name: "Next Year", domain: "next-year.example.localhost")
        .tap { |other| ActsAsTenant.with_tenant(other) { year_data } }
  end

  def year_data
    day = Day.create!(label: "Day 1", date: Time.zone.now)
    session = Session.create!(subject: "年度議程", description: "<p>議程介紹</p>")
    Slot.create!(day:, starts_at: "10:00", ends_at: "11:00", room_ids: [ Room.create!(name: "年度場地", order: 1).id ],
                 session_id: session.id)
    speaker = Speaker.create!(name: "年度講者", slug: "year-speaker", description: "<p>簡介</p>",
                              avatar: fixture_file_upload("Aotoki.jpg"))
    SessionSpeaker.create!(session: session, speaker:)
    Sponsor.create!(name: "年度夥伴", logo: fixture_file_upload("TGDF.png"),
                    level: SponsorLevel.create!(name: "年度等級"))
    News.create!(title: "年度消息", slug: "year-news", content: "<p>內容</p>", author: admin_users(:admin),
                 thumbnail: fixture_file_upload("TGDF.png"))
  end

  def rows_of(site)
    [ Session, Slot, SlotRoom, Room, Day, SessionSpeaker, Speaker, Sponsor, SponsorLevel, News ]
      .sum { |model| ActsAsTenant.without_tenant { model.where(site:).count } }
  end

  test "sells tickets until the section closes or the event streams" do
    site = Site.new(ticket_buy_link: "https://ticket.example")

    assert_equal "https://ticket.example", site.ticket_sale_url
    assert_nil Site.new(ticket_buy_link: site.ticket_buy_link, cfp_only_mode: true).ticket_sale_url
    assert_nil Site.new(ticket_buy_link: site.ticket_buy_link, streaming_enabled: true).ticket_sale_url
    assert_nil Site.new.ticket_sale_url
  end
end
