# Getting started with InkDesk

InkDesk is a 4.2" e-paper display for your desk, with a knob to flip pages and two buttons. This
page says what you can do with your phone alone and what needs a hub.

## 1. Pair the display

1. Open the InkDesk app on your iPhone. The app isn't on the App Store yet.
2. Wake the display: press any button or plug it into USB-C. It shows up under **Found nearby**
   within a few seconds.
3. Name it and tap **Pair**, then type the 6-digit code the display shows.

The display starts with three pages: **Weekly run** (from Apple Health), **Next up** (your
calendar and reminders) and **Clock + weather**. The app asks for Health, Calendar and
Reminders access when you open **Accounts**. Turn the knob to flip pages. Button A on Next up
completes the top reminder.

Your phone draws these pages and sends them over Bluetooth when the display wakes. They stop
updating while your phone is away, or if you swipe the app away. Open the app again and they
catch up.

## 2. Add faces from the gallery

In the app, tap **Add page › Faces gallery**. Each face shows a preview, what it reads and the
addresses it connects to before you install it. The same faces are on
[the gallery's site](https://andreisimedre.github.io/inkdesk-faces/).

You can also add a face from a link, an `.inkface` file (Files, Mail, AirDrop) or the clipboard,
in **Add page › Add a face from a link or file**.

## 3. Faces that need a hub

Some faces read things your phone doesn't have: a printer, your home server, a service you sign
in to. A **hub** draws those, and the display fetches them over your Wi-Fi, so they keep
updating with your phone switched off.

| Face | Needs |
| --- | --- |
| Day at a glance, Focus clock, Run goal | Just your phone |
| Desk clock | Your phone, or a hub |
| Clock and weather, Picture, Pushed value | A hub |
| Home sensors, Sensor history, Switch | A hub on the same network as Home Assistant |
| 3D printer | A hub on the same network as the printer (Klipper with Moonraker) |
| Strava | A hub, and your own Strava API app (see below) |

**Getting a hub.** Today the hub runs on a computer you keep on at home, such as a Raspberry Pi,
a NAS or a Mac, and isn't available to download yet. A ready-made image, a Home Assistant
add-on and a hosted hub, for the faces that don't need your home network, are on the way.

**Once you have one:** in the app's **Hub** tab, pick your hub, check that its fingerprint
matches the one it printed and type its setup code. Then tap **Connect to this hub**. It needs
your Wi-Fi network, at 2.4 GHz. The password goes to the display over its encrypted Bluetooth
link and stays there. Hub faces from the gallery then install onto the hub, and you fill in
their settings (an address, a token) on the page's screen.

**Strava.** For now, each person registers their own Strava API app at
<https://www.strava.com/settings/api> and enters its client ID and secret on the Strava page.
Then they tap **Connect Strava**. Strava only lets a new API app sign in its owner, and making
one needs a Strava subscription.

## 4. Make your own

A face is one JSON file. The [face editor](https://andreisimedre.github.io/inkdesk-faces/editor/)
previews it as the display would draw it, and [FORMAT.md](FORMAT.md) describes the format. To
share yours in the gallery, see [Sharing a face](README.md#sharing-a-face).
