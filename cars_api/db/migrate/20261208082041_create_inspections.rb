class CreateInspections < ActiveRecord::Migration[8.0]
  def change
    create_table :inspections do |t|
      t.references :car, null: false, foreign_key: true
      t.date :inspection_date
      t.integer :status, null: false, default: 0
      t.timestamps

      t.index [:status, :inspection_date]
    end
  end
end
