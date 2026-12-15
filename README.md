# FollowThrough: Because "Fixed" Should Mean Verified

FollowThrough helps families keep track of care concerns for someone in a nursing home or assisted living facility. When staff say they've fixed a problem, the family records what they said and marks the concern **Reported fixed**. On the next visit, a different relative checks the fix and records what they saw as part of logging that visit. The concern becomes **Verified** only when a relative confirms the fix.
 
**Live app (final version):** https://followthrough-launch-a6a4a3da1d3e.herokuapp.com/

The final version is on the `launch` branch. Earlier versions are kept as Git tags: `iter2-submission` and `demo-submission`.

## Team members

| Name | UNI |
| --- | --- |
| Zoe Li | wl3019 |
| Silin Jiang | sj3484 |
| Tianming Hao | th3016 |
| Jessica Song | ys3815 |

## Try it

The quickest way is **Try a demo family** on the sign in page. It needs no account. Users get their own copy of Linda Chen's family as a guest, with a recheck waiting for them, and the copy is deleted when they leave, so other visitors' clicks never change what they see.

Users can also sign in with one of the shared demo accounts. All three are in Linda Chen's family. The password for each is `password123`.

| Account | Role | What to try |
| --- | --- | --- |
| amy@example.com | Relative | The home page shows a recheck assigned to Amy. Choose **Check fixes for Linda Chen** to answer it on its own screen with **Yes, fixed** or **No, not fixed**, or choose **Log a visit** to record the whole visit. |
| david@example.com | Organizer | The Family page shows the invite code and lets David manage who has access. David opened the water cup concern, so he can't recheck it. |
| grace@example.com | Relative | Open the Meeting brief to compare what staff reported with what the family saw. |

## Features

Iteration 1 built the core workflow. Iteration 2 adds accounts, the shared family space, recheck assignments, visit logs, and the meeting brief. The demo version adds the demo family, the toolbar and the five-step guide. The final version is built for phones: a tab bar, the quick check, dictation, and adding the app to the home screen.

| Feature | What a user can do | User stories |
| --- | --- | --- |
| Accounts | Sign up, sign in and out. Every page needs an account. | [6_accounts](features/6_accounts.feature) |
| Family space | Create a profile and become its organizer. Invite relatives with a code. Only members can see the profile. The organizer can update the facility, the room and who to talk to at the facility (shown on the profile and next to the staff response form, with a phone link), and remove a relative's access, which opens their waiting rechecks to the rest of the family. | [1_family_profile](features/1_family_profile.feature), [7_family_space](features/7_family_space.feature) |
| Signal Card | Add, edit, remove and search signals. Each one shows who last updated it. | [2_signal_card](features/2_signal_card.feature) |
| Demo family | **Try a demo family** on the sign in page signs a visitor in as a guest with a private copy of the sample family. Leaving or signing out deletes it. Guests can't join real families and real users can't join demo ones. | [11_demo](features/11_demo.feature) |
| Visit log | The one thing a visitor does. Record how the resident seemed, which signals you noticed, and notes, and check any fixes staff reported on the same form. Open a concern from a visit. | [10_visit_log](features/10_visit_log.feature) |
| Concerns | Record a problem and what "fixed" would look like. A progress bar shows where it stands. | [3_open_concern](features/3_open_concern.feature) |
| Staff responses | Record what staff said. The concern becomes Reported fixed and the recheck is assigned to another relative. | [4_staff_response](features/4_staff_response.feature), [8_recheck_assignment](features/8_recheck_assignment.feature) |
| Rechecks | The assigned relative sees the recheck first on their home page and records it while logging a visit, using the Signal Card checklist. Each recheck links back to the visit it came from. If plans change, any relative can reassign the recheck or open it to anyone in the family. | [5_recheck](features/5_recheck.feature), [8_recheck_assignment](features/8_recheck_assignment.feature), [10_visit_log](features/10_visit_log.feature) |
| Meeting brief | Pick a period and see how many fixes staff reported, how many the family verified, and each concern side by side. Print it or save it as a PDF. | [9_meeting_brief](features/9_meeting_brief.feature) |
| Quick check | Check reported fixes one at a time, full screen, with **Yes, fixed**, **No, not fixed** and **Skip for now**. Each answer is saved right away as a recheck, and skipped fixes stay on the list. Offered from the home page and the resident page. | [13_quick_check](features/13_quick_check.feature) |
| Guide and toolbar | A five-step guide for new users. A toolbar reaches every main page for the family on screen, and relatives in several families switch between them from it. | [12_guide_and_toolbar](features/12_guide_and_toolbar.feature) |
| On a phone | The toolbar becomes a tab bar at the bottom of the screen, the meeting brief turns into one card per concern, and visit choices are large enough to tap. The app can be added to the home screen and opens without the browser bar. | [pwa_spec](spec/requests/pwa_spec.rb) |
| In their own words | An optional box on the visit form, labelled with the resident's name, for what the resident said about their day or how they feel. It shows on the visit and in its own section of the meeting brief, so the resident's voice is in the meeting too. | [10_visit_log](features/10_visit_log.feature), [9_meeting_brief](features/9_meeting_brief.feature) |
| Dictation | **Dictate** next to "What did you see?" and the resident's own words turns speech into text in browsers that support speech recognition. Only the text is saved. | Browser feature, checked by hand on Chrome and Safari |

