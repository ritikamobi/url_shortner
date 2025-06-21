class UrlShortnerService
  require 'securerandom'

  def initialize(long_url)
    @long_url = long_url
  end

  # Returns the short key for the long URL, generating and storing if needed
  def shorten_url
    return nil unless @long_url.present?

    # Check if the long_url already has a short key
    existing_short_id = Rails.cache.read(@long_url)
    return existing_short_id if existing_short_id

    # Generate a unique 6-character short id
    short_id = nil
    loop do
      candidate = SecureRandom.urlsafe_base64(6)[0,6]
      unless Rails.cache.exist?(candidate)
        short_id = candidate
        break
      end
    end
    Rails.cache.write(short_id, @long_url)
    Rails.cache.write(@long_url, short_id)
    short_id
  end

  # Returns the long URL for a given short key
  def self.expand_url(short_id)
    Rails.cache.read(short_id)
  end
end 