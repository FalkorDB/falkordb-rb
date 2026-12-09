require 'redis'
require_relative 'falkordb/version'
require_relative 'falkordb/errors'
require_relative 'falkordb/query_result'
require_relative 'falkordb/graph'
require_relative 'falkordb/connection'

class FalkorDB
  def initialize(redis_options = {})
    @connection = Redis.new(redis_options)
    check_module_version
  end

  def select_graph(name)
    Graph.new(name, @connection)
  end

  def close
    @connection.close
  end
end
