# frozen_string_literal: true

require "test_helper"

class HasImageAttachmentTest < ActiveSupport::TestCase
  setup do
    @image = file_fixture("TGDF.png")
    @site = sites(:main)
  end

  test "serves the default asset without an image" do
    assert_equal "logo.png", @site.logo_url
  end

  test "is nil without an image or a default" do
    assert_nil Speaker.new(avatar: nil).avatar_url
  end

  test "serves the original without a variant" do
    attach_logo

    assert_kind_of ActiveStorage::Attached::One, @site.logo_url
  end

  # Variants already processed under the transformations hash keep being served.
  test "serves the named variant under the key its transformations always had" do
    attach_logo

    assert_equal @site.logo.variant(ImageVariants::SITE_LOGO[:default]).variation.key,
                 @site.logo_url(:default).variation.key
  end

  # Site's logo carries no presence validation, so a removal goes through end to end.
  test "saves a removal of an image that was never attached" do
    @site.update!(remove_logo: "1")

    assert_not @site.reload.logo.attached?
  end

  test "purges a removed image once saved" do
    attach_logo
    @site.update!(remove_logo: "1")

    assert_not @site.reload.logo.attached?
  end

  test "keeps a replacement uploaded in the same request as a removal" do
    attach_logo
    @site.remove_logo = "1"
    @site.logo = Rack::Test::UploadedFile.new(@image, "image/png", original_filename: "replacement.png")
    @site.save!

    assert_equal "replacement.png", @site.reload.logo.filename.to_s
  end

  test "leaves a removed image until the save commits" do
    attach_logo
    ActiveRecord::Base.transaction do
      @site.update!(remove_logo: "1")
      raise ActiveRecord::Rollback
    end

    assert_equal true, @site.reload.logo.blob.service.exist?(@site.logo.key)
  end

  test "rejects the removal of a required image" do
    speaker = create_speaker_marked_for_avatar_removal

    assert_not speaker.valid?
  end

  test "keeps a required image whose removal was rejected, so the form still shows it" do
    speaker = create_speaker_marked_for_avatar_removal
    speaker.save

    assert speaker.reload.avatar.attached?
  end

  private

  def attach_logo(filename = "logo.png")
    @site.logo.attach(io: @image.open, filename: filename, content_type: "image/png")
  end

  def create_speaker_marked_for_avatar_removal
    speakers(:speaker).tap { |speaker| speaker.remove_avatar = "1" }
  end
end
