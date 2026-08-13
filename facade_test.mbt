///|
test "exposes the report schema version" {
  inspect(schema_version(), content="1")
}