### How the core workflow fits together

```mermaid
sequenceDiagram
    actor David as David (son)
    actor Staff as Nursing staff
    actor Amy as Amy (daughter)
    participant App as FollowThrough (Rails app)
    participant DB as Database

    Note over David,DB: Tuesday visit
    David->>+App: POST care_concerns (problem, what fixed looks like)
    App->>DB: Save concern, opened by David, status open
    App-->>-David: Concern page, status Open
    Staff->>David: Says the problem is fixed
    David->>+App: POST staff_responses (who, what, when, recheck by Amy)
    App->>DB: Save response, status reported_fixed, assigned to Amy
    App-->>-David: Status Reported fixed, recheck assigned to Amy

    opt David tries to recheck his own concern
        David->>+App: POST visits (signed in as David, result for his concern)
        App-->>-David: 422, must be a different relative
    end

    Note over David,DB: Sunday visit
    Amy->>+App: GET home page
    App->>DB: Load rechecks assigned to Amy
    App-->>-Amy: Your rechecks, Water cup out of reach, Log a visit
    Amy->>+App: GET new visit page
    App-->>-Amy: Visit form with the fix to check and the Signal Card checklist
    Amy->>+App: POST visits (mood, signals, notes, result for the water cup)
    alt The fix held
        App->>DB: Save visit and recheck together, status verified
        App-->>Amy: Visit saved with 1 recheck, status Verified
    else The fix did not hold
        App->>DB: Save visit and recheck together, status not_verified
        App-->>Amy: Visit saved, concern back to Waiting for staff
    end
    deactivate App
```

Each step is covered by Cucumber: opening a concern (`3_open_concern.feature`), recording staff responses and assigning the recheck (`4_staff_response.feature`, `8_recheck_assignment.feature`), and checking fixes while logging a visit (`5_recheck.feature`). The error case is the scenario "The relative who opened the concern cannot record its recheck" in `8_recheck_assignment.feature`.

### Design changes

- **One action for a visitor.** Logging a visit and recording a recheck used to be two separate forms, so it was unclear which one a visitor should use. A visitor now only logs a visit. The visit form lists the fixes they can check (their own assignments first) with the Signal Card checklist, and saving the visit saves those rechecks with it. The concern page and the home page point to **Log a visit** instead of a separate recheck form, and each recheck links back to its visit.
- **Gentler wording for access.** The organizer now chooses **Remove access** instead of removing someone from the family, and the message says the person no longer has access to the family space and can rejoin with the invite code. The browser asks the organizer to confirm before access is removed, so a mistaken click can be cancelled.

Relatives usually open FollowThrough standing in the resident's room with a phone in one hand, so the final version is designed around that moment.

- **Built for phones.** On a small screen the toolbar moves to the bottom like an app's tab bar, the meeting brief becomes one card per concern, and every choice on the visit form is a large card. Relatives can add FollowThrough to their home screen.
- **Quick check.** Each reported fix gets its own screen: what staff said, what fixed looks like, the Signal Card checklist, and three large answers. Answering saves the recheck and moves to the next fix.
- **Dictation and the resident's own words.** Relatives can speak their visit notes instead of typing them, and write down what the resident said in their own words. We keep the text only, which also avoids storing recordings of residents.

