class CreateProcessingLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :processing_logs do |t|
      t.references :email_file, null: false, foreign_key: true
      t.string :parser_used
      t.boolean :success
      t.jsonb :extracted_data
      t.text :error_message
      t.references :customer, null: true, foreign_key: true

      t.timestamps
    end
  end
end
