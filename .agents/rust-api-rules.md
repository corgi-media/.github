# Public Rust API rules

- Record the use case and compatibility cost of a new public trait. For a trait with one implementation, identify a concrete external implementer.
- Expose typed values and errors. Keep `serde_json::Value`, string errors, and unstable third-party types out of public contracts.
- Give each concept one construction path. Name features after the top-level module they enable and document feature implications and proc-macro re-exports.
