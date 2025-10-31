# Load environment variables from .env file
# This must be loaded early to make ENV variables available to other initializers
if defined?(Dotenv)
  Dotenv.load('.env') if File.exist?('.env')
end

