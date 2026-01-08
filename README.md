# flutter_journal_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Connect a Flutter app to a Spring Boot REST API
## Overview

## Goal: 
Connect a Flutter app to a Spring Boot REST API so requests, responses, auth, and formats align reliably.
## Main requirements: 
reachable base URL, matching endpoint paths, agreed JSON shapes/types, correct headers (Content-Type/Accept/Authorization), consistent date/number formats, and CORS/SSL configured.

## Prerequisites (Backend)

## CORS: 
Enable CORS on Spring Boot (controller or global) so Flutter (web/emulator/device) can call the API.

## Base URL & Port: 
Know exact base URL (scheme + host + port) used in dev and production.

## Endpoints: 
Document each endpoint path and HTTP method (e.g., GET /api/journals, POST /api/journals).

## Media type: 
API must send/accept application/json (UTF-8).

## Auth scheme: 
Decide on auth (e.g., JWT in Authorization: Bearer <token>).

## Date/time format: 
Use a canonical format like ISO-8601 (e.g., 2026-01-08T12:34:56Z).

## Error format: 
Standardize error body (fields like code, message, errors[]) so Flutter can parse errors.





## What must be the same (backend <-> Flutter)

## Base URL & port: 
exact host/port used by Flutter (special cases: Android emulator 10.0.2.2, Genymotion 10.0.3.2, iOS simulator localhost).
## Endpoint paths & HTTP methods: 
must match exactly (including trailing segments).

## JSON field names and types: 
keys and primitive types (int/double/string/bool) must match; if names differ, either change backend names or map them in Flutter.

## Date format & timezone: 
must agree (ISO-8601 recommended).

## Header names & auth scheme: 
Content-Type, Accept, and Authorization key and format must match.

## Pagination/query parameter names: (e.g., page, size, sort) must be agreed.

## Enum/string values: 
textual enum values must be identical or mapped.
Character encoding: UTF-8.




## Step-by-step: backend and Flutter setup

## Backend: expose a clear API contract

Create or export OpenAPI/Swagger spec (recommended). This documents paths, request/response schemas, status codes.
Ensure DTO JSON property names are stable (use @JsonProperty if you want different Java names).
Enable CORS for dev and set appropriate production origins.
Return consistent error responses and status codes (400, 401, 403, 404, 500).
If using HTTPS in production, have valid certs; for dev with self-signed certs consider configuring trust (or use plain HTTP only on local dev).


## Backend: auth & tokens

Issue JWTs or session tokens. Standardize the header: Authorization: Bearer <token>.
Define token expiry and refresh flow (refresh endpoint if needed).
For mobile, prefer JWT with short expiry + refresh token, or OAuth2 flows for advanced auth.


## Flutter: environment & base URL configuration

Store base URLs per environment (dev/staging/prod). Use a config file or compile-time flavors.
Example constants: const baseUrl = 'http://10.0.2.2:8080/api'; for Android emulator dev.
For physical devices, use machine LAN IP: http://192.168.1.10:8080.


## Flutter: dependencies

Simple: package:http for basic calls.
Advanced: dio for interceptors and multipart, or retrofit + dio + json_serializable for typed API clients and generation.
Add flutter_secure_storage or flutter_dotenv for secrets/config.


## Flutter: models & JSON mapping

Mirror backend DTOs as Dart classes with the same JSON keys.
Use json_serializable (recommended) or manual fromJson/toJson.
Ensure numeric types match: backend Long -> Dart int, BigDecimal/double -> Dart double.
Dates: use DateTime.parse() for ISO-8601 and toIso8601String() for sending.


## Flutter: HTTP client and headers

Always send Content-Type: application/json; charset=utf-8 and Accept: application/json.
Add Authorization header when required.
Use a single ApiClient or service (JournalService) to centralize base URL, interceptors, retry, and error handling.


## Flutter: sample minimal GET/POST (using http)

GET entries:
Request: GET {baseUrl}/journals
Parse JSON array -> list of Dart models.
POST new entry:
Request: POST {baseUrl}/journals body = JSON of model.
Expect 201 Created with new resource or 200 with saved JSON.


## Flutter: example error handling

If response.statusCode >= 400, parse error JSON and surface user-friendly message.
Handle network timeouts, connectivity errors, and parse exceptions.


## Testing & debugging

Use Postman/Insomnia to test endpoints first, confirm JSON shape and headers.
From Android emulator use 10.0.2.2:8080 to reach host.
Inspect logs on Spring Boot and Flutter (use flutter run --verbose).
If CORS blocked for web builds, adjust backend CORS.


## Production considerations

Use HTTPS, HSTS, certificate pinning for mobile if required.
Use token refresh flows and store refresh tokens in secure storage.
Rate limiting, retries with backoff, exponential retry for transient errors.
