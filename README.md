# falkordb-rb

The Ruby driver for [FalkorDB](https://www.falkordb.com/). It uses
[redis-rb](https://github.com/redis/redis-rb) for connection management and
supports querying, explaining queries, and deleting graphs.

## Installation

To use the driver from this repository, add it to your Gemfile and run `bundle install`:

```ruby
gem 'falkordb', github: 'FalkorDB/falkordb-rb'
```

## Usage

```ruby
require 'falkordb'

client = FalkorDB.new(host: '127.0.0.1', port: 6379)
graph = client.select_graph('sample')
graph.query("CREATE (:Person {name: 'Jim'})")
result = graph.query('MATCH (p:Person) RETURN p.name')
result.columns   # => ["p.name"]
result.resultset # => [["Jim"]]
graph.explain('MATCH (p:Person) RETURN p.name')
graph.delete     # permanently deletes the sample graph
client.close
```

`FalkorDB.new` accepts redis-rb connection options. Graphs selected from one
client share its connection but keep their metadata separate. When migrating
from `redisgraph`, replace `RedisGraph.new(name, options)` with
`FalkorDB.new(options).select_graph(name)`.

## Running the integration tests

CI runs RSpec against the official `falkordb/falkordb:latest` Docker image.
To run the same suite locally, start a disposable server:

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
