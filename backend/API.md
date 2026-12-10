# SHAFARAH API Contract

Base URL: `http://localhost:3000`. JSON success envelope: `{ "data": ... }`.
Error envelope: `{ "error": { "code": "STRING", "message": "Bahasa Indonesia" } }`.
Protected endpoints require `Authorization: Bearer <accessToken>`. IDs are UUID strings.
Lists use `limit` and `offset` query parameters (default limit 20, offset 0; hard cap 100). All list endpoints accept `limit` (1–100, default 20) and `offset` (default 0); first-party Flutter calls currently request the first page.

## Authentication
| Method | Path | Auth | Request | Response data |
|---|---|---|---|---|
| POST | `/api/auth/register` | No | `{name,email,phone?,password}` | `{user,accessToken,refreshToken}` |
| POST | `/api/auth/login` | No | `{email,password}` | `{user,accessToken,refreshToken}` |
| POST | `/api/auth/forgot-password` | No | `{email}` | `{message,resetToken?}`; resetToken only in development |
| POST | `/api/auth/reset-password` | No | `{token,password}` | `{message}` |
| POST | `/api/auth/refresh` | No | `{refreshToken}` | `{user,accessToken,refreshToken}` |
| POST | `/api/auth/logout` | Yes | `{refreshToken?}` | `{message}` |
| GET | `/api/profile` | Yes | — | `{id,name,email,phone}` |
| PUT | `/api/profile` | Yes | `{name,phone?}` | Updated user |

Forgot-password returns the token only in development for local testing. A production deployment must send it using a verified email/SMS provider and must not expose it in the HTTP response.

## Journey and travel
| Method | Path | Request / query | Response |
|---|---|---|---|
| GET | `/api/travel/current` | — | `{id,title}` |
| GET | `/api/travel/members` | — | `TravelMember[]` |
| POST | `/api/travel/invitations` | `{contact}` | `{id,inviteCode,status,expiresInHours}` |
| POST | `/api/travel/invitations/respond` | `{inviteCode,status:'active'|'rejected'}` | `{status}` |
| GET | `/api/itinerary` | `?limit=&offset=` | `ItineraryItem[]` |
| POST | `/api/itinerary` | `{title,place,startsAt,notes?,status?}` | `ItineraryItem` |
| DELETE | `/api/itinerary/:id` | — | `{deleted:true}` |
| GET | `/api/trains` | `?from=&to=&date=&limit=&offset=` | `TrainSchedule[]` |
| GET | `/api/hotels` | `?city=&sort=price|rating&latitude=&longitude=&limit=&offset=` | `Hotel[]`, includes server Haversine distance when coordinates supplied |
| GET | `/api/documents` | `?limit=&offset=` | `Document[]` |
| GET | `/api/manasik` | `?limit=&offset=` | `ManasikStep[]` |

## Finance
| Method | Path | Request | Response |
|---|---|---|---|
| GET | `/api/budgets` | `?limit=&offset=` | `Budget[]` with calculated `spent` |
| PUT | `/api/budgets` | `{category,amount}` | Updated `Budget` |
| GET | `/api/expenses` | `?limit=&offset=` | `Expense[]` |
| POST | `/api/expenses` | `{title,category,amount,date,note?}` | Created `Expense` |
| PUT | `/api/expenses/:id` | `{title,category,amount,date,note?}` | Updated `Expense` |
| DELETE | `/api/expenses/:id` | — | `{deleted:true}` |
| GET | `/api/exchange-rates/latest` | — | `{id,base,quote,rate,updatedAt}` |

Categories: `transportasi`, `akomodasi`, `makan`, `oleh-oleh`, `lain-lain`. Currency amounts use decimal values in IDR; Haramain fares and hotel prices are in SAR.

## Crowd reports
| Method | Path | Request | Response |
|---|---|---|---|
| GET | `/api/crowd-reports` | `?limit=&offset=` | Active `CrowdReport[]` |
| POST | `/api/crowd-reports` | `{area:'Mataf'|'Sa’i',level:'lengang'|'sedang'|'ramai',note?}` | Created report; expires after 30 minutes |

Rate limit: maximum 8 report submissions per user/IP window of one hour at the API edge; the repository also records the user ID. The production deployment should enforce per-user rate limits in Redis/database as well.

## Location REST
| Method | Path | Request | Response |
|---|---|---|---|
| POST | `/api/location/consent` | `{journeyId}` | `{accepted:true}`; records explicit consent for this journey |\n| POST | `/api/location/stop` | — | `{sharing:false}`; deletes latest position and revokes consent |

## Socket.IO contract
Connect to the same host as REST using Socket.IO and `auth: { token: <JWT access token> }`. JWT is verified by the socket middleware.

| Direction | Event | Payload | Behavior |
|---|---|---|---|
| Client → Server | `location:join` | `{journeyId}` | Checks owner or active member, joins `journey:<journeyId>`, returns snapshot |
| Server → Client | `location:snapshot` | `{journeyId,locations:[{userId,latitude,longitude,accuracy,updatedAt}]}` | Current latest positions only |
| Client → Server | `location:update` | `{journeyId,latitude,longitude,accuracy}` | Saves latest position and broadcasts to authorized room peers |
| Server → Client | `location:updated` | `{userId,latitude,longitude,accuracy,updatedAt}` | Real-time location update |
| Client → Server | `location:stop` | `{journeyId}` | Deletes current location and leaves room |
| Server → Client | `location:stopped` | `{userId}` | A member stopped sharing |
| Server → Client | `location:error` | `{code,message}` | Validation or authorization failure |

No location history is stored. A deployment must also run periodic cleanup for stale `live_locations` rows and should set an inactivity TTL.

## Common errors
- `AUTH_REQUIRED` / `TOKEN_INVALID` / `REFRESH_INVALID`: authenticate again.
- `VALIDATION_ERROR`: request fields or values invalid.
- `EMAIL_EXISTS` / `INVALID_CREDENTIALS`: authentication rejected.
- `RATE_LIMITED`: wait before retry.
- `NOT_FOUND` / `INVITATION_NOT_FOUND`: resource not found or no longer available.
- `FORBIDDEN`: user is not an active journey member.
- `INTERNAL_ERROR`: unexpected server error.

All request schemas are strict Zod objects at the body boundary. Unknown body fields are rejected.
