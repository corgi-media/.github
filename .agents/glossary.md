# Glossary

Use these terms for the corresponding concepts. Preserve upstream identifiers and quoted text.

## Media

| Term | 中文 | Meaning | Disallowed synonyms |
|---|---|---|---|
| Library | 媒体库 | A set of folders holding one kind of media | collection, catalog |
| Movie | 电影 | A single feature-length title | film |
| Collection | 合集 | A group of related movies | |
| Series | 剧集 | An episodic title with seasons | show, TV show |
| Season | 季 | An ordered group of episodes in a series | |
| Episode | 集 | One installment of a season | |
| Person | 人员 | Cast or crew member | actor, people |
| Subscription | 订阅 | A standing order to acquire future releases | watch, follow |
| Media request | 入库申请 | A user's request to add a title (`MediaRequest`) | bare "request" |
| Discovery | 发现 | Searching and browsing titles (both collected and uncollected) with unified lifecycle projection | explore |

## HTTP

| Term | 中文 | Meaning | Disallowed synonyms |
|---|---|---|---|
| Endpoint | 端点 | Builds a request and parses its response without I/O | route, api |
| Transport | 传输 | Sends an `http::Request` and returns an `http::Response` | backend, driver, adapter |
| Middleware | 中间件 | Wraps a transport call | interceptor, hook, layer |
| Client | 客户端 | A shared transport handle with optional middleware | session, agent |
| Fixture | 夹具 | A recorded real response stored under `tests/fixtures/` | mock, sample |

## Naming

- Modules that mirror a remote API keep that API's path segment (`tv`); Rust types use the terms above (`Series`).
- `Layer` is reserved for `tower::Layer` and appears only behind the `tower` feature.
