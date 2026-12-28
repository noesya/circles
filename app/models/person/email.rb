# == Schema Information
#
# Table name: person_emails
#
#  id         :uuid             not null, primary key
#  obsolete   :boolean          default(FALSE), not null
#  value      :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  person_id  :uuid             not null
#
# Indexes
#
#  index_person_emails_on_person_id  (person_id)
#
# Foreign Keys
#
#  fk_rails_...  (person_id => people.id)
#
class Person::Email < ApplicationRecord

  BLACKLIST = [
    '@amazonses.com',
    '@mail.my.cloud.solarwinds.com',
    'bounces.google.com',
    '@bounce.stripe.com'
  ]

  belongs_to :person

  normalizes :value, with: ->(value) { value.to_s.strip.downcase }

  scope :up_to_date, -> { where(obsolete: false) }
  scope :blacklisted, -> {
    where(
      BLACKLIST.map { 'value ILIKE ?' }.join(' OR '), 
      *BLACKLIST.map { |fragment| "%#{fragment}%" } 
    )
  }

  after_save :blacklist_if_necessary

  def blacklisted?
    BLACKLIST.each do |fragment|
      return true if value.include?(fragment)
    end
    false
  end

  def to_s
    "#{value}"
  end

  protected

  def blacklist_if_necessary
    person.blacklist! if blacklisted?
  end
end
