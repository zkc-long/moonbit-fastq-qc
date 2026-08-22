///|
test "classifies unmistakable Phred ranges" {
  assert_true(
    classify_quality_encoding(["!"], allowed_offsets=[33, 64]) is Phred33,
  )
  assert_true(
    classify_quality_encoding(["h"], allowed_offsets=[33, 64]) is Phred64,
  )
  assert_true(
    classify_quality_encoding(["I"], allowed_offsets=[33, 64]) is Ambiguous,
  )
}

///|
test "reports empty and conflicting observations explicitly" {
  assert_true(classify_quality_encoding([], allowed_offsets=[33, 64]) is Empty)
  assert_true(
    classify_quality_encoding(["!", "h"], allowed_offsets=[33, 64])
    is Conflicting,
  )
}

///|
test "supports a restricted single encoding" {
  assert_true(classify_quality_encoding(["I"], allowed_offsets=[33]) is Phred33)
  assert_true(classify_quality_encoding(["I"], allowed_offsets=[64]) is Phred64)
}
