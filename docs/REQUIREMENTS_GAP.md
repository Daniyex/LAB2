# Lab 2 compliance gap checklist

The source assignment contains 45 requirements. This project provides the core structure and a working starting implementation, but the following must be completed/verified before claiming full compliance:

- R1–R4: replace TEAM placeholders; create actual reviewed PRs, balanced commits, and GitHub Releases.
- R5–R6: add cancellation/ignored-request lifecycle handling and make every UI switch exhaustive over sealed ApiException types.
- R7–R12: test every fake/HTTP repository, ensure release logging is disabled, and prove request de-duplication and screen-disposal behavior.
- R13–R16: add exhaustive model round-trip and wrong-type tests, and add a nested catalogue object if the chosen API model is extended.
- R17–R20: use watch/read/select intentionally; implement all settings requirements and verify no unexpected theme flash.
- R21–R28: unify four-state widgets on both lists, implement API-side search, responsive grid at 600px, named routes, and token-based route selection.
- R29–R33: implement catalogue disk cache with timestamp and stale indicator; configure platform photo permission declarations; verify photo persistence; document exact package release metadata.
- R34–R38: keep every class in its own file, ensure all build methods stay below 60 lines, add the full required test matrix, zero analyzer issues, and trace documentation.
- R39–R44: configure reverse-domain application ID, Android signing, production environment, app icon/splash/name, permissions, signed split APK, symbols, and two GitHub releases.
- R45: add real screenshots and final team/contribution information to README.

The starter uses REST Countries `all` plus client-side filtering because REST Countries does not provide the same query search semantics as some catalogue APIs. If strict API-side query search is required, select a catalogue endpoint with supported search parameters or use a supported country name endpoint.
