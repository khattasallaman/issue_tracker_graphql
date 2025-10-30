class IssueLabel < ApplicationRecord
  belongs_to :issue
  belongs_to :label

  validates :issue_id, uniqueness: { scope: :label_id }

  scope :search, -> (term) {
    where("title ilike ? or description ilike ?", "%#{term}%", "%#{term}%")
  }
  scope :by_assignee, -> (user) { where(assignee: user) }
  scope :by_author, ->(user) { where(author: user) }
  scope :by_labels, ->(label_ids) {
    joins(:issue_labels).where(issue_labels: { label_id: label_ids }).distinct 
  }
  scope :created_after, ->(date) { where("created_at >= ?", date) }
  scope :created_before, ->(date) { where("created_at <= ?", date) }
  scope :updated_after, ->(date) { where("updated_at >= ?", date) }
  scope :updated_before, ->(date) { where("updated_at <= ?", date) }
  scope :order_by_created, ->(direction = :desc) { order(created_at: direction) }
  scope :order_by_updated, ->(direction = :desc) { order(updated_at: direction) }
  scope :order_by_priority, ->(direction = :desc) {
    order(Arel.sql(
      "CASE priority when 'urgent' then 1 when 'high' then 2 when 'medium' then 3 when 'low' then 4 else 5 end #{direction}"
    ))
  }

  scope :order_by_title, ->(direction = :asc) { order(title: direction) }
end
