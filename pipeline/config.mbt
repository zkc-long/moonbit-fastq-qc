///|
pub enum ConfigError {
  MinimumExceedsMaximum(minimum~ : Int, maximum~ : Int)
  NegativeThreshold(name~ : String, value~ : Int)
  RatioOutOfRange(value~ : Int)
  EmptyAdapter(side~ : String)
} derive(Debug, Eq)

///|
pub enum ConfigValidation {
  Valid
  Invalid(ConfigError)
} derive(Debug, Eq)

///|
fn invalid_if_negative(name : String, value : Int) -> ConfigValidation {
  if value < 0 {
    Invalid(NegativeThreshold(name~, value~))
  } else {
    Valid
  }
}

///|
pub fn validate_config(config : PipelineConfig) -> ConfigValidation {
  match config.filters.min_length {
    Some(value) =>
      match invalid_if_negative("min_length", value) {
        Invalid(error) => return Invalid(error)
        Valid => ()
      }
    None => ()
  }
  match config.filters.max_length {
    Some(value) =>
      match invalid_if_negative("max_length", value) {
        Invalid(error) => return Invalid(error)
        Valid => ()
      }
    None => ()
  }
  match (config.filters.min_length, config.filters.max_length) {
    (Some(minimum), Some(maximum)) if minimum > maximum =>
      return Invalid(MinimumExceedsMaximum(minimum~, maximum~))
    _ => ()
  }
  match config.filters.min_mean_quality {
    Some(value) =>
      match invalid_if_negative("min_mean_quality", value) {
        Invalid(error) => return Invalid(error)
        Valid => ()
      }
    None => ()
  }
  match config.filters.max_n_count {
    Some(value) =>
      match invalid_if_negative("max_n_count", value) {
        Invalid(error) => return Invalid(error)
        Valid => ()
      }
    None => ()
  }
  match config.filters.max_n_ratio_percent {
    Some(value) if value < 0 || value > 100 =>
      return Invalid(RatioOutOfRange(value~))
    _ => ()
  }
  match config.trim {
    None => Valid
    Some(trim) => {
      match trim.left_adapter {
        Some(value) if value.is_empty() =>
          return Invalid(EmptyAdapter(side="left"))
        _ => ()
      }
      match trim.right_adapter {
        Some(value) if value.is_empty() =>
          return Invalid(EmptyAdapter(side="right"))
        _ => ()
      }
      if trim.fixed_left < 0 {
        return Invalid(
          NegativeThreshold(name="trim_left", value=trim.fixed_left),
        )
      }
      if trim.fixed_right < 0 {
        return Invalid(
          NegativeThreshold(name="trim_right", value=trim.fixed_right),
        )
      }
      match trim.low_quality_tail {
        Some(value) if value < 0 =>
          Invalid(NegativeThreshold(name="low_quality_tail", value~))
        _ => Valid
      }
    }
  }
}
