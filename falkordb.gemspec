require_relative 'lib/falkordb/version'

Gem::Specification.new do |s|
  s.name = "falkordb"

  s.version = FalkorDB::VERSION

  s.license = 'BSD-3-Clause'

  s.homepage = 'https://github.com/FalkorDB/falkordb-rb'

  s.summary = 'FalkorDB graph database driver for Ruby'

  s.description = 'Query, explain and delete FalkorDB graphs from Ruby using redis-rb.'

  s.authors = ['FalkorDB']

  s.files = Dir['lib/**/*.rb'] + %w[README.md LICENSE]

  s.add_runtime_dependency('redis', '~> 4')
end
