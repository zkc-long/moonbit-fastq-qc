///|
pub struct FilterPolicy {
  min_length : Int
  max_length : Int?
  min_mean_quality : Int
  max_n_count : Int?
  max_n_ratio_percent : Int
} derive(Debug, Eq)

///|
pub fn FilterPolicy::min_length(self : FilterPolicy) -> Int {
  self.min_length
}

///|
pub fn FilterPolicy::min_mean_quality(self : FilterPolicy) -> Int {
  self.min_mean_quality
}

///|
pub fn FilterPolicy::max_n_ratio_percent(self : FilterPolicy) -> Int {
  self.max_n_ratio_percent
}

///|
pub fn FilterPolicy::allows_length(self : FilterPolicy, length : Int) -> Bool {
  if length < self.min_length {
    false
  } else {
    match self.max_length {
      Some(maximum) => length <= maximum
      None => true
    }
  }
}

///|
pub fn FilterPolicy::name(self : FilterPolicy) -> String {
  if self.min_mean_quality >= 20 && self.max_n_ratio_percent <= 5 {
    "strict"
  } else {
    "lenient"
  }
}

///|
pub fn FilterPolicy::to_filter_config(self : FilterPolicy) -> FilterConfig {
  FilterConfig::new(
    min_length=Some(self.min_length),
    max_length=self.max_length,
    min_mean_quality=Some(self.min_mean_quality),
    max_n_count=self.max_n_count,
    max_n_ratio_percent=Some(self.max_n_ratio_percent),
  )
}

///|
pub fn strict_policy() -> FilterPolicy {
  {
    min_length: 20,
    max_length: None,
    min_mean_quality: 20,
    max_n_count: Some(0),
    max_n_ratio_percent: 5,
  }
}

///|
pub fn lenient_policy() -> FilterPolicy {
  {
    min_length: 0,
    max_length: None,
    min_mean_quality: 0,
    max_n_count: None,
    max_n_ratio_percent: 100,
  }
}
