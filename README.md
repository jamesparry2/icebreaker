# Icebreaker: Doom in the browser

This repo hosts multiplayer Doom deathmatch in the browser for retro icebreakers. It runs [DooMQ](https://github.com/cloudamqp/doom) unmodified. DooMQ is Chocolate Doom compiled to WebAssembly, with the free [Freedoom](https://freedoom.github.io/) game data, and every network packet goes through a [LavinMQ](https://lavinmq.com/) MQTT broker.

- **Up to 8 players per deathmatch.** With more people, the rest swap in between rounds. Players can join a game that's already running.
- **Nothing to install.** Players open a link in a desktop browser.
- **The person who creates a game hosts it in their own tab.** The server only serves files and relays packets, so it stays small.

This repo only holds deployment wrappers. DooMQ is cloned at a pinned commit (`DOOMQ_REF` in `web/Dockerfile`) and never edited.

```
web/      nginx serving DooMQ's page, doom.wasm and freedoom1.wad (built from source)
broker/   LavinMQ with an admin password instead of guest:guest
```

## Try it locally

You need Docker running.

```sh
docker compose up --build
```

Open http://localhost:8080 in two or more windows. Create a game in one window and join from the others.

The first build compiles Doom, which takes a few minutes. Locally the broker uses `guest:guest`; never deploy it like that.

## Deploy to Railway

The deployment is one Railway project with two services from this GitHub repo.

### 1. Broker

1. Go to **New Project → Deploy from GitHub repo → this repo**, and rename the service to `broker`.
2. Under **Settings**, set:
   - **Root Directory:** `/broker`
   - **Config file path:** `/broker/railway.json`
3. Under **Variables**, add `BROKER_ADMIN_PASSWORD` with a long random value, and keep it handy. `BROKER_ADMIN_USER` is optional and defaults to `admin`. The broker won't start without a password.
4. Under **Volumes**, add a volume mounted at `/var/lib/lavinmq`. The setup in step 2 lives there; without a volume, every restart loses it.
5. Under **Networking → Generate Domain**, set the target port to **15672**. You get something like `broker-production-xxxx.up.railway.app`.

### 2. Set up the broker (once)

This step creates a `doomq` vhost and a `doomq` user. That user can only use MQTT on DooMQ's own topics, and every browser gets its credentials. You need Node 22 or newer.

```sh
git clone https://github.com/cloudamqp/doom doomq && cd doomq
git checkout a269346791c53efad3a058982fdb366da441ea75   # DOOMQ_REF
DOOMQ_PASSWORD=<another random password> \
  node bin/configure-broker.js amqps://admin:<BROKER_ADMIN_PASSWORD>@<broker domain>
```

URL-encode the admin password if it has characters like `@ : / #`.

The script checks that MQTT over WebSocket works, then writes the players' broker URL into `web/js/config.js`. Copy the URL from there; it looks like `wss://doomq%3Adoomq:<password>@<broker domain>/mqtt`.

### 3. Web

1. Go to **New → GitHub repo → this repo** again, and rename the service to `web`.
2. Under **Settings**, set:
   - **Root Directory:** `/web`
   - **Config file path:** `/web/railway.json`
3. Under **Variables**, set `BROKER_URL` to the URL from step 2.
4. Under **Networking → Generate Domain**, set the target port to **8080**.

Open the web domain. The lobby should load, and the browser console should show no MQTT connection errors.

## Running the retro

1. Share the web link.
2. One person (ideally the one with the best connection) creates a deathmatch game from the lobby. Everyone else joins it from the lobby, or from the invite link.
3. Up to 8 play at once. With 10 people, two sit out a round and swap in.

Do a dry run with a few people on different networks before the real session.

## Cost

Both services are small. LavinMQ idles at about 100 MB of RAM and nginx at about 10 MB, and the volume is tiny. A short game uses little traffic: each player downloads about 15 MB once (the compressed WAD and the wasm), and the game's packets are small. This should fit within the Railway Hobby plan's included monthly usage, but check Railway's current pricing.

To pay even less:

- **Turn on Serverless** (Settings → Serverless) for `web`, so it sleeps between retros and wakes on the first visit. You can do the same for `broker`; the first connection after a sleep is then slower.
- **Delete the project** when the retros are over. Its setup is all in this repo.

## Licences

DooMQ is MIT, except for its Doom engine, which is GPL-2.0. The engine source served here is the public commit pinned above. Freedoom is BSD-licensed, and its notice is served as `freedoom-COPYING.txt` next to the WAD.
