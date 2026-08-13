///|
test "finds exact adapters in first-match order" {
  let reads = try! @fastq.parse_records(
    "@a\nGATTACAGATCGGAAGAGC\n+\nIIIIIIIIIIIIIIIIIII\n@b\nACGT\n+\nIIII\n",
  )
  let hits = scan_adapters(reads, [
    ("illumina", "AGATCGGAAGAGC"),
    ("short", "ACG"),
  ])
  debug_inspect(
    hits,
    content=(
      #|[
      #|  { name: "illumina", count: 1, first_position: 6 },
      #|  { name: "short", count: 1, first_position: 0 },
      #|]
    ),
  )
}

///|
test "summarizes normalized duplicates in first-seen order" {
  let reads = try! @fastq.parse_records(
    "@a\nacgt\n+\nIIII\n@b\nACGT\n+\nIIII\n@c\nNN\n+\nII\n",
  )
  let summary = summarize_duplicates(reads, threshold=2)
  inspect(summary.total_reads, content="3")
  inspect(summary.duplicate_reads, content="1")
  debug_inspect(summary.overrepresented, content="[(\"ACGT\", 2)]")
}
