#import "../../lib.typ": section, source-list
// Порядок в словаре намеренно отличается от порядка первого упоминания.
// Страницы в отсылках соответствуют нумерации текстовых версий RFC.
#let rfc(id, description) = [
  RFC #id. #description — DOI 10.17487/RFC#id. —
  URL: #link("https://www.rfc-editor.org/rfc/rfc" + str(id) + ".txt") (дата обращения: 13.12.2026).
]
#section[Список использованных источников]
#let records = (
  csv: rfc(4180)[Common Format and MIME Type for Comma-Separated Values (CSV) Files / Y.~Shafranovich. — IETF, 2005.],
  http: rfc(9110)[HTTP Semantics / ed. by R.~Fielding, M.~Nottingham, J.~Reschke. — IETF, 2022.],
  json: rfc(8259)[The JavaScript Object Notation (JSON) Data Interchange Format / ed. by T.~Bray. — IETF, 2017.],
  uri: rfc(3986)[Uniform Resource Identifier (URI): Generic Syntax / T.~Berners-Lee, R.~Fielding, L.~Masinter. — IETF, 2005.],
)
#source-list(records)
