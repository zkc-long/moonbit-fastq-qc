///|
test "selects the longest adapter match at the earliest position" {
  let result = best_adapter_match("XXACGTACYY", [
    ("short", "AC"),
    ("long", "ACGTAC"),
  ])
  assert_eq(result, Some(("long", 2, 6)))
}

///|
test "returns no match for an empty adapter list" {
  assert_eq(best_adapter_match("ACGT", []), None)
}

///|
test "uses name order for equal length matches" {
  let result = best_adapter_match("ACGT", [("first", "AC"), ("second", "GT")])
  assert_eq(result, Some(("first", 0, 2)))
}
