class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.string :product_code, null: false
      t.string :subject

      t.timestamps
    end
  end
end
