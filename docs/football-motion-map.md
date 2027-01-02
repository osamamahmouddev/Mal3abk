# Football motion map

The same motif keeps the same meaning throughout the app. Durations below use
`AppAnimations` tokens. Stage A provides the four reusable primitives and a
demo. Screen integrations belong to stages B–E.

| Screen or surface | Motif | Trigger | Duration | Frequency |
|---|---|---|---|---|
| Cold-start splash | Floodlights, pitch lines, ball physics | First launch frame | Under 1.6 s | Once per cold start, skippable |
| Tab transitions | Pitch-line wipe | Tab selection | `page` 380 ms | Once per selection |
| Bottom navigation | Rolling ball and arrival bounce | Tab selection | `base` 260 ms | Once per selection |
| Center booking action | Ball squash and kick | Press | `fast` 160 ms | Once per press |
| Match format chips | Tactics dots | Format selection | `base` 260 ms | Once per change |
| Time slots | Scoreboard flip, whistle ring | Day/filter or slot change | `slow` 420 ms, `fast` 160 ms | Once per change |
| Search button and results | Ball dribble, net ripple, scoreboard count | Loading, then results | `slow` 420 ms, `count` 700 ms | Loading only, then once |
| Empty results / teams / bookings | Lone ball / bench / goal net | Empty state appears | `slow` 420 ms | Once; ambient motion paused off-screen |
| Recoverable / blocking errors | Yellow / red referee card | Error appears | `base` 260 ms | Once per error |
| Booking confirmed | Ball goal, net, confetti, ticket tear | Confirmation succeeds | `hero` 600 ms sequence | Once per booking, skippable |
| Upcoming booking | Scoreboard countdown, kickoff circle | Time ticks / booking enters | `slow` 420 ms | On value change only |
| Refresh / skeleton | Ball physics / turf shimmer | Refresh / loading | `slow` 420 ms bounce, `hero` 600 ms shimmer cycle | Only while active and visible |
| Favorites / ratings | Ball pop / football stars | Selection | `base` 260 ms | Once per action |
| Scrolling sections | Pitch-line draw, minute label | Section enters / scroll moves | `slow` 420 ms / scroll-driven | Once per reveal / only during scroll |
| Notifications | Whistle ring, scoreboard badge | New event | `fast` 160 ms / `slow` 420 ms | Once per event |
| Player and team profiles | Squad lineup, star pulse | First appearance / award | `slow` 420 ms | Once per appearance |

Tier 1 effects are rare and never stack. Tier 2 interactions finish within
400 ms. Tier 3 loading/ambient effects stop when inactive or off-screen.
System Reduce Motion replaces spatial motion with a static state or the
`reducedMotionFade` 120 ms token. No motif delays an action or carries unique
information.
