class User < ApplicationRecord
  has_secure_password

  enum role: { admin: 0, school_admin: 1, student: 2 }

  has_many :schools, foreign_key: :school_admin_id
  belongs_to :school, optional: true
  has_many :enrollments, foreign_key: :student_id
  has_many :batches, through: :enrollments

  validates :email, presence: true, uniqueness: true
end
