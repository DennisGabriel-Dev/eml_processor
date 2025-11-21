class CreateEmailFiles < ActiveRecord::Migration[8.1]
  def change
    create_table :email_files do |t|
      t.string :filename
      t.string :status
      t.string :from_email
      t.string :to_email
      t.string :original_subject

      t.timestamps
    end
  end
end
