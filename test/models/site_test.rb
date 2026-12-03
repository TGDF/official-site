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

  test "requires a tenant name" do
    [ "", nil ].each do |tenant_name|
      site = Site.new(tenant_name:)

      assert_not site.valid?
      assert site.errors.added?(:tenant_name, :blank)
    end
  end

  test "allows a domain name as the domain" do
    assert_empty errors_for(domain: "tgdf.tw")
  end

  test "refuses a domain starting with a hyphen" do
    assert_not_empty errors_for(domain: "-other.tgdf.tw")
  end

  test "allows an underscored word as the tenant name" do
    assert_empty errors_for(tenant_name: "tgdf_tw")
  end

  test "refuses a dotted tenant name" do
    assert_not_empty errors_for(tenant_name: "tgdf.tw")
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

  private

  # The errors the attribute gets when it holds the value.
  def errors_for(**attributes)
    attribute, = attributes.keys
    Site.new(attributes).tap(&:validate).errors[attribute]
  end

  # Gives the main site and another site the data of a year; returns the other site.
  def create_years
    year_data
    Site.create!(name: "Next Year", domain: "next-year.example.localhost", tenant_name: "next_year")
        .tap { |other| ActsAsTenant.with_tenant(other) { year_data } }
  end

  def year_data
    day = AgendaDay.create!(label: "Day 1", date: Time.zone.now)
    time = AgendaTime.create!(day:, label: "Day 1 - 10:00", order: 1)
    agenda = Agenda.create!(subject: "年度議程", description: "<p>議程介紹</p>", time:)
    speaker = Speaker.create!(name: "年度講者", slug: "year-speaker", description: "<p>簡介</p>",
                              avatar: fixture_file_upload("Aotoki.jpg"))
    AgendasSpeaker.create!(agenda:, speaker:)
    Sponsor.create!(name: "年度夥伴", logo: fixture_file_upload("TGDF.png"),
                    level: SponsorLevel.create!(name: "年度等級"))
    News.create!(title: "年度消息", slug: "year-news", content: "<p>內容</p>", author: admin_users(:admin),
                 thumbnail: fixture_file_upload("TGDF.png"))
  end

  def rows_of(site)
    [ Agenda, AgendaTime, AgendaDay, AgendasSpeaker, Speaker, Sponsor, SponsorLevel, News ]
      .sum { |model| ActsAsTenant.without_tenant { model.where(site:).count } }
  end
end
