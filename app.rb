require 'sinatra'

set :environment, :production
configure :production do
  disable :protection
end

match = ENV["HOST_HEADER_TRANSFORM"]&.match(%r{s/(?<old_host>.+)/(?<new_host>.+)/})
unless match
  puts "Invalid HOST_HEADER_TRANSFORM format. The format should be 's/old_host/new_host/'"
  sleep 10
  exit 1
end

OLD_HOST=match[:old_host]
NEW_HOST=match[:new_host]

get '/*' do
  original_host = request.host
  return halt 404, "Not found" unless original_host.end_with?(OLD_HOST)

  new_host = original_host.gsub(OLD_HOST, NEW_HOST)
  path = request.path_info
  query_string = request.query_string.empty? ? '' : "?#{request.query_string}"
  redirect_url = "#{request.scheme}://#{new_host}#{path}#{query_string}"

  redirect redirect_url, 301
end
