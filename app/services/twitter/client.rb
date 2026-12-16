module Twitter
    class Client < Http::BaseClient
        BASE_URL = 'https://api.twitter.com/2'.freeze

        def initialize(user)
            @user = user
        end

        def me
            get('/users/me')
        end

        def bookmarks
            query_string = {
                'tweet.fields': 'context_annotations.created_at',
                'expansions': 'author_id',
                'user.fields': 'profile_image_url'
            }.to_query

            get("/users/#{user.twitter_id}/bookmarks?#{query_string}")
        end

        private

        attr_reader :user

        def headers
            {
                authorization: "Bearer #{user.token}",
                'User-Agent': 'RailsBookmarksSearch'
            }
        end

        def base_url
            BASE_URL
        end
    end
end
