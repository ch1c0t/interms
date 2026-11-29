task :bgem do
  sh 'bundle exec bgem'
end

task :build do
  sh 'shards build'
end

task :acceptance do
  sh 'bundle exec scen'
end

task :default => [:bgem, :build]
