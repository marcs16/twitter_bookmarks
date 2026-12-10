# frozen_string_literal: true

class BookmarksController < ApplicationController
  before_action :require_user!
  before_action :require_user_subscription!

  def index
    client = Twitter::TwitterClient.new(current_user)
    response = client.bookmarks

    @authors = {}
    @bookmarks = response[:data]


    if @bookmarks.present?
      Array(response.dig(:includes, :users)).each do |user|
        @authors[user[:id]] = user
      end
      @folders = {}
      @bookmarks.each do |bookmark|
        bookmark.fetch(:context_annotations, []).each do |annotation|
          key = context_annotation_key(annotation)
          @folders[key] = (annotation[:entity][:name]).to_s
        end
      end
      filter_by_folder if params[:folder].present?
    else
      # calling response message from response message file
      render json: { message: ResponseMessages::NO_BOOKMARKS_FOUND }, status: :not_found
    end
  end

  private

  def context_annotation_key(annotation)
    [annotation[:domain][:id], annotation[:entity][:id]].join('-')
  end

  def filter_by_folder
    # here it will filter the bookmarks by folder and show only the bookmarks of that folder
    new_bookmarks = []
    @bookmarks.each do |bookmark|
      bookmark.fetch(:context_annotations, []).each do |annotation|
        key = context_annotation_key(annotation)
        new_bookmarks << bookmark if key == params[:folder]
      end
    end
    @bookmarks = new_bookmarks
  end
end
