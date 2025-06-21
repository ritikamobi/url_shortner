class UrlsController < ApplicationController
  require 'securerandom'

  # POST /shortner
  def shortner
    long_url = params[:long_url]
    return render json: { error: 'Missing long_url' }, status: :bad_request unless long_url.present?

    service = UrlShortnerService.new(long_url)
    short_id = service.shorten_url
    short_url = request.base_url + "/expand/#{short_id}"
    render json: { short_url: short_url }, status: :created
  end

  # GET /expand/:id
  def expand
    short_id = params[:id]
    long_url = UrlShortnerService.expand_url(short_id)
    if long_url
      render json: { long_url: long_url }, status: :ok
    else
      render json: { error: 'URL not found' }, status: :not_found
    end
  end
end 