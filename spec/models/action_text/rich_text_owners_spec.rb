# frozen_string_literal: true

require 'rails_helper'

# Every field edited with the rich text editor is an Action Text rich text, so uploads
# made in the editor become attachments of their record.
RSpec.describe(ActionText::RichText) do
  [
    [ News, :content ], [ Speaker, :description ], [ Agenda, :description ], [ Plan, :content ],
    [ Sponsor, :description ], [ Game, :description ], [ Site, :description ], [ Site, :indie_space_description ]
  ].each do |model, attribute|
    it "backs #{model}##{attribute} once per locale" do
      record = model.new
      Mobility.with_locale(:en) { record.public_send(:"#{attribute}=", '<p>English</p>') }

      expect(record.public_send(:"#{attribute}_en")).to(be_a(described_class))
    end
  end

  [ [ Block, :content ], [ Site, :cfp_description ] ].each do |model, attribute|
    it "backs #{model}##{attribute} without a locale" do
      record = model.new(attribute => '<p>Text</p>')

      expect(record.public_send(attribute)).to(have_attributes(class: described_class, locale: nil))
    end
  end
end
