module Http
    class BaseClient
        def get(path)
            request(:get, path)
        end

        def post(path, body)
            request(:post, path, body)
        end

        def put(path, body)
            request(:put, path, body)
        end

        def delete(path)
            request(:delete, path)
        end
    
        private

        def request(method, path, body: {})
            params = {
                method:,
                url: "#{base_url}#{path}",
                payload: body,
                headers:
            }
        
            if %i[put post].include?(method)
                params[:payload] = body.to_json
                params[:headers][:content_type] = 'application/json'
            end

            JSON.parse(response.body,symbolyze_names: true)
        rescue RestClient::ExceptionWithResponse => e
            Rails.logger.error(
                "External API error: status=#{e.http_code}, body=#{e.response}"
            )
            JSON.parse(e.response.body, symbolize_names: true)
        rescue JSON::ParseError => e 
            Rails.logger.error(
                "Invalid JSON response from external API: #{e.message}"
            )
            {
                error: 'invalid_external_response'
            }

        rescue StandardError => e
            Rails.logger.error(
                "External API request failed: #{e.class} - #{e.message}"
            )
            {
                error: 'external_request_failed'
            }
        end

        def base_url
            raise NotImplementedError
        end

        def headers
            raise NoitImplementedError
        end
    end
end
