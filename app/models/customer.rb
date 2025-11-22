class Customer < ApplicationRecord
  has_many :processing_logs, dependent: :nullify

  validates :name, presence: true
  validates :product_code, presence: true
  validate :must_have_email_or_phone

  private

  def must_have_email_or_phone
    return if email.present? || phone.present?

    errors.add(:base, "Deve ter pelo menos email ou telefone")
  end
end
