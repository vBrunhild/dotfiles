# Set the database connection used by other `sql` commands.
#
# Stores the URL in `$env.SQL_URL` for the current session.
# Accepts any usql DSN.
@example "Connect to Postgres" { sql connect postgres://user:pass@localhost/db }
@example "Connect to a SQLite file" { sql connect sq:app.db }
export def --env "sql connect" [
  url: string # usql connection URL (DSN)
]: nothing -> nothing {
  $env.SQL_URL = $url
}

# Run a command through usql on the current connection and parse its JSON output.
def usql-json [
  cmd: string # SQL query or usql meta-command
]: nothing -> table {
  if ($env.SQL_URL? | is-empty) {
    error make { msg: "no connection; run `sql connect <url>` first" }
  }
  let out = ^usql $env.SQL_URL -q -J -c $cmd | complete
  if $out.exit_code != 0 { error make { msg: ($out.stderr | str trim) } }
  if ($out.stdout | str trim | is-empty) { return [] }
  $out.stdout | from json
}

# Run a SQL query on the current connection.
#
# The query can be passed as an argument or piped in.
# Results are returned as a nushell table.
@example "Query with an argument" { sql exec "select * from users limit 10" }
@example "Query from the pipeline" { "select count(*) as n from users" | sql exec }
export def "sql exec" [
  query?: string # SQL to run; read from the pipeline if omitted
]: [nothing -> table, string -> table] {
  let piped = $in
  usql-json ($query | default $piped)
}

# List tables on the current connection with their metadata.
#
# Shows schema, name, type, row count, size and comment.
@example "List user tables" { sql ls }
@example "Include system tables" { sql ls --all }
export def "sql ls" [
  --all (-a) # include system tables
]: nothing -> table {
  usql-json '\dt+' | if $all { $in } else { where Type !~ 'SYSTEM' }
}
