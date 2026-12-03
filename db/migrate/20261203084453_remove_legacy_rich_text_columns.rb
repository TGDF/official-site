# frozen_string_literal: true

# Rich text lives in action_text_rich_texts; these columns held the HTML it was copied from.
class RemoveLegacyRichTextColumns < ActiveRecord::Migration[8.1]
  def change
    remove_column :news, :content, :jsonb, default: {}
    remove_column :speakers, :description, :jsonb, default: {}
    remove_column :agendas, :description, :jsonb, default: {}
    remove_column :plans, :content, :jsonb, default: {}
    remove_column :sponsors, :description, :jsonb, default: {}
    remove_column :games, :description, :jsonb, default: {}, null: false
    remove_column :sites, :description, :jsonb, default: {}
    remove_column :sites, :indie_space_description, :jsonb, default: {}
    remove_column :blocks, :content, :text

    reversible do |direction|
      direction.up { execute "UPDATE sites SET options = options - 'cfp_description' WHERE options ? 'cfp_description'" }
    end
  end
end
