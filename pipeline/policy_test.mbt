///|
test "strict policy supplies conservative defaults" {
  let policy = strict_policy()
  assert_eq(policy.min_length(), 20)
  assert_eq(policy.min_mean_quality(), 20)
  assert_eq(policy.max_n_ratio_percent(), 5)
  assert_true(policy.allows_length(20))
  assert_eq(policy.name(), "strict")
}

///|
test "lenient policy accepts short teaching fixtures" {
  let policy = lenient_policy()
  assert_eq(policy.min_length(), 0)
  assert_eq(policy.max_n_ratio_percent(), 100)
  assert_true(policy.to_filter_config().min_length is Some(0))
  assert_true(policy.allows_length(1))
  assert_eq(policy.name(), "lenient")
}
