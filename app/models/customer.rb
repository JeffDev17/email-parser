class Customer < ApplicationRecord
  has_one_attached :email_file

  before_validation :normalize_phone

  validates :name, presence: true
  validates :product_code, presence: true
  validate :must_have_contact_info

  private

  def normalize_phone
    return if phone.blank?

    clean_phone = phone.gsub(/[^\d]/, "")

    clean_phone = "55#{clean_phone}" unless clean_phone.start_with?("55")

    clean_phone = clean_phone.sub(/^5555/, "55")

    self.phone = clean_phone
  end

  def must_have_contact_info
    if email.blank? && phone.blank?
      errors.add(:base, "Must have at least email or phone")
    end
  end
end
