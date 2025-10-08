class ProcessingLog < ApplicationRecord
  enum :status, { success: 0, failure: 1 }

  validates :filename, presence: true
  validates :sender, presence: true
  validates :status, presence: true
end
