[Deutsch](einkaufsliste.md) · **English**

# Shopping list: one GN 1/6 garden

Everything you need for one garden, from the container to the seeds. Nothing needs soldering.
How it all goes together is described in the [assembly guide](assembly-guide.md). What is different for the
large GN 1/2 version with pump is under [Large version](large-version.md#shopping-list-what-is-different).

**About the links:** Amazon and AliExpress could not be opened directly when this list was made. So most
entries are **search links** with suitable search terms rather than fixed product pages, and the prices are
**estimates**, not looked up. Fixed links only exist where we already know the product. The links point to
the German shops (amazon.de, de.aliexpress.com); outside Germany, use the same search terms in your local
shop. If you find a good offer, feel free to add it here.

Rule of thumb: AliExpress is usually cheaper but takes 1 to 3 weeks. Amazon arrives in 1 to 2 days.

## 1. Electronics

| # | Part | Qty | approx. € | What to look for | Amazon | AliExpress |
|---|---|---|---|---|---|---|
| 1 | **Control board** (ready-assembled) | 1 | 10–16 | from JLCPCB, see below | – | – |
| 1b | **Seeed Studio XIAO ESP32C3, pre-soldered** (Seeed 102010633) | 1 | 6–9 | version **with headers already soldered on** ("Pre-Soldered"), otherwise you'd have to solder; adhesive antenna included | [Search](https://www.amazon.de/s?k=XIAO+ESP32C3+pre-soldered) | [Search](https://de.aliexpress.com/w/wholesale-XIAO-ESP32C3-pre-soldered.html) |
| 2 | Plug-in power supply 12 V, at least 1.5 A | 1 | 6–9 | plug **5.5 × 2.1 mm**, centre positive | [Search](https://www.amazon.de/s?k=Netzteil+12V+1.5A+5.5x2.1) | [Search](https://de.aliexpress.com/w/wholesale-12V-1.5A-power-adapter-5.5x2.1-EU.html) |
| 3 | LED bar 12 V full spectrum, about 150 mm, about 6 W | 1 | 5–10 | see LED note; cable at least 60 cm | [Search](https://www.amazon.de/s?k=LED+Pflanzenlicht+Leiste+12V+Vollspektrum) | [Search](https://de.aliexpress.com/w/wholesale-LM301H-12V-led-bar.html) |
| 4 | Aluminium profile 17 × 8 mm with diffuser | 1 | 3–8 | usually 0.5 or 1 m, cut to 150 mm with a saw | [Search](https://www.amazon.de/s?k=Aluprofil+LED+17x8+Diffusor) | [Search](https://de.aliexpress.com/w/wholesale-aluminum-led-profile-17x8.html) |
| 5 | SHT40 air sensor with Qwiic/STEMMA QT socket | 1 | 2–8 | original Adafruit 4885 about €6 + shipping, clones from about €2 | [Search](https://www.amazon.de/s?k=SHT40+Qwiic) | [Search](https://de.aliexpress.com/w/wholesale-SHT40-qwiic.html) |
| 6 | Qwiic cable (JST-SH 1 mm, 4-pin, plugs on both ends), **500 mm** | 1 | 1–3 | often not included with the sensor; the sensor sits in the left module and the board in the right one, hence the length | [Search](https://www.amazon.de/s?k=Qwiic+Kabel+JST+SH+4+pin) | [Search](https://de.aliexpress.com/w/wholesale-qwiic-cable-jst-sh-4pin.html) |
| 7 | DS18B20 water temperature probe, waterproof, 1 m, 3 wires | 1 | 1–3 | stainless steel tip, bare wire ends; cheapest in a 5-pack | [Search](https://www.amazon.de/s?k=DS18B20+wasserdicht+1m) | [Search](https://de.aliexpress.com/w/wholesale-DS18B20-waterproof-1m.html) |
| 8 | Plastic float switch, **M10 thread**, 2 wires | 1 | 1–3 | vertical, polypropylene, about 50–60 mm long | [Search](https://www.amazon.de/s?k=Schwimmerschalter+M10+Kunststoff) | [Search](https://de.aliexpress.com/w/wholesale-float-switch-M10-PP.html) |

**LED note:** The bar must run directly on **12 V DC** (constant voltage, resistors already on board),
because the board only switches it on and off (dims it via PWM). Many LM301H bars on AliExpress are made for
20 to 48 V or need their own driver; those won't work. The listing must say **"DC 12V"** as input voltage,
and a **cable should already be soldered on** so you only have to clamp it into the screw terminal. The
cable runs through the whole lamp arch and should be **at least 60 cm** long; if it's shorter, extend it
without soldering using a splicing connector (e.g. WAGO 221-412). Samsung LM301H is ideal but not
required: a good 12 V full-spectrum bar with 5–6 W is fine for herbs.

**Control board note:** The board is ordered ready-assembled from JLCPCB (order files in
[`hardware/platine/fertigung/`](../hardware/platine/fertigung/)). The ESP32 is not on it; it is simply plugged
in as a XIAO ESP32C3 (item 1b). How to order:
[`hardware/platine/README.en.md`](../hardware/platine/README.en.md). JLCPCB makes at least 5 boards, at
least 2 of them assembled. Including shipping that costs roughly €60 to €90, i.e. €12 to €18 per board if
you share the order.

## 2. Container and growing

| # | Part | Qty | approx. € | Where |
|---|---|---|---|---|
| 9 | Stainless steel gastronorm pan **HENDI 806630, GN 1/6, 100 mm deep, 1.6 l** | 1 | 6–10 | [Amazon](https://www.amazon.de/dp/B06Y27SG7J), also from catering suppliers |
| 10 | Coco plugs ⌀ 3.4 cm (e.g. Plantura) | 1 pack | 5–8 | [Amazon](https://amzn.eu/d/09cLM0k4) |
| 11 | Liquid hydroponic fertiliser, **one-part**, for herbs and lettuce | 1 bottle | 8–12 | [Amazon search](https://www.amazon.de/s?k=Hydroponik+D%C3%BCnger+fl%C3%BCssig+Einkomponenten), e.g. NPK 7-3-6 with trace elements |
| 12 | 5 ml syringe without needle for measuring | 1 | 1 | pharmacy |
| 13 | Measuring jug | 1 | – | most people have one |

The app calculates the fertiliser amount from the dose printed on the bottle. One bottle lasts a very long
time, because the garden only holds 1.6 l.

**Seeds** (depending on the plan in the app; one packet lasts for many rounds, about €2–3 each):
cress, basil, cut-and-come-again lettuce, rocket, parsley, chives. Available in any DIY store or garden
centre, or [on Amazon](https://www.amazon.de/s?k=Kr%C3%A4uter+Saatgut+Set+Basilikum+Petersilie+Schnittlauch).

## 3. 3D printing and screws

| # | Part | Qty | approx. € | What to look for | Amazon | AliExpress |
|---|---|---|---|---|---|---|
| 14 | Filament **PETG** (or ASA), 1.75 mm, 1 kg | 1 spool | 15–20 | **no PLA**. Dark colour for the lid (opaque, against algae) | [Search](https://www.amazon.de/s?k=PETG+Filament+1.75+1kg+schwarz) | [Search](https://de.aliexpress.com/w/wholesale-PETG-filament-1.75-1kg.html) |
| 15 | M3 screw set with nuts (socket head, stainless A2) | 1 | 8–12 | lengths 6, 8, 10 mm and **2 × 35 mm** (otherwise buy those separately), plus **2 × M3 × 8 countersunk** for the LED carrier | [Search](https://www.amazon.de/s?k=M3+Schrauben+Set+Edelstahl+Muttern) | [Search](https://de.aliexpress.com/w/wholesale-M3-screw-nut-assortment-A2.html) |
| 16 | optional: 4 self-adhesive rubber feet | 4 | 2 | for better grip | [Search](https://www.amazon.de/s?k=Gummif%C3%BC%C3%9Fe+selbstklebend) | – |

All printed parts for GN 1/6 together are about 800 cm³ solid. With 3 walls and 20 % infill you need roughly
**500 to 700 g**, so one 1 kg spool is enough. If you print the lid in black and the rest in another colour,
you need two spools.

Screws per garden (from [`3d-druck/README.en.md`](../3d-druck/README.en.md)):

| What for | Screw | Qty |
|---|---|---|
| Side modules to frame | M3 × 10 + nut | 8 |
| Outer covers of the modules | M3 × 8 | 8 |
| Lamp arch height lock | M3 × 35 + nut | 2 |
| Arch connectors | M3 × 6 | 8 |
| LED carrier | M3 × 8 **countersunk** (DIN 965) | 2 |
| Control board | M3 × 8 | 4 |

The M10 nut for the float switch comes with the switch.

## Total (estimated)

| Area | approx. € |
|---|---|
| Electronics without board (items 2–8) | 20–45 |
| Control board (shared order) | 12–18 |
| Container, coco plugs, fertiliser, seeds (6 kinds) | 30–50 |
| Filament and screws | 25–35 |
| **One garden, everything bought new** | **approx. 85–145** |

Most of that is consumables that last for many gardens (filament spool, screw set, fertiliser, seeds). Only
electronics, board and container together cost about €40 to €75. On AliExpress it pays to buy sensors and
float switches in 5-packs if you build several gardens.

## Until the board arrives

If you want to test right away without soldering: an ESP32-C3 board **with headers already soldered on**
(ideally the XIAO ESP32C3 from item 1b, which later goes onto the board) on a screw-terminal breakout board,
connected with Dupont jumper wires, plus a MOSFET module with screw terminals for the LED (it must switch at
3.3 V, e.g. an AOD4184 or AO3400 module, **not** IRF520) and a 12 V to 5 V converter with USB output. That is
bigger and doesn't fit into the side module, but it's enough for first experiments. Pinout see
[`hardware/README.en.md`](../hardware/README.en.md).
