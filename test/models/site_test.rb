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
    existing = create(:site)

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

  # The errors the attribute gets when it holds the value, as shoulda's allow_value reads them.
  def errors_for(**attributes)
    attribute, = attributes.keys
    Site.new(attributes).tap(&:validate).errors[attribute]
  end

  # Gives the main site and another site the data of a year; returns the other site.
  def create_years
    year_data
    create(:site).tap { |other| ActsAsTenant.with_tenant(other) { year_data } }
  end

  def year_data
    agenda = create(:agenda, time: create(:agenda_time))
    create(:agendas_speaker, agenda:)
    create(:sponsor)
    create(:news)
  end

  def rows_of(site)
    [ Agenda, AgendaTime, AgendaDay, AgendasSpeaker, Speaker, Sponsor, SponsorLevel, News ]
      .sum { |model| ActsAsTenant.without_tenant { model.where(site:).count } }
  end
end
