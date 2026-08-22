///|
pub struct BaseCounts {
  a : Int
  c : Int
  g : Int
  t : Int
  n : Int
  other : Int
} derive(Debug, Eq)

///|
pub struct QualityBounds {
  minimum : Int
  maximum : Int
  total : Int
} derive(Debug, Eq)

///|
pub fn normalize_name(name : String) -> String {
  let token = match name.find(" ") {
    Some(index) => name.sub(end=index).to_owned()
    None => name
  }
  if token.length() >= 2 {
    let suffix = token.sub(start=token.length() - 2).to_owned()
    if suffix == "/1" || suffix == "/2" {
      token.sub(end=token.length() - 2).to_owned()
    } else {
      token
    }
  } else {
    token
  }
}

///|
pub fn pair_side(name : String) -> Int? {
  if name.has_suffix("/1") {
    Some(1)
  } else if name.has_suffix("/2") {
    Some(2)
  } else {
    None
  }
}

///|
pub fn base_counts(sequence : String) -> BaseCounts {
  let mut a = 0
  let mut c = 0
  let mut g = 0
  let mut t = 0
  let mut n = 0
  let mut other = 0
  for base in sequence {
    match base {
      'A' | 'a' => a = a + 1
      'C' | 'c' => c = c + 1
      'G' | 'g' => g = g + 1
      'T' | 't' => t = t + 1
      'N' | 'n' => n = n + 1
      _ => other = other + 1
    }
  }
  { a, c, g, t, n, other }
}

///|
pub fn quality_bounds(
  records : Array[Record],
  phred_offset~ : Int,
) -> QualityBounds {
  let mut total = 0
  let mut minimum = 0
  let mut maximum = 0
  for record in records {
    for char in record.quality {
      let quality = char.to_int() - phred_offset
      if total == 0 || quality < minimum {
        minimum = quality
      }
      if total == 0 || quality > maximum {
        maximum = quality
      }
      total = total + 1
    }
  }
  {
    minimum: if total == 0 {
      0
    } else {
      minimum
    },
    maximum: if total == 0 {
      0
    } else {
      maximum
    },
    total,
  }
}
