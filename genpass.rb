require 'digest/sha2'
require 'active_record'

ActiveRecord::Base.configurations = YAML.load_file('database.yml')
ActiveRecord::Base.establish_connection :development

class Account < ActiveRecord::Base
end

def show_table
  @c = Account.all
  @c.each do |a|
    puts ">> " + a.id + "\t" + a.salt + "\t" + a.hashed + "\t" + a.algo
  end
end

username = "coelacanth"
passwd = "ikitakaseki"

if ARGV.length == 3 && ARGV[0] == "--add"
  username = ARGV[1]
  passwd = ARGV[2]
end

if ARGV.length == 2 && ARGV[0] == "--delete"
  username = ARGV[1]
  a = Account.find_by(id: username)
  if a
    a.destroy
    @c = Account.all
    show_table
  else
    puts "No account found for #{username}"
  end
  exit
end

algorithm = "1"
r = Random.new
salt = Digest::SHA256.hexdigest(r.bytes(20))
hashed = Digest::SHA256.hexdigest(passwd + salt)
last_login_at = Time.now.strftime("%Y:%m:%d:%H:%M:%S")

puts "salt = #{salt}"
puts "username = #{username}"
puts "passwd = #{passwd}"
puts "algorithm = #{algorithm}"
puts "hashed = #{hashed}"
puts "last_login_at = #{last_login_at}"

s = Account.new
s.id = username
s.salt = salt
s.hashed = hashed
s.algo = algorithm
s.last_login_at = last_login_at
s.save

show_table
