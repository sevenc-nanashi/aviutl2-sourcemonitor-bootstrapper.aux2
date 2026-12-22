# frozen_string_literal: true

require "rubygems"

config = File.binread("aviutl2.toml")
current = config.match(/^version = "(\d+\.\d+\.\d+\.\d+)"/)[1]
source = %r{(https://raw\.githubusercontent\.com/eizo-gak/aviutl2-sourcemonitor/)v\.?\d+\.\d+\.\d+/}

if ARGV.first == "--check"
  tag, published = ARGV.fetch(1), ARGV.fetch(2)
  upstream = tag.match(/\Av\.?(\d+\.\d+\.\d+)\z/) or abort "Unexpected tag: #{tag}"
  version = "#{upstream[1]}.0"
  if Gem::Version.new(version) <= Gem::Version.new(current)
    exit unless current.rpartition(".").first == upstream[1]
    version = current
  end
  exit if Gem::Version.new(version) <= Gem::Version.new(published)

  puts "version=#{version}"
  puts "tag=#{tag}"
  exit
end

version = ARGV.fetch(0)
match = version.match(/\A(\d+\.\d+\.\d+)\.\d+\z/) or abort "Invalid version: #{version}"
tag = ARGV.fetch(1)
abort "Tag does not match version: #{tag}" unless ["v#{match[1]}", "v.#{match[1]}"].include?(tag)

config.gsub!(source) { "#{Regexp.last_match[1]}#{tag}/" } or abort "No SourceMonitor URLs found"
config.sub!(%Q(version = "#{current}"), %Q(version = "#{version}"))
File.binwrite("aviutl2.toml", config)
puts "#{current} -> #{version}"
