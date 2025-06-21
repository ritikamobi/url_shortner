require 'rails_helper'

RSpec.describe UrlsController, type: :controller do
  describe 'POST #shortner' do
    let(:long_url) { 'https://www.example.com/some/long/path' }

    it 'returns a short URL for a long URL' do
      post :shortner, params: { long_url: long_url }
      expect(response).to have_http_status(:created).or have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['short_url']).to be_present
    end

    it 'returns the same short URL for the same long URL' do
      post :shortner, params: { long_url: long_url }
      first_short_url = JSON.parse(response.body)['short_url']
      post :shortner, params: { long_url: long_url }
      second_short_url = JSON.parse(response.body)['short_url']
      expect(first_short_url).to eq(second_short_url)
    end
  end

  describe 'GET #expand' do
    let(:long_url) { 'https://www.example.com/expand/test' }

    it 'expands a short URL back to the original long URL' do
      post :shortner, params: { long_url: long_url }
      short_url = JSON.parse(response.body)['short_url']
      short_id = short_url.split('/').last
      get :expand, params: { id: short_id }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['long_url']).to eq(long_url)
    end

    it 'returns 404 for unknown keys' do
      get :expand, params: { id: 'unknownkey' }
      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json['error']).to eq('URL not found')
    end
  end
end 