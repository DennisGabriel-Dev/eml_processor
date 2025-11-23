class EmailFile < ApplicationRecord
  has_one_attached :file
  has_many :processing_logs, dependent: :destroy

  enum :status, {
    pending: "pending",
    processing: "processing",
    completed: "completed",
    failed: "failed"
  }

  validates :status, presence: true
  validates :from_email, presence: true
  validates :to_email, presence: true
  validates :original_subject, presence: true

  def self.ransackable_attributes(auth_object = nil)
    [ "created_at", "filename", "from_email", "id", "original_subject", "status", "to_email", "updated_at" ]
  end
end
