# frozen_string_literal: true

require "test_helper"

module ActionText
  # Every field edited with the rich text editor is an Action Text rich text, so uploads
  # made in the editor become attachments of their record.
  class RichTextOwnersTest < ActiveSupport::TestCase
    [
      [ News, :content ], [ Speaker, :description ], [ Session, :description ], [ Plan, :content ],
      [ Sponsor, :description ], [ Game, :description ], [ Site, :description ], [ Site, :indie_space_description ]
    ].each do |model, attribute|
      test "backs #{model}##{attribute} once per locale" do
        record = model.new
        Mobility.with_locale(:en) { record.public_send(:"#{attribute}=", "<p>English</p>") }

        assert_kind_of ActionText::RichText, record.public_send(:"#{attribute}_en")
      end
    end

    [ [ Block, :content ], [ Site, :cfp_description ] ].each do |model, attribute|
      test "backs #{model}##{attribute} without a locale" do
        rich_text = model.new(attribute => "<p>Text</p>").public_send(attribute)

        assert_instance_of ActionText::RichText, rich_text
        assert_nil rich_text.locale
      end
    end
  end
end
