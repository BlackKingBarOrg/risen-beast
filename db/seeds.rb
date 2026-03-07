puts "== Setting up Altered Beast =="

print "Creating default site... "
site = Site.find_or_create_by!(host: "") do |s|
  s.name = "Altered Beast Forum"
end
puts "done! (#{site.name})"

print "Enter admin login (default: admin): "
login = $stdin.gets.chomp
login = "admin" if login.blank?

print "Enter admin email: "
email = $stdin.gets.chomp

print "Enter admin password: "
password = $stdin.gets.chomp

admin = site.all_users.create!(
  login: login,
  email: email,
  password: password,
  password_confirmation: password,
  admin: true,
  state: "active",
  activated_at: Time.now
)
puts "Admin user '#{admin.login}' created!"

print "Create a default forum? (y/n): "
if $stdin.gets.chomp.downcase == "y"
  forum = site.forums.create!(name: "General Discussion", description: "Talk about anything")
  puts "Forum '#{forum.name}' created!"
end

puts "\n== Setup complete! Run 'rails s' to start the server. =="
