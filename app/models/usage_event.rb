# Something a person did in the app, counted for the Demo Day usage curves (see UsageReport).
# It stores only what happened and when, nothing about who or which family.
class UsageEvent < ApplicationRecord
  NAMES = %w[demo_started signed_up concern_opened visit_logged recheck_recorded].freeze

  validates :name, inclusion: { in: NAMES }

  def self.record(name, count: 1)
    count.times { create!(name: name) }
  end
end