### UI sketches

Zoe Li drew our UI sketches by hand. They are in [docs/ui-sketches.pdf](docs/ui-sketches.pdf).

| Sketch | Status |
| --- | --- |
| Signal Card | Implemented in iteration 1, search and "updated by" added in iteration 2 |
| Concern detail and recheck | Implemented in iteration 1, progress bar and recheck assignment added in iteration 2, rechecks recorded from the visit log |
| Family home (my rechecks first, open concerns) | Implemented in iteration 2 |
| Family space (members, roles, invites) | Implemented in iteration 2 with invite codes |
| Log a visit | Implemented in iteration 2, rechecks recorded on this form |
| Care plan meeting brief | Implemented in iteration 2 |

Photo uploads from the sketches are left out because Heroku does not keep uploaded files.

### Concern status

```
open ──staff response──> reported_fixed ──recheck──> verified ──recheck──> recurred
                               │
                               └──recheck──> not_verified
```

A new staff response moves an **Open**, **Not verified** or **Recurred** concern to **Reported fixed**. Once a fix is **Verified**, a recheck can only record that the problem came back. The relative who opened a concern can't record its recheck, and the recheck can only be assigned, or reassigned, to another member of the family.

See the rules in [CareConcern](app/models/care_concern.rb), [StaffResponse](app/models/staff_response.rb), [Recheck](app/models/recheck.rb) and [MeetingBrief](app/models/meeting_brief.rb), and the [model specs](spec/models/).

## Next steps

- **Test with real families.** Ask families who take turns visiting a parent to use FollowThrough on their phones for several weeks, watch how they use it, and track completed rechecks, time to verify and recurring concerns.
- **Reminders during a visit.** Reminding a relative when they arrive at the facility needs location in the background and push notifications, which browsers do not reliably allow. A native app could do this.
- **Voice memos.** Keeping the audio as well as the transcript needs file storage outside Heroku, such as Amazon S3, and the resident's consent before anything they say is recorded.

## Run locally

Install Ruby 3.3.8 and Bundler. You can use rbenv as in `hw-setup`. The app uses Rails 7.2 and SQLite locally.

```bash
git clone https://github.com/Zoeooeo/followthrough.git
cd followthrough
bundle config set --local without production  # skip the pg gem locally
bin/setup                                     # install gems, prepare databases, load sample data
bin/rails server
```

