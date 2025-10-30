class Comment < ApplicationRecord
  belongs_to :issue
  belongs_to :author, class_name: 'User'

  validates :content, presence: true, length: { minimum: 1, maximum: 2000 }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_issue, -> (issue) { where(issue: issue) }
end
