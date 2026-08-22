///|
/// Returns `(name, zero_based_position, length)` for the best exact hit.
/// Longer adapters win; ties preserve adapter input order.
pub fn best_adapter_match(
  sequence : String,
  adapters : Array[(String, String)],
) -> (String, Int, Int)? {
  let mut best : (String, Int, Int)? = None
  for adapter in adapters {
    let (name, value) = adapter
    if value.is_empty() {
      continue
    }
    match sequence.find(value) {
      None => ()
      Some(position) =>
        match best {
          None => best = Some((name, position, value.length()))
          Some((_, best_position, best_length)) if value.length() > best_length ||
            (value.length() == best_length && position < best_position) =>
            best = Some((name, position, value.length()))
          _ => ()
        }
    }
  }
  best
}
