# app/models/enrollment.rb
class Enrollment < ApplicationRecord
  belongs_to :student, class_name: 'User'
  belongs_to :batch

  enum status: { pending: 0, approved: 1, denied: 2 }

  validates :student_id, uniqueness: { scope: :batch_id, message: "already enrolled in this batch" }
end
