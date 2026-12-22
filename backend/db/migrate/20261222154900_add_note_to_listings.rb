# frozen_string_literal: true

class AddNoteToListings < ActiveRecord::Migration[8.1]
  def change
    add_column :listings, :note, :text
  end
end
