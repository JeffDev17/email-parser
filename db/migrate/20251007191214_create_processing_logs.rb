class CreateProcessingLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :processing_logs do |t|
      t.string :filename
      t.string :sender
      t.integer :status
      t.jsonb :extracted_data
      t.text :error_message
      t.references :customer, null: false, foreign_key: true

      t.timestamps
    end
  end
end
