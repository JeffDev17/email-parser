require 'rails_helper'

RSpec.describe "Customers", type: :request do
  describe "GET /customers" do
    it "returns http success" do
      get customers_path
      expect(response).to have_http_status(:success)
    end

    it "displays customers list" do
      Customer.create!(
        name: 'Test Customer',
        email: 'test@example.com',
        product_code: 'TEST123',
        subject: 'Test Subject'
      )

      get customers_path
      expect(response.body).to include('Test Customer')
      expect(response.body).to include('test@example.com')
      expect(response.body).to include('TEST123')
    end

    it "shows empty state when no customers" do
      Customer.destroy_all

      get customers_path
      expect(response.body).to include('No customers yet')
    end

    it "displays customer without email" do
      Customer.create!(
        name: 'Phone Only',
        phone: '11999999999',
        product_code: 'PHONE123',
        subject: 'Test'
      )

      get customers_path
      expect(response.body).to include('Phone Only')
    end
  end
end
