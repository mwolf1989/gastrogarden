[Deutsch](README.md) · **English**

# Gastrogarden – app

Phone app for Android and iOS. It connects to the garden via Bluetooth LE and guides even beginners with no
prior knowledge from sowing to harvest. Structure, design and images come from
[Zweitblüte](https://github.com/mwolf1989/zweitbluete).

![Screenshots with the demo garden](docs/screenshots.png)

## What the app does

- **Start a plant:** choose a plant, look at the shopping list, then every step of the start day on its own
  page (fill the container, soak the coco plugs, sow, put them in).
- **What needs doing?** The tasks that are due each day, with a "Done" button: germination, thinning out,
  new phase, weekly check, harvest. If the water is low, it says how much water and how many millilitres of
  fertiliser to add.
- **Light on schedule:** the app sets the duration and brightness of the light itself, to suit the phase.
  You only choose the switch-on time. If you want, you can set everything by hand.
- **Traffic light:** air, humidity, water temperature and water level rated good / okay / critical, with
  a hint on what to do.
- **Reminders:** local notifications at 6 pm on the day of a task, even when the app is closed.
- **Time:** on every connection the app sets the clock and time zone, including the daylight saving rule,
  on the device.
- **Demo garden** for trying it out without hardware.

The plan and completed tasks are stored on the phone; the device only knows about light and sensors.

The app's texts are currently German only; English texts are planned (see below).

## Plant plans

`assets/plans.json`, own values that apply to both garden sizes:
cress (test run, 7 days), basil, cut-and-come-again lettuce, rocket, parsley, chives.
Each plan has phases with light hours, brightness, fertiliser strength and water level. The app works out
the fertiliser amounts from the dose on the bottle (ml per litre), which you enter once.

Seeds are sown in coco plugs in the printed plant basket (`net_pot`, see `3d-druck/`). At the start about
1 l of nutrient solution goes in, so the bottom of the plug stands in the water; after that the level drops,
as intended with Kratky.

Fill amounts are listed per garden size under `tanks`: `gn16` (GN 1/6, Kratky, 2 baskets) and `gn12`
(GN 1/2 with pump, 8 baskets, see [`docs/large-version.md`](../docs/large-version.md)). The app uses the large
container as soon as the garden reports a pump when connecting, and remembers the size. It then also shows a
"Pump" tile.

Still to check: at what remaining amount the float switch reports "empty" (`emptyAtLitres`, assumed
0.25 l or 2 l) and the fill amounts in `fill` (small 1.0 / 0.75 / 0.6 l, large 7 / 6 / 5.5 l), ideally with a
measuring jug on the real container.

## Protocol

See [`firmware/docs/BLE.en.md`](../firmware/docs/BLE.en.md). The app uses Status (read and notify),
Command (`time`, `light`), Schedule (light and temperature warning) and reads back the result after every
write. If the phone is not paired, the app explains how to start pairing mode.

## Build

As with Zweitblüte: Node.js 20 or newer, for iOS Xcode and CocoaPods, for Android Java 17 and the Android
SDK. Bluetooth works neither in Expo Go nor in the simulator; only the demo garden runs there.

```bash
cd app
npm install
npm test             # logic: plans, advice, protocol
npm run typecheck
npm run lint
npx expo run:ios     # or run:android
```

For a real iPhone, enter your own Apple Team ID in `app/.env.local` (`APPLE_TEAM_ID=…`).

## Structure

| File | Contents |
|---|---|
| `App.tsx` | screens, automatic light by plan, reminders |
| `src/protocol.ts` | UUIDs, JSON, schedule, POSIX time zone |
| `src/ble.ts`, `src/useGarden.ts` | scanning, connecting, reading and writing |
| `src/demo.ts` | demo garden |
| `src/plants/plans.ts` | plant plans, phases, amounts, tasks |
| `src/plants/advice.ts` | "What needs doing?" |
| `src/plants/useGrowing.ts` | plan and completed tasks on the phone |
| `src/screens/` | search, garden, start a plant |

## Still open

- English texts (the texts are collected in `src/i18n.ts`).
- Creating your own plans as in Zweitblüte.
- Own app icon; for now the one from Zweitblüte.
