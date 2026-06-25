# CoachLog — Personal Trainer App (scaffold)

SwiftUI + **SwiftData** scaffold for a personal-trainer iPhone/iPad app.
This first cut ships a complete **Clients** screen (list / add / edit / delete)
with on-device storage. The other three tabs are stubbed and ready to grow into.

## Why SwiftData (not UserDefaults)
The app's data is relational — clients have exercises, exercises have daily logs,
logs have sets. SwiftData is Apple's native on-device store built exactly for
this, with `@Model` types, `@Query`, and automatic persistence. UserDefaults is
only suited to tiny key/value settings, so it's the wrong tool here.

**Requires iOS 17+** (SwiftData, `ContentUnavailableView`, the 2-parameter
`onChange`). Built with Xcode 15+.

## Folder structure
```
CoachLog/
├── README.md
├── project.yml                      # optional XcodeGen config
└── CoachLog/
    ├── App/
    │   ├── CoachLogApp.swift         # @main — sets up the SwiftData ModelContainer
    │   └── RootTabView.swift         # 4-tab shell (Clients / Exercises / History / Progress)
    ├── Models/
    │   ├── Client.swift              # @Model Client + computed helpers
    │   └── Gender.swift              # enum stored as a SwiftData attribute
    ├── Features/
    │   ├── Clients/                  # ← fully built
    │   │   ├── ClientsListView.swift # searchable list, +, swipe-to-delete
    │   │   ├── ClientRowView.swift   # one row (avatar + "34 · 82 kg · Male")
    │   │   └── ClientEditView.swift  # add / edit / delete form + photo picker
    │   ├── Exercises/ExercisesView.swift        # placeholder
    │   ├── History/HistoryView.swift            # placeholder
    │   └── Progress/ProgressDashboardView.swift # placeholder
    ├── Components/
    │   ├── AvatarView.swift          # photo or coloured initials
    │   ├── LabeledTextField.swift    # "Label …… value" form row
    │   └── ComingSoonView.swift      # placeholder content
    ├── DesignSystem/
    │   ├── Theme.swift               # colours, spacing, radii (re-skin in one place)
    │   └── Color+Hex.swift           # Color(hex:) helper
    └── Support/
        └── SampleData.swift          # seed data for SwiftUI previews
```

## Open it in Xcode

### Option A — XcodeGen (fastest)
```bash
brew install xcodegen
cd CoachLog
xcodegen generate
open CoachLog.xcodeproj
```

### Option B — manual (no extra tools)
1. Xcode → **File ▸ New ▸ Project ▸ iOS App**.
   - Name: `CoachLog`  •  Interface: **SwiftUI**  •  Storage: **None**  •  Language: Swift.
2. Set the project's **Minimum Deployments** to **iOS 17.0**.
3. Delete the auto-generated `CoachLogApp.swift` and `ContentView.swift`.
4. Drag the folders inside `CoachLog/CoachLog/` (App, Models, Features, …) into the
   Xcode navigator. Tick **"Copy items if needed"** and **"Create groups."**
5. Build & run. The Clients tab is live; the list starts empty — tap **+** to add a client.

> Previews show seeded sample clients via `SampleData`; the running app starts empty.

## What works now
- Clients list backed by SwiftData `@Query`, sorted by name, with a live "N Active" count.
- Search by name.
- Add a client (sheet) → Name, Age, Weight (kg), Gender, optional photo.
- Edit an existing client; Cancel discards, Save persists.
- Delete via swipe on the list **or** the Delete button in the editor.
- Photos chosen with `PhotosPicker`, stored as `Data` on the client.

## Suggested next steps
1. **Exercise model** — `@Model Exercise { name, category (Push/Pull/Legs), icon, equipment }`,
   then build the Exercises grid + add/edit (the mockup's icon cards).
2. **Logging** — `TrainingDay` → `ExerciseLog` → `ExerciseSet (weight, reps)`, with a
   `client` relationship back to `Client`. Powers the "Today's log" / history screens.
3. **Progress graphs** — use **Swift Charts** over the logged sets (top-set per session,
   personal best, session count), matching the Progress mockup.
4. **iPad** — consider swapping `NavigationStack` for `NavigationSplitView` for a
   two-column layout on larger screens.
