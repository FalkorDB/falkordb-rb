class FalkorDB::Graph
  attr_reader :graphname

  class Metadata
    def initialize(opts = {})
      @graphname = opts[:graphname]
      @connection = opts[:connection]

      # cache semantics around these labels, propertyKeys, and relationshipTypes
      # defers first read and is invalidated when changed.
      @labels_proc =  -> { call_procedure('db.labels') }
      @property_keys_proc = -> { call_procedure('db.propertyKeys') }
      @relationship_types_proc = -> { call_procedure('db.relationshipTypes') }
    end

    def invalidate
      @labels = @property_keys = @relationship_types = nil
    end

    def labels
      @labels ||= @labels_proc.call
    end

    def property_keys
      @property_keys ||= @property_keys_proc.call
    end

    def relationship_types
      @relationship_types ||= @relationship_types_proc.call
    end

    def call_procedure(procedure)
      res = @connection.call("GRAPH.QUERY", @graphname, "CALL #{procedure}()")
      res[1].flatten
    rescue Redis::CommandError => e
      raise FalkorDB::CallError, e
    end
  end

  def initialize(graph, connection)
    @graphname = graph
    @connection = connection
    @metadata = Metadata.new(graphname: @graphname,
                             connection: @connection)
  end

  # Execute a command and return its parsed result
  def query(command)
    resp = @connection.call('GRAPH.QUERY', @graphname, command, '--compact')
    FalkorDB::QueryResult.new(resp,
                    metadata:   @metadata)
  rescue Redis::CommandError => e
    raise FalkorDB::QueryError, e
  end

  # Return the execution plan for a given command
  def explain(command)
    @connection.call('GRAPH.EXPLAIN', @graphname, command)
  rescue Redis::CommandError => e
    raise FalkorDB::ExplainError, e
  end

  # Delete the graph and all associated keys
  def delete
    @connection.call('GRAPH.DELETE', @graphname)
  rescue Redis::CommandError => e
    raise FalkorDB::DeleteError, e
  end
end
