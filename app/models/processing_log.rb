class ProcessingLog < ApplicationRecord
  belongs_to :email_file
  belongs_to :customer, optional: true

  validates :parser_used, presence: true
  validates :success, inclusion: { in: [ true, false ] }
end
