class AddStatusToCar < ActiveRecord::Migration[8.0]
  def change
    add_column :cars, :status, :integer, null: false, default: 0
  end
end
