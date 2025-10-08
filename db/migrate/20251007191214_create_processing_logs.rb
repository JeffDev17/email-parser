class CreateProcessingLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :processing_logs, id: :uuid, default: 'gen_random_uuid()' do |t|
      t.string :filename
      t.string :sender
      t.integer :status
      t.jsonb :extracted_data
      t.text :error_message

      t.timestamps
    end
  end
end
