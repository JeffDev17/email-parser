class CreateCustomers < ActiveRecord::Migration[7.2]
  def change
    create_table :customers, id: :uuid, default: 'gen_random_uuid()' do |t|
      t.string :name
      t.string :email
      t.string :phone
      t.string :product_code
      t.string :subject

      t.timestamps
    end
  end
end
