# frozen_string_literal: true

class CreateListings < ActiveRecord::Migration[8.1]
  def change
    create_table :listings do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :course_name, null: false
      t.string :condition, null: false
      t.string :compensation, null: false
      t.integer :price_yen

      t.timestamps
    end
  end
end
