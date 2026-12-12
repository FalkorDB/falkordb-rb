[![Tests](https://github.com/FalkorDB/falkordb-rb/actions/workflows/test.yml/badge.svg?branch=master)](https://github.com/FalkorDB/falkordb-rb/actions/workflows/test.yml)
[![Gem Version](https://img.shields.io/gem/v/falkordb)](https://rubygems.org/gems/falkordb)
[![License](https://img.shields.io/github/license/FalkorDB/falkordb-rb)](LICENSE)
[![Discussions](https://img.shields.io/badge/Discussions-FalkorDB-blue)](https://github.com/orgs/FalkorDB/discussions)
[![Discord](https://img.shields.io/discord/1146782921294884966?style=flat-square)](https://discord.gg/6M4QwDXn2w)

# falkordb-rb

[![Try Free](https://img.shields.io/badge/Try%20Free-FalkorDB%20Cloud-FF8101?labelColor=FDE900&style=for-the-badge)](https://app.falkordb.cloud)

The Ruby driver for [FalkorDB](https://www.falkordb.com/). Query graphs with
Cypher, inspect execution plans, and delete graphs from Ruby.

## Installation

Requires Ruby 3.3 or later. Add the gem to your Gemfile:

```ruby
gem 'falkordb'
```

```sh
bundle install
```

Or install it directly:

```sh
gem install falkordb
```

## Usage

### Start FalkorDB

Start a local FalkorDB instance with Docker:

```sh
docker run --rm -p 127.0.0.1:6379:6379 falkordb/falkordb:latest
```

Or use an existing server or [FalkorDB Cloud](https://app.falkordb.cloud).

### Quickstart

The example creates a temporary graph, queries it, and deletes it. Save the
code below as `example.rb`, then run `bundle exec ruby example.rb`.

```ruby
require 'falkordb'
require 'securerandom'

client = FalkorDB.new(host: '127.0.0.1', port: 6379)

begin
  graph = client.select_graph("ruby_demo_#{SecureRandom.hex(8)}")
  created = graph.query("CREATE (:Person {name: 'Ada'})-[:VISITED]->(:City {name: 'London'})")
  p created.stats[:nodes_created] # => 2

  query = 'MATCH (p:Person)-[:VISITED]->(c:City) RETURN p.name AS person, c.name AS city'
  result = graph.query(query)
  p result.columns   # => ["person", "city"]
  p result.resultset # => [["Ada", "London"]]
  puts graph.explain(query)

  graph.delete # Permanently deletes the demo graph.
ensure
  client.close
end
```

`graph.query` returns a `FalkorDB::QueryResult` with `columns`, `resultset`,
and `stats`. `columns` and `resultset` are `nil` when the query has no return
columns. See the [Cypher reference](https://docs.falkordb.com/cypher/) for query syntax.

### Connection options

`FalkorDB.new` accepts [redis-rb connection options](https://github.com/redis/redis-rb),
including `host`, `port`, `username`, `password`, and `url`. Use a `rediss://`
URL for TLS and keep credentials outside your source code:

```ruby
client = FalkorDB.new(url: ENV.fetch('FALKORDB_URL'))
```

Graph handles selected from the same client share its connection. Call
`client.close` when you are done using them.

## Migrating from redisgraph

Replace `require 'redisgraph'` with `require 'falkordb'` and
`RedisGraph.new(name, options)` with `FalkorDB.new(options).select_graph(name)`.
`query`, `explain`, and `delete` are methods on the selected graph.

## Running the integration tests

CI runs RSpec against `falkordb/falkordb:latest` on pull requests and pushes to
`master`. The nightly run uses `falkordb/falkordb:edge` to catch regressions
before the next server release. To run the same suite locally, start a
disposable server:

```sh
docker run -d --rm --name falkordb-rb-test -p 127.0.0.1:16379:6379 \
  --health-cmd 'redis-cli ping' --health-interval 2s falkordb/falkordb:latest
```

Once `docker ps` shows the server as healthy:

```sh
bundle install
FALKORDB_PORT=16379 bundle exec rspec --order rand
docker stop falkordb-rb-test
```

To use an existing test server, set `FALKORDB_HOST` and `FALKORDB_PORT`
(defaults: `127.0.0.1` and `6379`). Each example creates and deletes its own
uniquely named graph.

## License

[BSD 3-Clause](LICENSE).
