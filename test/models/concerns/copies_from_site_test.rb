# frozen_string_literal: true

require "test_helper"

class CopiesFromSiteTest < ActiveSupport::TestCase
  setup { @source_site = sites(:other) }

  test "copies a speaker into the current site with every locale, its order and its avatar" do
    source = in_source { create_speaker(slug: "returning", order: 3) }

    copy = Speaker.copy_from(@source_site, [ source.id ]).sole.reload

    assert_equal sites(:main), copy.site
    assert_equal [ "returning", 3 ], [ copy.slug, copy.order ]
    assert_equal %w[回來的講者 Returning], %i[zh-TW en].map { |locale| Mobility.with_locale(locale) { copy.name } }
    assert_equal %w[中文簡介 English], %i[zh-TW en].map { |locale| Mobility.with_locale(locale) { copy.description.to_plain_text } }
    assert_equal source.avatar.blob, copy.avatar.blob
  end

  test "gives the copy its own rich text, so editing it leaves the source year alone" do
    source = in_source { create_speaker(slug: "returning") }
    copy = Speaker.copy_from(@source_site, [ source.id ]).sole

    copy.update!(description: "<p>今年的簡介</p>")

    assert_equal "中文簡介", source.reload.description.to_plain_text
  end

  test "saves none of the batch when one speaker's slug is taken this year" do
    fresh = in_source { create_speaker(slug: "fresh") }
    taken = in_source { create_speaker(slug: speakers(:speaker).slug) }

    assert_raises(ActiveRecord::RecordInvalid) { Speaker.copy_from(@source_site, [ fresh.id, taken.id ]) }
    assert_not Speaker.exists?(slug: "fresh")
  end

  test "copies only rows of the source site" do
    assert_empty Speaker.copy_from(@source_site, [ speakers(:speaker).id ])
  end

  test "places a copied sponsor in the level chosen for this year" do
    source = in_source do
      Sponsor.create!(name: "夥伴", url: "https://example.com", level: SponsorLevel.create!(name: "去年的等級"),
                      description: "<p>介紹</p>", logo: fixture_file_upload("TGDF.png"))
    end

    copy = Sponsor.copy_from(@source_site, [ source.id ], level: sponsor_levels(:platinum)).sole.reload

    assert_equal [ sites(:main), sponsor_levels(:platinum) ], [ copy.site, copy.level ]
    assert_equal [ "https://example.com", "介紹" ], [ copy.url, copy.description.to_plain_text ]
    assert_equal source.logo.blob, copy.logo.blob
  end

  private

  def in_source(&) = ActsAsTenant.with_tenant(@source_site, &)

  def create_speaker(slug:, order: 0)
    speaker = Speaker.create!(name: "回來的講者", slug:, order:, description: "<p>中文簡介</p>",
                              avatar: fixture_file_upload("Aotoki.jpg"))
    Mobility.with_locale(:en) { speaker.update!(name: "Returning", description: "<p>English</p>") }
    speaker
  end
end
