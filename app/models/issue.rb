class Issue < ApplicationRecord
  belongs_to :project
  belongs_to :assignee, class_name: 'User', optional: true 
  belongs_to :author, class_name: 'User'
  has_many :issue_labels, dependent: :destroy 
  has_many :labels, through: :issue_labels 
  has_many :comments, dependent: :destroy 

  validates :title, presence: true, length: { minimum: 3, maximum: 200 }
  validates :description, length: { maximum: 2000 }
  validates :status, inclusion: { in: "%w[open in_progress review closed]%"}
  validates :priority, inclusion: { in: "%w[low medium high urgent]%"}

  # Scopes 
  scope :by_status, ->(status) { where(status: status) }
  scope :by_priority, ->(priority) { where(priority: priority) }
  scope :assigned_to, ->(user) { where(assignee: user) }
  scope :created_by, ->(user) { where(author: user) }
  scope :in_project, ->(project) { where(project: project) }


  # Helper methods 
  def open?
    status == 'open'
  end

  def closed?
    status == 'closed'
  end



  def assigned?
    assignee.present?
  end

  scope :search, -> (term) {
    where("title ilike ? or description ilike ?", "%#{term}%", "%#{term}%")
  }
  scope :by_assignee, ->(user) { where(assignee: user) }
  scope :by_author, ->(user) { where(author: user) }
  scope :by_labels, ->(label_ids) {
    joins(:issue_labels).where(issue_labels: {label_id: label_ids }).distinct 
  }
  scope :created_after, ->(date) { where("created_at >= ?", date) }
  scope :created_before, ->(date) { where("created_at <= ?", date) }
  scope :updated_after, ->(date) { where("updated_at >= ?", date) }
  scope :updated_before, ->(date) { where("updated_at <= ?", date) }
  scope :order_by_created, ->(direction = :desc) { order(created_at: direction) }
  scope :order_by_updated, ->(direction = :desc) { order(updated_at: direction) }
  scope :order_by_priority, ->(direction = :desc) {
    order(Arel.sql(
      "CASE priority 
      when 'urgent' then 1
      when 'high' then 2
      when 'medium' then 3
      when 'low' then 4 
      else 5 end #{direction}
       "
    ))
  }
  scope :order_by_title, ->(direction = :asc) { order(title: direction)}


end
