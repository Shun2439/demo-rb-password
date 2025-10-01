require 'digest/sha2'
require 'active_record'

ActiveRecord::Base.configurations = YAML.load_file('database.yml')
ActiveRecord::Base.establish_connection :development

class Account < ActiveRecord::Base
end

trial_username = "latimeria"
trial_passwd = "ChalumnaRiver"

trial_username = "coelacanth"
trial_passwd = "ikitakaseki"

begin
  a = Account.find(trial_username)
  db_username = a.id
  db_salt = a.salt
  db_hashed = a.hashed
  db_algo = a.algo
  db_last_login_at = a.last_login_at
rescue => e
  puts "User #{trial_username} is not found."
  puts e.message
  exit(-1)
end

if db_algo == "1"
  trial_hashed = Digest::SHA256.hexdigest(trial_passwd + db_salt)
else
  puts "Unknown algorithm is used for user #{trial_username}"
  exit(-2)
end

puts "--- DB ---"
puts "username = #{db_username}"
puts "salt = #{db_salt}"
puts "algo = #{db_algo}"
puts "hashed = #{db_hashed}"
puts "last_login_at = #{db_last_login_at}"
puts ""
puts "--- TRIAL ---"
puts "username = #{trial_username}"
puts "passwd = #{trial_passwd}"
puts "hashed passwd = #{trial_hashed}"
puts "last_login_at = #{Time.now.strftime("%Y:%m:%d:%H:%M:%S")}"
puts ""

if db_hashed == trial_hashed
  a.last_login_at = Time.now.strftime("%Y:%m:%d:%H:%M:%S")
  a.save
  puts "Login Success"
else
  puts "Login Failure"
end
