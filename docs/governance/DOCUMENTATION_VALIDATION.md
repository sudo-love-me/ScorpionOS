# Documentation and governance validation

The workflow runs on relevant pull requests and pushes to `main`, and can be
started manually.

## Checks performed

- Validates exact CSV headers, row structure, and unique non-empty identifiers
  in the requirements, traceability, test, risk, and AI contribution registers.
- Requires every requirement to have a traceability-matrix row.
- Checks test and risk identifiers referenced by the matrix and requirement
  identifiers referenced by the test register.
- Checks simple inline Markdown links and images for local target existence and
  repository-boundary traversal. Fenced code blocks are ignored.
- Parses GitHub workflow and issue-form YAML files with Ruby's standard YAML
  parser. This is syntax validation, not GitHub schema or UI validation.

## Deliberate limits

The link checker is not a full CommonMark parser. Reference-style links, raw
HTML links, complex nested-parenthesis destinations, heading-fragment
verification, and external URL availability are outside its scope. A passing
workflow is evidence only for the checks listed above; it is not a complete
editorial, accessibility, link-availability, or GitHub schema audit.

The workflow uses the existing pinned checkout action, standard runner tools,
read-only repository permissions, and no secrets.
