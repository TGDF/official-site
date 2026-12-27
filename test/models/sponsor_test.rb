# frozen_string_literal: true

require "test_helper"

class SponsorTest < ActiveSupport::TestCase
  test "belongs to a level" do
    level = sponsor_levels(:platinum)

    assert_equal level, Sponsor.new(level:).level

    sponsor = Sponsor.new(level: nil)
    assert_not sponsor.valid?
    assert_includes sponsor.errors[:level], sponsor.errors.generate_message(:level, :required)
  end

  test "lists the partners level by level, whatever their own order" do
    levels = [ 2, 1 ].map { |order| SponsorLevel.create!(name: "Level #{order}", order:) }
    Sponsor.delete_all
    partners = { "Silver" => [ levels[0], 1 ], "Diamond" => [ levels[1], 3 ], "Second diamond" => [ levels[1], 4 ] }
    partners.each { |name, (level, order)| Sponsor.create!(name:, level:, order:, logo: fixture_file_upload("TGDF.png")) }

    assert_equal [ "Diamond", "Second diamond", "Silver" ], Sponsor.by_level.map(&:name)
  end

  test "keeps the whole logo, whatever its ratio" do
    tall = Vips::Image.black(100, 400, bands: 3).pngsave_buffer
    sponsor = Sponsor.create!(name: "Tall", level: sponsor_levels(:platinum), logo: { io: StringIO.new(tall), filename: "tall.png" })
    drawn = Vips::Image.new_from_buffer(sponsor.logo.variant(:v1).processed.download, "")

    assert_equal [ 288, 128 ], drawn.size
    assert_equal [ 0, 255 ], [ drawn.getpoint(144, 2).first, drawn.getpoint(2, 64).first ]
  end

  test "requires a name" do
    sponsor = Sponsor.new(name: nil)

    assert_not sponsor.valid?
    assert sponsor.errors.added?(:name, :blank)
  end

  test "requires a logo" do
    sponsor = Sponsor.new(logo: nil)

    assert_not sponsor.valid?
    assert sponsor.errors.added?(:logo, :blank)
  end
end
