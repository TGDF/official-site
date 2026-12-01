# frozen_string_literal: true

# Images live in Active Storage, so the columns that named each CarrierWave file go.
# Rolling back restores the columns empty; their values are not recoverable here.
class RemoveCarrierWaveColumns < ActiveRecord::Migration[8.1]
  def change
    remove_column :sites, :logo, :string
    remove_column :sites, :figure, :string
    remove_column :sliders, :image, :string
    remove_column :sponsors, :logo, :string
    remove_column :speakers, :avatar, :string
    remove_column :games, :thumbnail, :string
    remove_column :news, :thumbnail, :string
  end
end
