class CreateEmailSources < ActiveRecord::Migration[8.1]
  def change
    create_table :email_sources do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :parser_class_name, null: false
      t.string :name, null: false

      t.timestamps
    end
  end
end
