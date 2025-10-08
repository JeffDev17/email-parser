class RemoveCustomerIdFromProcessingLogs < ActiveRecord::Migration[7.2]
  def change
    remove_foreign_key :processing_logs, :customers
    remove_column :processing_logs, :customer_id, :bigint
  end
end
