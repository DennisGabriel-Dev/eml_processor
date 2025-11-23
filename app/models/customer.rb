class Customer < ApplicationRecord
  has_many :processing_logs, dependent: :nullify

  validates :name, presence: true
  validates :product_code, presence: true
  validate :must_have_email_or_phone


  def self.ransackable_attributes(auth_object = nil)
    [ "created_at", "email", "id", "name", "phone", "product_code", "subject" ]
  end

  private

  def must_have_email_or_phone
    return if email.present? || phone.present?

    errors.add(:base, "Deve ter pelo menos email ou telefone")
  end
end
