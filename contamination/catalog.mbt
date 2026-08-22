///|
pub(all) suberror CatalogError {
  MalformedAdapter(line~ : String)
  DuplicateAdapter(name~ : String)
} derive(Debug, Eq)

///|
fn catalog_has_name(catalog : Array[(String, String)], name : String) -> Bool {
  for entry in catalog {
    let (value, _) = entry
    if value == name {
      return true
    }
  }
  false
}

///|
pub fn parse_adapter_catalog(
  text : String,
) -> Array[(String, String)] raise CatalogError {
  let catalog : Array[(String, String)] = []
  for raw in text.split("\n") {
    let line = raw.to_owned().replace_all(old="\r", new="")
    if line.is_empty() || line.has_prefix("#") {
      continue
    }
    match line.find("=") {
      None => raise MalformedAdapter(line~)
      Some(index) => {
        let name = line.sub(end=index).to_owned()
        let sequence = line.sub(start=index + 1).to_owned()
        if name.is_empty() ||
          sequence.is_empty() ||
          catalog_has_name(catalog, name) {
          if catalog_has_name(catalog, name) {
            raise DuplicateAdapter(name~)
          } else {
            raise MalformedAdapter(line~)
          }
        }
        catalog.push((name, sequence))
      }
    }
  }
  catalog
}
