<!-- Read when: Naming a public type, module, field, or documentation section. -->
# Glossary

Use the first column in code and English documentation, and the second column in Chinese documentation. Never use words in the last column for that concept. Preserve upstream API path segments, JSON keys, and external citations verbatim.

## Media

| Term | 中文 | Meaning | Disallowed synonyms |
|---|---|---|---|
| Library | 媒体库 | A set of folders holding one kind of media | collection, catalog |
| Movie | 电影 | A single feature-length title | film |
| Series | 剧集 | An episodic title with seasons | show, TV show |
| Season | 季 | An ordered group of episodes in a series | |
| Episode | 集 | One installment of a season | |
| Person | 人物 | Cast or crew member | actor, people |
| Subscription | 订阅 | A standing order to acquire future releases | watch, follow |
| Media request | 求片 | A user's ask to add a title; type `MediaRequest` | bare "request" |
| Discovery | 发现 | Browsing titles not yet in any library | explore |

## HTTP

| Term | 中文 | Meaning | Disallowed synonyms |
|---|---|---|---|
| Endpoint | 端点 | Sans-IO description of one API operation: builds the request, parses the response | route, api |
| Transport | 传输 | Sends an `http::Request` and returns an `http::Response` | backend, driver, adapter |
| Middleware | 中间件 | Wraps a transport call; runs before and after it | interceptor, hook, layer |
| Client | 客户端 | A transport, a middleware stack, and a base URL | session, agent |
| Fixture | 夹具 | A recorded real response stored under `tests/fixtures/` | mock, sample |

## Naming

- Modules that mirror a remote API keep that API's path segment (`tv`); Rust types use the terms above (`Series`).
- `Layer` is reserved for `tower::Layer` and appears only behind the `tower` feature.
