# frozen_string_literal: true

class UpdateListingCompensations < ActiveRecord::Migration[8.1]
  def up
    add_column :listings, :compensation_note, :string

    execute <<~SQL.squish
      UPDATE listings SET compensation = '学食' WHERE compensation = '学食1食'
    SQL
    execute <<~SQL.squish
      UPDATE listings SET compensation = 'ジュース' WHERE compensation = 'ジュース1本'
    SQL
  end

  def down
    execute <<~SQL.squish
      UPDATE listings SET compensation = '学食1食' WHERE compensation = '学食'
    SQL
    execute <<~SQL.squish
      UPDATE listings SET compensation = 'ジュース1本' WHERE compensation = 'ジュース'
    SQL

    remove_column :listings, :compensation_note
  end
end
