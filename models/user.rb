class User < ActiveRecord::Base
  # gem "bcrypt" needed in Gemfile
  has_secure_password
end