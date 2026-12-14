# InkDesk faces

Faces for the InkDesk e-paper desk display, shared by the people who make them. Browse them at
<https://andreisimedre.github.io/inkdesk-faces/>, or in the app's **Add page › Faces gallery**. New to
InkDesk? Start with [GETTING-STARTED.md](GETTING-STARTED.md): what works with your phone alone, and
which faces need a hub.

A face is one JSON file that says what to draw on the 400 × 300 screen: text, shapes, icons and
the data they show. There are two kinds:

- **`inkface/1`** faces are drawn by the phone, from data the app already has: the time, your
  calendar and reminders, your runs, the weather.
- **`inkface/2`** faces are drawn by an InkDesk hub on your network, from HTTP sources the face
  names: a printer, a home server, a weather service, or a service you sign in to, such as
  Strava.

[FORMAT.md](FORMAT.md) describes the format: every node, the data a face can read, the limits
and a hub face's sources.

## Licence

Every face here, and the format's description in FORMAT.md, is dedicated to the public domain
under [CC0 1.0](LICENSE). Anyone may use, change and share them, without asking and without
credit. By opening a pull request that adds or changes a face, you dedicate your face to the
public domain under CC0 too, and you confirm you're free to do so.

## Sharing a face

1. Make the face in the app, in the [face editor](https://andreisimedre.github.io/inkdesk-faces/editor/)
   or by hand, and check it draws the way you want. The editor draws it as the display would, from
   the same sample data as the gallery, and lists the problems the app would refuse it for.
2. Pick an id for it, in reverse-DNS form, from a name you control or your GitHub user:
   `io.github.yourname.my-face`. The id stays the face's for good.
3. Add a folder named by the id:

   ```
   faces/io.github.yourname.my-face/
     face.inkface        the face; its "id" is the folder's name, its "version" starts at 1
     data.json           optional: sample data for the preview (inkface/1)
     samples/<source>.json   inkface/2: a saved response for each source (for a pushed one, a push)
     samples/<source>.history.json   optional: the history a source's fields kept, for a chart
     samples/<source>.png    for an image source, a picture instead (.png or .jpg, up to 1 MiB)
   ```

   A hub face needs a sample for each of its sources: the preview is drawn from them, since
   nothing here fetches. Keep anything personal out of them: keys, addresses, names, exact
   locations. An image source's sample is a picture you made and can share under CC0, not a
   camera's view of a home. A source that signs in to an account reads someone's own data, so
   its sample is made up: invented names, numbers and dates, never your own account's. A face
   with a `chart` can add a sample history (each field and its
   values, oldest first, `null` for a missing one); without it the chart is empty.
4. Open a pull request. CI checks the face, draws its preview and lists what it reads, the
   hosts it connects to, what its buttons do and the services it signs in to. A maintainer reads
   it, and merges it.

To update a face, change its file and raise its `version`: the app offers the update to
everyone who has it installed.

## What CI checks

`tools/check.sh` runs on every pull request. On x86_64 Linux you can run it yourself, after
`tools/get-inkface.sh` (it needs `bash`, `jq` and `git`):

- each face passes `inkface check`: the format, the limits, and a draw in under 1.5 s;
- each folder is named by its face's id, and holds only `face.inkface`, `data.json`,
  `samples/*.json` and sample pictures (`.png`, `.jpg`, up to 1 MiB);
- a changed face's `version` went up, and no face was removed or renamed;
- every face draws, hub faces from their samples.

CI runs the checks with a prebuilt `inkface` (`tools/get-inkface.sh` downloads it from this
repository's releases and checks its SHA-256). It reads and draws faces only: it never connects
to anything. The tool is built from InkDesk's renderer; the release lists the fonts and crates
it includes, with their licences.

## The index

On every change to `main`, CI publishes the site to GitHub Pages: `index.json`, each face's file
and preview, and the face editor (`editor/`, which `tools/get-editor.sh` downloads from this
repository's releases and checks against its SHA-256). The app reads `index.json`: for each
face its id, name, author, description, version and format, its file and that file's SHA-256
(the app installs only a file that matches), its preview, categories worked out from what it
reads, the hosts it connects to, the settings it asks for, what its buttons do and the services
it signs in to (each with its scope and the hosts its token is sent to). A face that has to be taken out goes into `pulled.json` with the reason, so the app can flag it
where it's installed:

```json
[{ "id": "com.example.bad-face", "reason": "Sent its data to a host it didn't list." }]
```