Open [localhost:3000](http://localhost:3000) and sign in with a demo account from [Try it](#try-it).

### Demo data

All names in the sample data and tests are fictional and used only for demonstration. This includes the resident (Linda Chen), her family members (David, Amy, Grace), the staff members, and the care facility (Greenview Nursing Home). Any resemblance to real people or facilities is coincidental. **Try a demo family** copies the same fictional story for each guest.

## Tests

```bash
bin/rails db:test:prepare # First setup or after a new migration
bundle exec cucumber
bundle exec rspec
```

Cucumber and Capybara run through the family workflows. RSpec covers models and HTTP requests, including who can see and change each family's records. SimpleCov combines both runs in `coverage/index.html`.

The final version has 71 Cucumber scenarios and 314 RSpec examples, all passing, with 100% line coverage (656 / 656) and 100% branch coverage (156 / 156) across both.

## Deploy to Heroku

Heroku uses PostgreSQL. Before deploying, generate and commit `Gemfile.lock` with the Linux platform.

```bash
bundle lock --add-platform x86_64-linux --add-platform ruby
git add Gemfile.lock
git commit -m "Update Gemfile.lock for Heroku"
```

```bash
heroku login
heroku create
heroku addons:create heroku-postgresql:essential-0
git push heroku main
heroku run bin/rails db:seed
heroku open
```

The release command in [Procfile](Procfile) runs the migrations. If Heroku asks for `SECRET_KEY_BASE`, run `heroku config:set SECRET_KEY_BASE="$(bin/rails secret)"`.

Demo families are deleted when the guest leaves or signs out. Guests who just close the tab leave theirs behind, so delete demo accounts older than a day with `heroku run bin/rails demo:clean_up`, or add that command to Heroku Scheduler to run daily.

### Updating an existing database

This section is only about the database. The full list of what each iteration added is under [Features](#features).

**From iteration 1.** Iteration 2 replaced typed names with accounts, so concerns and rechecks saved in iteration 1 can't be carried over. Reset the database before deploying, then load the demo data again.

```bash
bin/rails db:reset                                              # local
heroku pg:reset DATABASE_URL --confirm YOUR-APP-NAME            # Heroku, before git push heroku main
heroku run bin/rails db:seed -a YOUR-APP-NAME                   # Heroku, after the push
```

**Within iteration 2.** Later changes, such as linking each recheck to the visit it was recorded on and marking demo families, only add columns. Existing data is kept. Run `bin/rails db:migrate` locally. On Heroku the release step runs the migrations during `git push heroku main`.

## Demo version

The demo version lives on the `demo-iteration` branch and runs on its own Heroku app, so each earlier version keeps running unchanged.

- **New look.** The proposal-video blue drawn as stickers: navy outlines with a hard shadow, Nunito headings and one marigold colour for the main action. Original illustrations throughout: a family visit on the sign in page, the resident's room on her page, an icon for each kind of concern and signal (picked from its words, for example "cup" or "glasses"), an illustrated avatar for each relative and a dashed one for staff, faces for how she seemed on a visit, a progress path with three illustrated stops, and drawings for empty lists. Status colours keep their meaning (dashed orange for staff, solid green for family).
- **Toolbar.** Every page has Home, the family's name, Visits, Concerns, Brief, Family and Guide one tap away, with the current part marked. It follows the family on screen and, on the home page, the family looked at last. Someone in several families switches between them from a menu on the name.
- **Tabs on the resident page.** Rechecks due, Open concerns, Recent visits and the Signal Card are tabs instead of one long page, and the page opens on whatever needs attention first. The tabs are plain radio buttons, so they work without JavaScript.
- **Five-step guide.** New users are offered a short guide on the home page that explains the family space, the Signal Card, concerns, what staff said and checking on a visit. Guide in the toolbar opens it again.
- **Gap chart.** The meeting brief draws staff reported fixes, family verified fixes and fixes not seen as bars, with a one-line summary such as "Of 2 fixes staff reported, the family verified 1."
- **Same starting point for every take.** `bin/rails demo:reset_story` puts the shared demo accounts back to the starting story before recording.
- **Usage curves.** The app counts demos started, sign ups, concerns opened, visits logged and rechecks recorded, with no personal details. `bin/rails usage:report` prints the daily counts as CSV.

```bash
git push demo-heroku demo-iteration:main                                   # deploy the demo version
heroku run bin/rails demo:reset_story -a followthrough-demo                # before recording
heroku run bin/rails usage:report -a followthrough-demo > usage.csv        # usage curves for the deck
```

## Project structure

```
app/models/          User, Membership, Resident, SignalItem, Visit, CareConcern, StaffResponse, Recheck, MeetingBrief,
                     DemoFamily (builds and deletes each guest's sample family),
                     UsageEvent and UsageReport (daily usage counts)
app/controllers/     Resource controllers. Family records are nested under /residents/:resident_id
                     and only load for members of that family. QuickChecksController shows one reported fix per screen.
app/views/           Server-rendered pages. Everything works without JavaScript, which only adds the optional Dictate button.
db/migrate/          Table definitions
features/            Cucumber user stories and step definitions
spec/models/         Validation, permission and status-rule tests
spec/requests/       HTTP request tests, including sign-in and family access
lib/tasks/demo.rake  demo:clean_up deletes old demo families, demo:reset_story restores the shared demo
lib/tasks/usage.rake usage:report prints daily usage counts as CSV
```

## References

- Kevin Hakanson. "Sequence Diagrams enrich your understanding of distributed architectures." *AWS Architecture Blog*, August 19, 2022. https://aws.amazon.com/blogs/architecture/sequence-diagrams-enrich-your-understanding-of-distributed-architectures/
