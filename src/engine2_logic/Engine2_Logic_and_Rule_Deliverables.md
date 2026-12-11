# Engine 2 — Logic & Rule (Prashanti | 01FE24BCA114)

## 1. Responsibility
Engine 2 owns the application-level complaint rules implemented primarily in `backend/src/main/java/com/civicsense/service/ComplaintService.java`, with supporting algorithms in the utility classes listed below. The service layer is the point where validated user intent becomes a persisted complaint workflow action.

## 2. Source files inspected in the supplied project
| File | Responsibility |
|---|---|
| `backend/src/main/java/com/civicsense/service/ComplaintService.java` | Complaint submission, validation, duplicate check orchestration, department routing, SLA deadline, assignment/status/resolution/escalation workflows |
| `backend/src/main/java/com/civicsense/util/LevenshteinUtil.java` | Edit-distance based title similarity |
| `backend/src/main/java/com/civicsense/util/GeoUtil.java` | Haversine distance between latitude/longitude points |
| `backend/src/main/java/com/civicsense/util/IdGenerator.java` | Public complaint ID formatting and sequence increment |
| `backend/src/main/java/com/civicsense/model/Complaint.java` | Complaint state, fields, status helpers, SLA/duplicate/progress data |

## 3. Verified rules from source
### Submission validation
- The service reloads the citizen from the database using the supplied citizen reference; the user must exist, have role `CITIZEN`, and be active.
- Trimmed title length must be 5–200 characters.
- Trimmed description length must be 10–5000 characters.
- Location must be non-empty and at most 500 characters.
- Category is mandatory.
- Ward must resolve through `HdmcData`; the service sets normalized ward label and zone and fills coordinates from ward data when either coordinate is absent.
- The new complaint is owned by the reloaded citizen, starts as `SUBMITTED`, and has no assigned employee.
- A same-citizen/same-title repeat within 2 minutes is returned as the existing complaint (accidental double-submit guard).

### Duplicate hint algorithm
1. Reject null/blank title as no duplicate.
2. Fetch recent open complaints using `findRecentOpenComplaints(30)`.
3. If both records have coordinates, compute Haversine distance and skip candidates farther than 500 metres.
4. Compute case-insensitive Levenshtein similarity between titles.
5. `similarity >= 0.75` produces a duplicate candidate result.
6. On submit, the complaint is marked `isDuplicate=true` and linked to `parentComplaintId` only when similarity is **strictly greater than 0.85**.
7. The duplicate is still saved; this is a hint/relationship, not automatic rejection or merging.

### SLA calculation
Base hours by category:
| Category | Base SLA |
|---|---:|
| ROAD_DAMAGE | 72 |
| GARBAGE | 24 |
| STREET_LIGHT | 48 |
| WATER_LEAKAGE | 24 |
| DRAINAGE | 48 |
| PUBLIC_PROPERTY | 120 |
| SANITATION | 24 |
| OTHERS | 72 |

Priority adjustment in source:
- HIGH: base SLA multiplied by 0.5 and cast to integer hours.
- EMERGENCY: 12 hours.
- Otherwise: base SLA.
- Null priority defaults to MEDIUM.

### Category → department routing
| Category | Department code |
|---|---|
| ROAD_DAMAGE | ROADS |
| GARBAGE | SWM |
| STREET_LIGHT | HESCOM |
| WATER_LEAKAGE | WATER |
| DRAINAGE | DRAINAGE |
| PUBLIC_PROPERTY | PWD |
| SANITATION | HEALTH |
| OTHERS | GENERAL |

### Other workflow rules
The service contains methods for admin approval, assignment, rejection and status update; employee start-work and resolution submission; progress notes and help requests; citizen resolution verification; employee-stat refresh; complaint support; and escalation checks. Escalation levels are checked at 3, 7 and 15 days for Department Head, City Admin and Admin respectively. Confirm each transition's exact guard and side effects in the method before presenting it as a live demo.

## 4. Algorithm explanation
### Levenshtein similarity
The utility calculates edit distance using dynamic programming. A normalized similarity is used by the service to compare complaint titles. The dynamic-programming recurrence considers insertion, deletion and substitution. Complexity for strings of lengths m and n is O(m × n) time and O(m × n) space in the implementation.

### Haversine distance
The utility computes great-circle distance using the Haversine formula and Earth radius 6,371,000 metres. The duplicate candidate filter uses a 500-metre radius when both coordinate pairs are available.

### Complaint ID
`IdGenerator` produces IDs in the form `CS-{year}-{sequence padded to 5 digits}`. `nextComplaintId(lastSeq)` increments the supplied sequence by one. Database sequence/transaction safety must be demonstrated from the DAO/database implementation; do not claim concurrency safety based on the formatter alone.

