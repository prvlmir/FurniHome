class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :full_name
      t.string :phone
      t.string :address
      t.string :delivery_method
      t.string :payment_method
      t.decimal :delivery_fee, precision: 10, scale: 2
      t.decimal :total, precision: 12, scale: 2
      t.string :status

      t.timestamps
    end
  end
end
