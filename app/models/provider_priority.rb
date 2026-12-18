class ProviderPriority < ApplicationRecord
  validates :source_type, presence: true, uniqueness: true, inclusion: { in: ImportSource::SOURCE_TYPES }
  validates :priority_rank, numericality: { greater_than_or_equal_to: 0, only_integer: true }
  validates :active, inclusion: { in: [ true, false ] }

  before_validation :normalize_attributes
  after_save :track_public_api_update, if: -> { (saved_changes.keys & %w[source_type priority_rank active]).any? }
  after_destroy :track_public_api_update

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(priority_rank: :asc) }

  private

  def track_public_api_update
    Current.provider_priority_map = nil
    sources = [ source_type, source_type_before_last_save ].compact
    Event.where(id: EventOffer.where(source: sources).select(:event_id)).update_all(public_api_updated_at: Time.current)
  end

  def normalize_attributes
    self.source_type = source_type.to_s.strip
    self.active = true if active.nil?
  end
end