## 5. Interface contract (service-level)
| Caller/input | Engine 2 operation | Successful result | Refusal / edge response |
|---|---|---|---|
| Citizen submit flow | `submitComplaint(complaint, imageStreams, imagePaths, citizenRef)` | Persisted `Complaint` with generated ID, category department, SLA and initial progress | SecurityException for invalid/inactive/non-citizen; IllegalArgumentException for invalid fields/category/ward; same-title repeat returns prior complaint |
| Duplicate check | `checkDuplicate(title, lat, lng)` | DuplicateResult with matched complaint details/similarity, or no-duplicate result | Null/blank title returns no-duplicate; candidates >500m skipped only when both coordinate pairs exist |
| Admin workflow | approve/assign/reject/status methods | Updated complaint workflow state | Not-found and invalid-state/access conditions; inspect exact method guards before demo |
| Employee workflow | start-work/resolution/progress/help methods | Updated work progress/resolution | Assignment/access checks; inspect exact method guards before demo |
| Citizen close-out | `citizenVerify(...)` | Verification/closure action | Must be tested against allowed status and ownership |

## 6. Hand trace template — use real code output before submission
Do not submit invented IDs or claim a run that has not happened. Populate actual values from your local running database.

| Record | Title | Lat/Lng | Candidate title | Distance | Similarity | Expected decision | Actual code result |
|---|---|---|---|---:|---:|---|---|
| P1 | `Pothole near school gate` | same ward coordinates | `Pothole near school gate` | calculate | calculate | candidate if within 500m and similarity ≥0.75; marked only if >0.85 | [Run and record] |
| P2 | `Street light not working` | same ward coordinates | `Streetlight not working` | calculate | calculate | candidate depends on computed similarity; no assumption | [Run and record] |
| P3 | `Water leak near market` | >500m apart | `Water leakage near market` | calculate | calculate | distant candidate skipped if both coordinate pairs exist | [Run and record] |

For a valid Gate 3 paper trace, select three real or seeded records, calculate distance and similarity by hand, then compare with the exact code output screenshot. Do not use the illustrative titles above as evidence.

## 7. Engine 2 boundary test set
| Test ID | Input / condition | Expected rule from source | Actual |
|---|---|---|---|
| E2-01 | null citizen reference | Refuse; citizen cannot be loaded | [Run] |
| E2-02 | user role is not CITIZEN | SecurityException | [Run] |
| E2-03 | inactive citizen | SecurityException | [Run] |
| E2-04 | title length 4 | Reject | [Run] |
| E2-05 | title length 5 | Accept this length boundary if other fields valid | [Run] |
| E2-06 | title length 200 / 201 | 200 passes length rule; 201 rejects | [Run] |
| E2-07 | description length 9 / 10 | 9 rejects; 10 passes length rule | [Run] |
| E2-08 | description length 5000 / 5001 | 5000 passes length rule; 5001 rejects | [Run] |
| E2-09 | blank / 501-char location | Reject | [Run] |
| E2-10 | missing category | Reject | [Run] |
| E2-11 | unknown ward | Reject | [Run] |
| E2-12 | same citizen + same title within 2 min | Return existing complaint | [Run] |
| E2-13 | candidate distance >500m, both coordinate pairs present | Skip candidate | [Run] |
| E2-14 | similarity exactly 0.75 | Candidate match (`>=0.75`) | [Run] |
| E2-15 | similarity exactly 0.85 | Candidate result, but submit flag condition is false (`>0.85`) | [Run] |
| E2-16 | similarity >0.85 | Mark duplicate and set parent ID on submit | [Run] |
| E2-17 | missing coordinates on either record | Geo filter not applied for that candidate | [Run] |
| E2-18 | HIGH priority | Half base SLA, integer hours | [Run] |
| E2-19 | EMERGENCY priority | 12-hour SLA | [Run] |
| E2-20 | null priority | Defaults to MEDIUM and base SLA | [Run] |

## 8. Complexity and design decision
- Levenshtein DP: O(mn) time and O(mn) memory. Appropriate for bounded complaint titles and a straightforward explainable similarity score.
- Haversine: O(1) time and O(1) space per candidate.
- Candidate scan: O(k × mn) worst-case for k recent open complaints, plus constant-time distance checks. For larger datasets, consider DB-side spatial prefiltering/indexing or a bounded candidate set, but only as future scope unless implemented.
- Rejected alternative: exact string equality alone. It misses small spelling/wording variations. Another alternative is a heavyweight external geocoding/fuzzy-search service; the current implementation stays self-contained and explainable. These are design comparisons, not claims that alternatives were benchmarked.

## 9. Viva defence (Basic → Apply → Analyze → Decision)
**Basic:** What is Engine 2? Explain the `ComplaintService` and its helper algorithms.  
**Apply:** Submit a valid complaint, then show the same-title 2-minute guard, duplicate hint, SLA and department assignment.  
**Analyze:** Explain the difference between `>=0.75` candidate detection and `>0.85` persisted duplicate marking. What happens if coordinates are missing?  
**Decision:** Why Levenshtein + Haversine instead of exact title matching? Discuss explainability, bounded title length and the scalability limit of scanning recent complaints.

## 10. Evidence still required from Prashanti
- Dated Gate 0–4 self-assessment sheets with Y/P/N and exact repository paths.
- Actual three-record paper trace with hand calculations and matching screenshots.
- Test execution output and date for Engine 2 boundary cases.
- Git commits authored by Prashanti showing genuine Engine 2 contribution.
- Any defects found, root cause, exact file/line fix and regression retest.
- Live viva demonstration and explanation of every line used.

