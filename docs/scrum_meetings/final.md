[Team Scrum records](README.md) / Retrospective

# Team retrospective | What changed between releases?

In Phase 1, the team could demonstrate a destination using a single tourist account. Phase 2 required the tourist, partner and administrator to see consistent information even when a request failed.

## Lessons by contributor

| Member | What helped | What to improve next time |
|---|---|---|
| **Shahd** | Separate restaurant forms made validation easier. A fake voice service made hardware-dependent behavior repeatable in tests. | Agree on shared form fields early and prepare test doubles before building the screens. |
| **Marwa** | Shared photo widgets and sample booking data supported several screens. | Include shared imports and fixtures in the same PR as the screens that need them. |
| **Adel** | Keeping price and availability checks in one service gave both interfaces the same booking rules. | Write examples for invalid dates, capacity and weekend rates during planning. |
| **Abdullah** | Separate payment and notice tests exposed cases that a successful booking alone would miss. | Include a declined payment, refund and first notification load in every release review. |

## Final review checklist

| Owner | Remaining verification | Evidence to retain |
|---|---|---|
| Shahd | Demonstrate the partner dashboard and a rejected form submission. | Dashboard result and validation message |
| Marwa | Follow the tourist booking flow on the deployed site. | Tested commit and CI run |
| Adel | Recalculate one weekend stay and check an unavailable room. | Expected and actual totals and rejection reason |
| Abdullah | Verify the deposit refund and notice recipient after a hotel decline. | Payment status and notice record |
| Team | Reconcile outstanding issues with the Phase 2 milestone. | [Issue list](https://github.com/Marwaelakhal/Travel-guide/issues) and [milestone status](https://github.com/Marwaelakhal/Travel-guide/milestones) |

[Phase 1](phase-1-meetings.md) · [Phase 2](phase-2-meetings.md)
