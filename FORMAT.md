# `inkface/1`: custom faces as JSON

This is the format's published description. Like the faces here, it's dedicated to the public
domain under [CC0 1.0](LICENSE): use it, copy it, or write your own renderer from it.

A custom face is one JSON document. The InkDesk app reads it, draws it with live data and sends
the result to the display as an ordinary frame, exactly like a built-in face. The display never
sees the JSON.

Faces are data, not code. The format has no scripts, no network access and no loops beyond a
capped repeat, so a face from a stranger can't do anything but draw. App Store guideline 2.5.2
forbids downloading code, so community faces must stay that way.

The node set is small and plain on purpose. A web previewer or an Android client should render
the same document the same way. InkDesk's renderer is the reference renderer: it follows the
layout rules and fonts below, and the app, the hub, this repository's `inkface` tool and the
[face editor](https://andreisimedre.github.io/inkdesk-faces/editor/) all draw with it.

Files use the extension `.inkface` (UTI `dev.inkdesk.inkface`, which conforms to `public.json`).
Examples are the gallery's faces, in [`faces/`](faces/).

## A whole face

```json
{
  "format": "inkface/1",
  "id": "dev.inkdesk.focus-clock",
  "name": "Focus clock",
  "author": "InkDesk",
  "version": 1,
  "description": "A big clock, your next meeting and how many reminders are open.",
  "settings": ["use24Hour"],
  "actions": ["completeTopReminder", "refreshNow"],
  "defaults": { "update": "every15Minutes", "buttonA": "completeTopReminder" },
  "root": {
    "vstack": [
      { "text": "{{now:EEEE d MMMM}}", "size": 20, "weight": "bold" },
      { "clock": 104, "weight": "bold" },
      { "rule": 3 },
      { "if": "calendar.nextEvent",
        "then": { "text": "{{calendar.nextEvent.start:time}} {{calendar.nextEvent.title}}", "size": 24, "weight": "semibold", "lines": 2 },
        "else": { "text": "Nothing coming up", "size": 24 } },
      { "spacer": 0 },
      { "text": "{{reminders.open.openCount}} open", "size": 18, "weight": "bold" }
    ],
    "spacing": 8,
    "padding": 22
  }
}
```

## Top level

| Field | Required | Type | Meaning |
|---|---|---|---|
| `format` | yes | `"inkface/1"` | Any other value is refused. A later format gets a new number |
| `id` | yes | string | Lower-case, reverse-DNS style, with at least one dot: `^[a-z0-9][a-z0-9-]*(\.[a-z0-9][a-z0-9-]*)+$`, at most 64 characters. Pages store it, so keep it for good. Built-in faces have ids without a dot, so a custom face can never take one |
| `name` | yes | string, 1–40 characters | Shown in the app |
| `author` | no | string, up to 40 characters | |
| `version` | no | integer ≥ 1, default 1 | Bump it when you publish a change. Installing a face whose id is already installed replaces it, after the app asks |
| `description` | no | string, up to 200 characters | |
| `bindings` | no | object | Short names for data paths, e.g. `{ "ev": "calendar.nextEvent" }`, then `{{ev.title}}`. A name is `[a-z][A-Za-z0-9]*` and can't hide a root (see Data) |
| `settings` | no | array | Settings shown in Face settings, from `use24Hour`, `temperatureUnit`, `weeklyGoal`, `weekStart` |
| `updates` | no | array | Update rules offered, from `onChange`, `every15Minutes`, `hourly`. Default: all three |
| `actions` | no | array | What Button A can do, from `refreshNow` and `completeTopReminder`. "Nothing" is always offered. `completeTopReminder` needs the face to read `reminders.open` |
| `defaults` | no | object | A new page's settings: `update`, `buttonA`, `use24Hour`, `temperatureUnit`, `weeklyGoalKm` (5–300), `weekStartsMonday`. `update` and `buttonA` must be ones the face offers. Default update: the first rule offered; default Button A: the first action, or nothing |
| `root` | yes | node | What to draw |

Unknown fields are refused, at every level, so a typo fails at import instead of drawing wrong.

## Drawing

The face is drawn at 400 × 300 points, one point per panel pixel, black on white, and sent at
the depth the display uses: 1 bit, or 2 bits (four grays) where the display takes them and gray
pages are on. The battery badge corner (x 280–400, y 0–20) is covered by the display's battery
badge, so keep anything important out of it. Use sizes of at least 15 and lines of at least 2: thinner
strokes break up on the panel.

A node is an object whose type is one of the keys below. The type key holds the node's main
value; the rest of the node's keys are its properties.

| Node | Main value | Properties |
|---|---|---|
| `vstack`, `hstack`, `zstack` | array of nodes (up to 40) | `spacing` (0–200, default 8), `align` (see below) |
| `text` | template | `size` (8–200, default 20), `weight`, `font`, `lines` (1–10), `align`, `caps`, `minScale` (0.3–1), `color` |
| `clock` | size (8–200) | `weight`, `color`, `align`. The time as HH:MM in a monospaced font, in a box always as wide as `88:88`; `align` places the box. See Device clock |
| `icon` | template naming an icon | `size` (8–200, default 24), `weight`, `color` |
| `progress` | template giving a number | `max` (number or template, default 1), `height` (8–60, default 22) |
| `rule` | thickness (1–20) | `color`. A line across a `vstack`, or down an `hstack` |
| `spacer` | minimum length (0–300) | |
| `box` | node | `border` (0–20), `radius` (0–60), `fill` (a colour, default `white`) |
| `if` | condition (see below) | `then` (node, required), `else` (node) |
| `each` | data path to a list | `item` (node, required), `max` (1–10, default 3), `spacing` (0–200, default 6). Draws `item` once per element, stacked down the page |
| `image` | name of an `image` source | `crop`. `inkface/2` only: the source's picture (below, "Image sources") |

Every node also takes:

- `padding`: 0–200, on all sides.
- `width` and `height`: a fixed size, 1–400.
- `wide`: `true` makes the node take the full width.

The other properties take these values:

- **`weight`**: `regular`, `medium`, `semibold`, `bold`, `heavy` or `black`.
- **`font`**: `sans`, `mono`, `serif` or `rounded`.
- **`color`** and `fill`: `black`, `dark`, `light` or `white`. `color` defaults to `black`; use
  `white` on a black or dark `box`. `dark` and `light` are the panel's two grays at 2 bits. At
  1 bit a face must still read, so there `dark` and `light` text, icons, clocks and rules draw
  black, a `dark` fill draws black and a `light` fill white. Avoid `white` on `light`: at 1 bit
  it vanishes. The device clock's digits are always 1 bit, so a `dark` or `light` `clock`
  shows black digits. (The grays were added in December 2026: an older app or hub refuses a
  face that uses them.)
- **`align`** on `text` and `clock`: `leading`, `center` or `trailing`. It also makes the node take the full width.
- **`align`** on stacks:
  - `vstack`: `leading` (default), `center` or `trailing`.
  - `hstack`: `center` (default), `top`, `bottom` or `baseline`.
  - `zstack`: `topLeading` (default), `top`, `topTrailing`, `leading`, `center`, `trailing`, `bottomLeading`, `bottom` or `bottomTrailing`.
- **`caps`**: `true` draws the text in capitals, spaced out, like the built-in faces' headings.

**Fonts.** Faces draw with these open fonts:

| `font` | Family | Weights |
|---|---|---|
| `sans` | Inter | all six |
| `mono` | JetBrains Mono | up to `heavy`; `black` draws as `heavy` |
| `serif` | Source Serif 4 | all six |
| `rounded` | Nunito | all six |

`clock` always uses `mono`. Icons come from Phosphor: its regular weight for
`regular` and `medium`, its bold weight for `semibold` and heavier, drawn at 1.25 times the
icon's `size` so an icon takes about the room an SF Symbol of that size does.

**Icons** are named from a fixed list, so every renderer can draw them:

- **Weather:** `sun.max`, `moon.stars`, `cloud.sun`, `cloud.moon`, `cloud`, `cloud.fog`, `cloud.drizzle`, `cloud.rain`, `cloud.heavyrain`, `cloud.snow`, `cloud.bolt.rain`.
- **Everything else:** `checklist`, `circle`, `checkmark.circle`, `calendar`, `clock`, `alarm`, `timer`, `figure.run`, `heart`, `bolt`, `house`, `bell`, `star`, `flag`, `music.note`, `envelope`, `book`, `cup.and.saucer`, `drop`, `flame`, `leaf`, `target`, `umbrella`, `thermometer`, `sunrise`, `sunset`, `wind`, `snowflake`, `printer`, `cart`, `briefcase`, `person`, `location`.

`{{weather.now.symbol}}` always gives a name from the list. A name that isn't on the list is refused at import; one that only turns up at render time draws nothing.

## Layout

A parent offers each child a size, the child takes the size it needs within that, and the parent
places it. The face is offered 400 × 300 and drawn from the top-left corner.

- **`text`** is as wide as its longest line, and no wider than offered. It wraps at spaces; a
  word longer than a line breaks between letters. It keeps to `lines`, and to the lines that fit
  the height offered, but always shows one. Text that doesn't fit ends the last line with `…`.
  With `minScale`, the size first shrinks, 2% at a time, down to `size × minScale`. A line is the
  font's ascent, descent and line gap tall, rounded up.
- **`clock`** is as wide as `88:88` in its font. It is as tall as its digits (the font's cap height) with an eighth of its size above and below, whatever the font's line spacing, so a big clock takes the same room in every renderer.
- **`icon`** is its glyph's width and the icon font's height at `size`.
- **`progress`** takes the full width offered and is `height` tall. **`rule`** takes the full
  width offered (in a `vstack`) or the full height (in an `hstack`), and `thickness` the other way.
- **`spacer`** takes everything offered along its stack, and at least its minimum; nothing across
  it. Outside a stack it takes everything offered.
- **`vstack`** and **`hstack`** offer space to the children whose size changes least between
  being offered nothing and everything first. Each child is offered an equal share of what is
  left after the spacing and the children already sized. A stack is as long as its children and
  the spacing between them, and as wide as its widest child. An `if` that draws nothing, and an
  icon whose name turns out unknown, take no space and no spacing.
- **`zstack`** offers every child its whole size, is as big as its biggest child, and places each
  by `align`.
- **`align`** on `text` and `clock` takes the full width offered and places the text in it; lines
  of wrapped text line up the same way.
- An `hstack` with `align: baseline` lines up its children's first baselines. A node without text
  has its baseline at its bottom.

Every node's `padding`, `width`/`height` and `wide` apply in that order, from the inside out:

- `padding` offers the node the size less the padding on each side, then adds it back;
- `width` and `height` offer that size and take it, with the content centred in it;
- `wide` takes the full width offered, with the content at the leading edge.

A `box` applies its own `padding`, `width`, `height` and `wide` inside its fill and border.

## Data

Text, icons, `progress`, `if` and `each` read data through **templates**: text with `{{path}}` or
`{{path:format}}` in it. A path names a value:

| Path | Type | Data |
|---|---|---|
| `now` | date | The time the face is drawn |
| `options.use24Hour`, `options.weekStartsMonday` | yes/no | The page's settings |
| `options.temperatureUnit` | text | `celsius` or `fahrenheit` |
| `options.weeklyGoalKm` | number | |
| `health.run.week` | object | This week's runs: `distanceKm`, `runs`, `weekStart` (date) |
| `health.run.last` | object | The last run: `date`, `distanceKm`, `duration` (seconds), `pace` (seconds per km) |
| `calendar.nextEvent` | object | `title`, `start`, `end`, `location`, `isAllDay` |
| `reminders.open` | object | `openCount`, `top` (list of up to 3: `title`, `due`) |
| `weather.now` | object | `temperature`, `high`, `low` (°C), `precipitationChance` (%), `condition`, `symbol`, `place` |
| `item`, `index` | | Inside `each`: the current element, and its number from 1 |

A list element is reached by its number from 0: `reminders.open.top.0.title`. Every path is
checked at import against this table, so a misspelt one fails there.

The app asks for the permissions that the paths a face uses need (Health, Calendar, Reminders,
location), and draws the face again when that data changes.

**Formats**, after a colon:

- **Dates:**
  - `time`: `HH:mm` or `h:mm`, following the page's 24-hour setting.
  - `time24`: always `HH:mm`.
  - `time12`: `h:mm a`.
  - `relative`: "in 25 min", "2 h ago".
  - Anything else is a date pattern such as `EEE d MMM`, up to 40 characters, in English. Its letters are `y` (year: `yy` 26, `y` or `yyyy` 2026), `M` or `L` (month: `M` 12, `MM` 12, `MMM` Dec, `MMMM` December, `MMMMM` D), `d` (day), `E` (`EEE` Mon, `EEEE` Monday, `EEEEE` M, `EEEEEE` Mo), `a` (AM or PM), `H` (hour 0–23), `h` (hour 1–12), `m` (minute) and `s` (second); two letters pad a number to two digits. A longer run than these is refused (`ddd`, `aa`). Spaces and `.,:/-` are kept, and text in single quotes is kept as it is.
  - Without a format a date shows as `time`.
- **Numbers:**
  - `0` to `3`: that many decimal places.
  - `temp`: converted to the page's temperature unit and rounded. Add the `°` yourself.
  - `duration`: seconds as `h:mm:ss` or `m:ss`.
  - `hm`: seconds as whole minutes with units, rounded down: `29 min`, `1 h 12 min`, `2 h`. Use it where `m:ss` could be read as a time of day.
  - Without a format a number shows whole if it is whole, otherwise with one decimal.
- **Text:** `upper` or `lower`.

A value that is missing when the face is drawn shows as `–`. Missing means no permission, nothing
fetched yet, or no next event. Use `if` to draw something better.

**Conditions** in `if` are a path, or `!` and a path. A path is true when its value is present
and:

- yes/no: yes;
- a number: not 0;
- text or a list: not empty;
- anything else: always true.

`{ "if": "calendar.nextEvent", ... }` draws `then` when there is a next event.

## When a face is drawn again

A face is drawn again and sent when:

- the data it reads changes;
- its page's update rule comes round (every 15 minutes, hourly);
- at midnight, if it reads `now`.

A time in a `text` node is only as fresh as the update rule. For a clock that keeps the minute,
use the `clock` node.

## Device clock

A face with one `clock` node gets the device clock, as Clock + weather does. The app renders the
node's digits once, and the display updates the time every minute on its own, even with the phone
away.

This only applies while the page's 24-hour setting is on (the default), because the display swaps
digits in fixed places. With it off, the clock node shows `h:mm` at the update rule's pace. A face
can have at most one `clock` node.

## Limits

Each face must stay within these limits:

- the file is at most 64 KiB;
- at most 300 nodes, nested at most 20 deep;
- at most 400 characters in one template.

A face that takes longer than 1.5 s to draw on the phone is refused at import. The app has a few
seconds in the background for each display wake, and every page shares them.

## `inkface/2`: sources (hub pages)

`"format": "inkface/2"` adds four things for faces the hub draws: settings of its own,
**sources**, which fetch JSON or pictures over HTTP or take values pushed to the hub,
**buttons**, which send a request when a button is pressed on the page, and **accounts**, which
sign in to a service such as Strava. The hub reads `inkface/2`; the app still reads only
`inkface/1`. Everything above holds, except that `inkface/2` doesn't refuse objects in `settings`
or the `sources`, `buttons` and `accounts` fields. Examples are the gallery's hub faces, in [`faces/`](faces/): the ones
whose id starts with `dev.inkdesk.hub.`.

```json
"settings": [
  "use24Hour",
  { "id": "moonraker", "kind": "url", "name": "Moonraker address" },
  { "id": "apiKey", "kind": "secret", "name": "API key (if Moonraker asks for one)" }
],
"sources": {
  "printer": {
    "http": "{{settings.moonraker}}/printer/objects/query?print_stats&display_status",
    "headers": { "X-Api-Key": "{{settings.apiKey}}" },
    "every": 30,
    "fields": {
      "state": { "path": "result.status.print_stats.state", "type": "text",
                 "map": { "printing": "Printing", "paused": "Paused" } },
      "percent": { "path": "result.status.display_status.progress", "type": "number", "scale": 100 }
    }
  }
}
```

**Settings** given as objects, up to 8:

| Field | Meaning |
|---|---|
| `id` | A letter then letters or digits, up to 32 characters |
| `kind` | `text`, `url` (an address like `http://192.168.1.20:7125`: scheme, host, port and maybe a path) or `secret` (an API key or token) |
| `name` | Shown where the setting is asked for, up to 40 characters |
| `default` | Optional; not for secrets |

Text and url settings can be drawn: `{{settings.place}}`. A secret can only be used by a source.

**Sources**, up to 4, each a data root named by its key (a letter then letters or digits, not a
name a root already uses, such as `weather`):

| Field | Meaning |
|---|---|
| `http` | The address. It reads settings only, as `{{settings.id}}`. Its host is either written out in the face (`https://api.open-meteo.com/...`), or is a `url` setting at the very start, followed by a path. Other settings are percent-encoded where they appear |
| `headers` | Optional, up to 8, also reading settings only. A header whose setting isn't set is left out. `Host`, `Content-Length`, `Transfer-Encoding` and `Connection` can't be set |
| `pushed` | `true` for a source whose values are sent to the hub, in place of `http` and `headers` (below, "Pushed sources") |
| `image` | In place of `http`, the address of a picture, by the same rules (below, "Image sources"). Such a source has no `fields` |
| `every` | Seconds between fetches (for a pushed source, between pushes), 30 to 86400 |
| `fields` | 1 to 24 values read from the response, each a name and `{ "path", "type", "scale", "map" }` |

A field's `path` goes down the JSON from the top, with numbers picking list elements
(`daily.temperature_2m_max.0`). `type` is `text`, `number`, `bool` or `date` (seconds since 1970,
or an RFC 3339 string). A number may also come as text, as Home Assistant gives every state.
`scale` multiplies a number. `map` turns raw values, written as text, into the field's values:
`{ "0": "sun.max", "3": "cloud" }`, or for a `bool`, `{ "printing": true }`. A value that isn't
in the map, or is missing or of the wrong type, is missing, and draws as `–`.

Every source also has `updated` (a date: when it last answered) and `stale` (yes once it hasn't
answered for three periods, or never has). `{ "if": "printer.stale", ... }` draws something
better than old numbers; show `updated` as a time rather than as `relative`, which would redraw
the page every minute.

### Pushed sources

A source can take values sent to the hub instead of fetching them: from a Home Assistant
automation, an iOS Shortcut, a script or a service. It has `"pushed": true` in place of `http`
and `headers`:

```json
"sources": {
  "reading": {
    "pushed": true,
    "every": 900,
    "fields": {
      "value": { "path": "value", "type": "number" },
      "unit": { "path": "unit", "type": "text" }
    }
  }
}
```

Each push is a JSON body, read like a fetched response: its fields by `path`, `type`, `scale`
and `map`, and a field it leaves out is missing. `every` is how often values are expected (30 to
86400 seconds): the source is `stale` once none has come for three periods, and a field's
`history` works as for a fetched source, one value per period from the pushes in it. So
push at least once per `every`, on a timer rather than only when the value changes: a value that
holds still for an hour is still worth a push. A pushed
source connects to nothing, so the face lists no host for it. Pushed sources were added in
December 2026: an older hub refuses a face that has one.

A push goes to the hub's display port, with the page's **push token**:

```bash
curl -X POST http://inkdesk-hub.local:8452/api/v1/push/reading \
  -H "Authorization: Bearer $TOKEN" -d '{"value": 4.5, "unit": "°C"}'
```

Each page has its own token, made in the InkDesk app on the page's screen (or with
`inkdesk-hub push-token DEVICE SLOT` on the hub) and shown once; a new one replaces the old. It
works while the page keeps its face, and goes only in the `Authorization` header. The body is
JSON, up to 64 KiB, at most one push a second to a source. The hub answers `200` with
`{"fields": 2, "of": 2}` (how many of the source's fields the push had), or `{"error": "..."}`
with `401` (unknown token), `404` (no pushed source by that name), `400` (not JSON), `413` (too
big) or `429` (too soon). It keeps the last values through a restart, and the display shows them
at its next sync. This is plain HTTP on your own network: anyone who can see a push there can
reuse its token.

### Image sources

A source can fetch a picture instead of JSON: a camera's snapshot, a chart another tool draws,
or a whole page a service draws for InkDesk. It has `image` in place of `http`, an address by
the same rules, and may have `headers`; it has no `fields`. An `image` node draws it:

```json
"sources": {
  "camera": {
    "image": "{{settings.address}}",
    "headers": { "Authorization": "Bearer {{settings.token}}" },
    "every": 900
  }
},
"root": { "vstack": [
  { "text": "Front door", "caps": true },
  { "image": "camera", "crop": true },
  { "if": "camera.stale", "then": { "text": "Not updated since {{camera.updated:time}}" } }
] }
```

The address returns a PNG or JPEG, at most 4 MiB and 4096 pixels a side. The hub turns it to
gray (transparency over white), and shrinks it to no larger than it needs to cover the page.
The `image` node takes the room it is offered, as a `spacer` does, or the `width` and `height`
it is given, whether or not a picture has come, so the page doesn't move when one does. It
draws all of the picture, as large as fits and centred, with the rest of its room left as it
was; with `"crop": true` it fills its room instead, centred, and cuts off what doesn't fit.
Without a picture it draws nothing.

The picture is dithered with the rest of the page, to black and white or to the four grays. A
picture drawn for the page, 400 × 300 in black and white (or in the grays 0, 85, 170 and 255) in
an `image` node that fills it, shows exactly as it is. A photo of the panel's own size isn't
needed: the hub scales it. EXIF rotation isn't applied: send the picture the right way up.
Keep a `clock` beside a picture, not over it: over one, each digit's dither runs into the
picture, so the page can't use the device clock and is sent again every minute.

The source has `updated` and `stale` as every source does. A new picture redraws the page; the
same picture again doesn't. Image sources were added in December 2026: an older hub refuses a
face that has one.

### History and `chart`

A number field can keep its history: `"history": { "every": 900, "points": 48 }`. The hub then
keeps one value per period of `every` seconds (900 to 86400, and at least the source's `every`),
the average of what it fetched in that period, for the last `points` periods (2 to 96). Periods
start on the clock (`every` 3600 is one per hour, on the hour); in the hub's time, UTC.

The source's root then has `history`, holding a list of numbers for each such field, oldest
first, always `points` long: `{{first.history.value}}`. A period still under way isn't in it, so
the list changes once a period, and so does the page. A period with no answer, because the source
failed or the hub wasn't running, is missing, never the value before it. A new page starts with
every period missing; the history fills as the hub runs, and survives restarts (a period under
way when the hub stops keeps only what it fetches after). It starts again when what the field
measures changes: another face in the slot, another address or text setting in the source's
`http`, or the field's `path`, `scale` or `map`. `history` is not a field name.

`chart` draws such a list (only in `inkface/2`):

```json
{ "chart": "first.history.value", "style": "line", "height": 80, "fill": "light" }
```

| Property | Meaning |
|---|---|
| `chart` | A data path to a list of numbers |
| `style` | `line` (default) or `bars` |
| `height` | 20–200, default 60. It takes the full width |
| `min`, `max` | The values at the bottom and top. By default the lowest and highest in the list (for `bars`, from 0 when every value is positive) |
| `color` | The line or the bars, default `black`. Like text, `dark` and `light` draw black at 1 bit |
| `fill` | For `line`: the area under it, default `white` (none). Like a box's fill |

Values are spread evenly across the width, the newest on the right. A missing value leaves a gap:
the line breaks, and the bar isn't drawn. Values outside `min` and `max` are cut off at them. With
no values at all the chart draws nothing, keeping its size; `{ "if": "first.history.value" }`
is true once the list has a value. The line is 2 points wide. In `each`, a missing value is
missing like any other and draws as `–`.

A gallery face keeps a sample history beside its sample response, in
`samples/<source>.history.json`: each field and its values, oldest first, `null` for a missing
one (`{ "value": [20.5, null, 21] }`). The preview, the gallery and the editor draw from it.

History and `chart` were added in December 2026: an older hub refuses a face that uses them.

### Buttons

A button on a hub page can ask something on the network to do something: pause a print, turn a
light on. `buttons` names, for a press, the request the hub sends:

```json
"buttons": {
  "a": {
    "name": "Turn on or off",
    "http": "{{settings.homeAssistant}}/api/services/homeassistant/toggle",
    "headers": { "Authorization": "Bearer {{settings.token}}" },
    "body": { "entity_id": "{{settings.entity}}" }
  },
  "b": {
    "name": "Pause or resume",
    "if": "printer.paused",
    "then": { "http": "{{settings.moonraker}}/printer/print/resume" },
    "else": { "http": "{{settings.moonraker}}/printer/print/pause" }
  }
}
```

The keys are `a`, `b` and `knob` for a press, and `longA`, `longB` and `longKnob` for a press of
0.8 s or more. Turning the knob always flips pages. A button has:

| Field | Meaning |
|---|---|
| `name` | What it does, 1 to 40 characters. The app shows it, and so does the gallery |
| `http` | The address, by a source's rules: the host written out in the face, or a `url` setting at the start |
| `method` | `POST` (the default), `PUT` or `GET` |
| `headers` | As a source's: up to 8, reading settings only |
| `body` | JSON, sent as `application/json` (unless a header says otherwise). Its text may read settings: `"{{settings.entity}}"`. At most 2048 characters as written; a `GET` has none |
| `if`, `then`, `else` | In place of `http`, `method`, `headers` and `body`: a condition, as in an `if` node, and the request to send when it holds (`then`) or not (`else`, optional: without it nothing is sent) |

Only settings go into a request, never the page's data: a press can't carry what a source
fetched anywhere. The condition may read the page's data, to choose between two requests, as
above with a `map` that makes `printer.paused` a yes/no.

A face with buttons has the root `action`: the last press, for 15 minutes after it. `name` is
the button's, `ok` whether the request worked (a `2xx` answer), `at` when it was sent, and `error`
why not (`503`, or why it couldn't connect), without the address's path or any secret. `{ "if": "action.error",
... }` says that a press didn't work. A source can't be named `action` in a face with buttons.

The hub sends the request when the display tells it of the press, at most 2 minutes after it,
once even if the display tells it twice, one at a time per page, and gives up after 4 s. A
request follows no redirects. Then it fetches the page's sources again and draws the page, so
the display shows what the press did when it next syncs, which it does at once after a press.
`inkface check` and the gallery list each button and the host it sends to.

Buttons were added in December 2026: an older hub refuses a face that has them.

### Accounts

A source can read a person's own data from a service they sign in to, such as their Strava
activities. `accounts` names the service's OAuth 2.0 sign-in (the authorization code grant),
and a source names the account it signs in with:

```json
"settings": [
  { "id": "clientId", "kind": "text", "name": "Client ID (from your Strava API app)" },
  { "id": "clientSecret", "kind": "secret", "name": "Client secret (from your Strava API app)" }
],
"accounts": {
  "strava": {
    "name": "Strava",
    "authorize": "https://www.strava.com/oauth/authorize",
    "token": "https://www.strava.com/oauth/token",
    "revoke": "https://www.strava.com/oauth/revoke",
    "scope": "read,activity:read",
    "clientId": "{{settings.clientId}}",
    "clientSecret": "{{settings.clientSecret}}"
  }
},
"sources": {
  "activities": {
    "http": "https://www.strava.com/api/v3/athlete/activities?per_page=3",
    "account": "strava",
    "every": 900,
    "fields": { "name": { "path": "0.name", "type": "text" } }
  }
}
```

Up to 2 accounts, each named by its key (a letter then letters or digits), with:

| Field | Meaning |
|---|---|
| `name` | The service, 1 to 40 characters. The app shows it, and so does the gallery |
| `authorize` | The service's sign-in page, which the phone opens: an `https://` address written out in full, without settings |
| `token` | Where the hub trades the code for tokens and refreshes them: `https://` written out in full, or `http://` to the hub's own machine (`127.0.0.1`, `localhost`, `[::1]`, for testing) |
| `revoke` | Optional: where the hub sends a token it no longer wants, by `token`'s rules |
| `scope` | What the face asks to read, as the service writes it, 1 to 200 characters |
| `clientId` | The client ID of the person's own API app, usually `{{settings.id}}` of a text setting |
| `clientSecret` | Exactly `{{settings.id}}` of a secret setting: the hub sends it only to `token` and `revoke` |

A source with `account` gets the account's access token as `Authorization: Bearer`. Its `http`
has its host written out, by `token`'s rules, so the token goes only where the face says; it
can't have an `Authorization` header of its own, can't be pushed, and its history (above,
"History and `chart`") covers 7 days at most. Buttons can't use an account.

The person connects the account on the page's screen in the app: the hub makes the sign-in
address, with a state that works once and for 10 minutes; the phone opens it, and the service
sends the phone back to `inkdesk://localhost/account` with a code, which the app hands to the hub.
The hub trades it for tokens using the client secret, which never leaves the hub, and keeps the
tokens sealed with the key that seals its secrets. The app never sees a token. The service has to
let that address through: Strava does when the API app's callback domain is `localhost`.

The hub refreshes the access token within 5 minutes of its expiry, or once when the service
answers `401`, and keeps the new refresh token before it uses the new access token. If the
service refuses the refresh, the page is signed out: the hub forgets the tokens and what it
fetched with them, and the source says to connect again. Values fetched with an account are kept
7 days at most, as services such as Strava ask. Disconnecting in the app, removing the page or
giving it another face revokes the tokens (at `revoke`, if the face has one) and forgets them
and the data; moving the page keeps them. `inkface check` and the gallery list each account, its
scope and the hosts its token is sent to.

Accounts were added in December 2026: an older hub refuses a face that has them.

**What the hub enforces:** a request goes only to the address built from the face and its
settings, follows no redirects, and fails after 10 s or past 1 MiB. Its logs show the origin
(`http://192.168.1.20:7125`), never the path, query or headers.
