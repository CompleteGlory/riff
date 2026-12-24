# Riff redesign

301 screens on nine boards. Each SVG drops straight onto a Figma page: text
stays editable, icons are vectors, and layers are named after what they are.

| Board | Screens | Covers |
|---|---|---|
| `01-chat` | 39 | Compose box in every mode, message types, replies, reactions, edited and deleted, delivery, voice speeds, requests, offline |
| `02-messages-and-groups` | 37 | Chat list, requests, search, group chats, creating and editing a group |
| `03-search-and-explore` | 19 | Genres, instruments, every tile, results, no results, offline |
| `04-profile` | 37 | Yours and other people's, private, blocked, reports, Spotify, follower lists |
| `05-settings` | 48 | Menu, app, account, password, delete account, profile, blocked, bug, feature, policy, about |
| `06-sign-in-and-onboarding` | 47 | Login, sign up, code, reset, instruments, genres, photo, people to follow |
| `07-feed-and-posts` | 37 | Feed, link and shared posts, comments, reports, sharing |
| `08-new-post-camera-and-reels` | 24 | New and edited posts, camera, gallery, reels |
| `09-notifications` | 13 | Every kind, permission off, flagged posts and comments |

`previews/` has a PNG of each. Install General Sans (Medium) before importing,
or Figma swaps the font.

## Rules the screens follow

- Colour comes from the music: each genre owns one. Lime (`#C6FF00`) is only for
  the main action and anything playing or live. In light mode, lime text becomes
  `#5B7300` so it stays readable.
- Instruments are the pictures. A post, tile or empty screen without a photo
  uses the app's own instrument art on its genre colour.
- Dark is drawn in full. Light is drawn for the main screens, and the same
  colour swaps give the rest.
