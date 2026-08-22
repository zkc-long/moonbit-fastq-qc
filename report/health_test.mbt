///|
test "health status distinguishes clean warning and empty reports" {
  assert_eq(health_status(total_reads=0, n_percent=0, mean_quality=0), "empty")
  assert_eq(health_status(total_reads=10, n_percent=1, mean_quality=35), "pass")
  assert_eq(
    health_status(total_reads=10, n_percent=20, mean_quality=35),
    "warn",
  )
  assert_eq(health_status(total_reads=10, n_percent=1, mean_quality=10), "warn")
}

///|
test "health status is deterministic at boundaries" {
  assert_eq(health_status(total_reads=1, n_percent=5, mean_quality=20), "pass")
  assert_eq(health_status(total_reads=1, n_percent=6, mean_quality=20), "warn")
}
