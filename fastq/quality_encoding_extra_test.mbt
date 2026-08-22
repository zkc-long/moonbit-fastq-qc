///|
test "quality encoding labels are stable for UI and logs" {
  assert_eq(
    classify_quality_encoding([], allowed_offsets=[33, 64]).label(),
    "empty",
  )
  assert_eq(
    classify_quality_encoding(["!"], allowed_offsets=[33, 64]).label(),
    "phred+33",
  )
  assert_eq(
    classify_quality_encoding(["h"], allowed_offsets=[33, 64]).label(),
    "phred+64",
  )
  assert_eq(
    classify_quality_encoding(["I"], allowed_offsets=[33, 64]).label(),
    "ambiguous",
  )
  assert_eq(
    classify_quality_encoding(["!", "h"], allowed_offsets=[33, 64]).label(),
    "conflicting",
  )
}
