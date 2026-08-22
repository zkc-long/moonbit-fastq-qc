///|
fn normalized_name(name : String) -> String {
  if name.length() >= 2 {
    let suffix = name.sub(start=name.length() - 2).to_owned()
    if suffix == "/1" || suffix == "/2" {
      return name.sub(end=name.length() - 2).to_owned()
    }
  }
  let first_space = name.find(" ")
  match first_space {
    Some(position) => name.sub(end=position).to_owned()
    None => name
  }
}

///|
fn find_name(records : Array[@fastq.Record], name : String) -> Int? {
  for index, record in records {
    if normalized_name(record.name()) == name {
      return Some(index)
    }
  }
  None
}

///|
fn has_duplicate(
  records : Array[@fastq.Record],
  index : Int,
  name : String,
) -> Bool {
  for prior in 0..<index {
    if normalized_name(records[prior].name()) == name {
      return true
    }
  }
  false
}

///|
fn count_name(records : Array[@fastq.Record], name : String) -> Int {
  records.fold(init=0, fn(total, record) {
    if normalized_name(record.name()) == name {
      total + 1
    } else {
      total
    }
  })
}

///|
pub fn check_pairs(
  left : Array[@fastq.Record],
  right : Array[@fastq.Record],
) -> PairSummary {
  let issues : Array[PairIssue] = []
  let mut paired_reads = 0
  for index, record in left {
    let name = normalized_name(record.name())
    if has_duplicate(left, index, name) {
      issues.push(DuplicateLeft(name~))
    }
    match find_name(right, name) {
      None => issues.push(MissingRight(name~))
      Some(right_index) => {
        let mate = right[right_index]
        if count_name(right, name) > 1 {
          issues.push(DuplicateRight(name~))
        } else if record.sequence().length() != mate.sequence().length() ||
          record.quality().length() != mate.quality().length() {
          issues.push(
            LengthMismatch(
              name~,
              left=record.sequence().length(),
              right=mate.sequence().length(),
            ),
          )
        } else {
          paired_reads = paired_reads + 1
        }
      }
    }
  }
  for record in right {
    let name = normalized_name(record.name())
    if find_name(left, name) is None {
      issues.push(MissingLeft(name~))
    }
  }
  { paired_reads, issues }
}
