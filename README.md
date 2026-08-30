# Solar Atlas — 太陽系手勢資料庫

**Pinch from Saturn until the Solar System becomes a dot, then keep going — to the nearby stars, the Milky Way, and the Local Group. With your hand, in one browser tab.**

**捏合，把土星縮到整個太陽系變成一個點，然後繼續縮下去——鄰近恆星、銀河、本星系群。用你的手，在一個瀏覽器分頁裡。**

![Solar Atlas: one continuous zoom from Saturn to the Local Group](assets/hero.gif)

### ▶ [Try the live demo →](https://leoaido.com/fleet/solar/)

No install, no sign-up, no server. Allow the camera to control it with your hand — or press **WATCH THE TOUR** and see the whole scale jump without a camera at all. Mouse and touch work everywhere too.

不用安裝、不用註冊、沒有後端。開鏡頭就能用手控制；不想開鏡頭，按 **不開鏡頭，看導覽** 一樣看得到整段尺度貫穿。滑鼠與觸控也全支援。

> The GIF above is recorded from the built-in camera-free tour, so it is deterministic rather than a hand-tracking capture. A phone recording of the real gesture control is linked below.
>
> 上面這張 GIF 錄自內建的免鏡頭導覽，所以是固定的，不是手勢追蹤的錄影。真手操作的手機錄影連結在下面。

---

## What it is / 這是什麼

Explore the Solar System — and the scales beyond it — by waving your hand in front of your webcam. An open palm swipe spins the view, a pinch zooms, and pointing at a planet flies you there and opens its NASA data card.

用鏡頭捕捉手部動作，撥動、捏合就能探索太陽系與更大尺度的宇宙。張開手掌撥動＝轉視角，捏合＝縮放，指向天體＝飛過去讀它的 NASA 資料卡。

Everything runs in the browser. No server, no build step, no data leaves your machine — the camera stream is processed locally by MediaPipe and never uploaded.

全部在瀏覽器裡跑。沒有後端、不用編譯，影像完全在本機由 MediaPipe 處理，不會上傳到任何地方。

| | | |
|---|---|---|
| ![Saturn with its NASA data card](assets/screenshot-saturn.png) | ![The Milky Way with the Sun marked on the Orion Arm](assets/screenshot-milkyway.png) | ![The TRAPPIST-1 system](assets/screenshot-trappist1.png) |
| Spin Saturn, read its NASA card | Zoom out until the Sun is one label on the Orion Arm | Fly into TRAPPIST-1 |

**Why:** reading a table of orbital periods is forgettable. Spinning Saturn with your palm, pinching until the whole Solar System collapses into one dot among the nearby stars, and then flying into the TRAPPIST-1 system — that sticks.

**為什麼做：** 看一張公轉週期表很快就忘了；但用手掌把土星轉起來、捏合到整個太陽系縮成鄰近恆星裡的一個點、再飛進 TRAPPIST-1 星系——這個會記得住。

### Videos / 影片

- [Camera-free tour, landscape 1280×720](https://leoaido.com/fleet/solar/_demo/tour-landscape-1280x720.mp4)
- [Camera-free tour, vertical 1080×1920](https://leoaido.com/fleet/solar/_demo/tour-vertical-1080x1920.mp4)
- [Real hand control, phone capture](https://leoaido.com/fleet/solar/_demo/realhand-phone-768x1472.mp4) — actual webcam gesture control on a phone, with the hand preview visible

---

## Scales / 尺度層

Zooming all the way out moves up a level, so the whole thing is one continuous zoom from a moon to the Local Group.

一路縮小就會往上跳一層，從一顆衛星到本星系群是一條連續的縮放線。

1. **Solar System** — 8 planets with real textures, 9 major moons, 2 dwarf planets, orbit lines, auto tour
2. **Nearby stars** — 12 stars within ~41 ly, positioned by real distance (directions are illustrative)
3. **Exoplanet system** — fly into a star and see its confirmed planets
4. **Milky Way** — top-down illustrative view with the Sun marked on the Orion Arm
5. **Local Group** — the Milky Way, the Magellanic Clouds, M31 and M33

Layers 4 and 5 are explicitly labelled as illustrative: the structure is an artistic reconstruction and the marker positions are not true sky directions.

第 4、5 層明確標示為示意圖：結構是藝術重繪，亮點位置不是真實方位。

### Gestures / 手勢

| Gesture | Action | 動作 |
|---|---|---|
| Open palm swipe | Rotate the view (with momentum) | 撥動轉視角（有慣性） |
| Pinch (thumb + index) | Zoom in / out | 縮放 |
| Zoom out to the limit | Step out one scale | 縮到底＝跳上一個尺度 |
| Zoom in to the limit | Step in one scale | 放大到頂＝回下一個尺度 |
| Point at a body | Highlight, then fly to it and open its data card | 指向天體＝高亮，再飛過去開資料卡 |
| Point and dwell on a side button | Press it in mid-air | 指著側邊按鈕停留＝隔空按下 |

---

## Running it / 怎麼跑

The camera API requires a secure context, so **`https://` or `localhost` is mandatory** — opening `index.html` directly with `file://` will not get camera access.

鏡頭 API 需要安全環境，所以**一定要 `https://` 或 `localhost`**，直接用 `file://` 開檔案是拿不到鏡頭的。

```bash
git clone https://github.com/HUANGCHIHHUNGLeo/solar-atlas-gesture.git
cd solar-atlas-gesture

# any static server works — pick one
python3 -m http.server 8000
# or
npx serve .
```

Then open <http://localhost:8000> and press **ENABLE CAMERA**. The first load fetches the ~7.8 MB hand landmark model from the local `vendor/` folder.

接著開 <http://localhost:8000>，按 **啟用鏡頭**。第一次載入會從本機 `vendor/` 讀約 7.8 MB 的手部模型。

**The page is fully usable without a camera** — press **WATCH THE TOUR** for the scripted scale traversal, or use mouse drag / wheel and touch pinch to do everything gestures do. Language is switched with the button in the top-left corner and remembered in `localStorage`. Add `?debug` to the URL for a live overlay of inference time, pinch velocity and gesture state — useful when tuning the parameters below.

**沒有鏡頭也能完整使用**——按 **不開鏡頭，看導覽** 看整段尺度貫穿，或用滑鼠拖曳／滾輪、觸控捏合做到手勢能做的所有事。語言用左上角按鈕切換，選擇會記在 `localStorage`。網址加 `?debug` 會顯示推論時間、捏合速度與手勢狀態的即時面板。

---

## Architecture / 技術架構

Single self-contained HTML file. No framework, no bundler, no npm install.

單一自足的 HTML 檔案，沒有框架、沒有打包工具、不用 npm install。

```
index.html      the whole app: data layer, Three.js scenes, i18n, gesture layer
three.min.js    Three.js (MIT)
tex/            planet textures (Solar System Scope, CC BY 4.0)
vendor/         MediaPipe Tasks Vision + hand landmark model + One Euro Filter
assets/         README hero GIF and screenshots
```

- **Hand tracking** — MediaPipe `HandLandmarker` in VIDEO mode, GPU delegate, up to 2 hands, 21 landmarks each.
- **Smoothing** — a One Euro Filter per tracked signal (palm x/y, hand x/y, pinch distance, thumb x/y). Separate constants for motion (`1.0 / 0.007`) and pinch (`1.5 / 0.25`), because pinch needs responsiveness where motion needs smoothness.
- **Gesture state machine** — hysteresis on every threshold (grab on at 0.40, off at 0.62; fist on at 1.2, off at 1.5) plus a 130 ms release grace period so a brief tracking loss does not cancel a swipe mid-flick.
- **Momentum** — an open-palm swipe injects velocity above a speed threshold only, so slow aiming movements do not spin the scene. Damped exponentially each frame.
- **Zoom** — pinch drives a critically-damped spring on scale, not a direct assignment, which is what makes the scale changes feel physical.
- **Multi-scale LOD** — each scale is built on entry and disposed on exit (the Solar System scene is cached because its textures are expensive). Crossing a scale boundary is triggered by the spring settling past a limit, with a 900 ms cooldown to stop it oscillating between levels.
- **Camera-free tour** — `window.__cineTour()` drives the same `sphereScale` variable that pinching drives, so the tour crosses scales through the identical LOD code path rather than through a separate scripted animation.
- **Rendering** — Three.js `WebGLRenderer`, sRGB pipeline, a Milky Way skybox sphere, and a raycaster for picking. The focused body is centred by translating the scene group, not by moving the camera.
- **i18n** — one data set, two label sets. Numeric values are never duplicated between languages; only field names, descriptions and units are switched, so the English and Chinese cards can never disagree about a number.

---

## Data sources / 資料來源

All figures are from NASA and are shown with their source on every card. Fields NASA does not publish are left blank rather than filled in from elsewhere.

所有數值來自 NASA，每張卡片都標示來源。NASA 沒有公布的欄位一律留空，不從別處補。

- **Planets, moons, dwarf planets** — [NASA NSSDC Planetary Fact Sheet](https://nssdc.gsfc.nasa.gov/planetary/factsheet/)
- **Phobos and Deimos** — [NASA Science](https://science.nasa.gov/mars/moons/)
- **Stars and exoplanets** — [NASA Exoplanet Archive](https://exoplanetarchive.ipac.caltech.edu/) (TAP API, default parameter set), queried 2026-08-29
- English body names follow NASA naming (NSSDC and the NASA Exoplanet Archive); Chinese names follow common Traditional Chinese usage.

NASA does not endorse this project.

---

## Known problems — help wanted / 已知問題

The gesture layer still has real, reproducible, unsolved problems. **Each one is filed as an issue with reproduction steps and code pointers — [see the open issues](https://github.com/HUANGCHIHHUNGLeo/solar-atlas-gesture/issues).**

手勢層還有真實、可重現、沒解決的問題。**每一條都開成了 issue，附重現步驟與程式位置——[看 open issues](https://github.com/HUANGCHIHHUNGLeo/solar-atlas-gesture/issues)。**

| # | Problem | 問題 |
|---|---------|------|
| 1 | **Tracking stability.** Landmark jitter still leaks through the One Euro Filter. Tightening the filter adds lag; loosening it adds shake. The cutoff constants are hand-tuned, not derived. | **手勢穩定度。** 關節點抖動仍會穿過 1€ 濾波器。調緊有延遲，調鬆會抖，濾波參數是手調的。 |
| 2 | **Fast swipes and hand withdrawal are misread.** A quick flick can be dropped between frames, and pulling the hand out of frame sometimes injects a phantom velocity burst instead of stopping. | **快揮與收手誤判。** 太快的撥動會在幀之間漏掉；收手出畫面時有時被注入假的速度。 |
| 3 | **Pinch-to-zoom sensitivity varies per person.** Hand size, finger length and camera distance all change what "pinch distance" means. The normalization is crude. | **捏合靈敏度因人而異。** 手掌大小、手指長度、離鏡頭距離都會改變「捏合距離」的意義。 |
| 4 | **Lighting and camera quality dominate results.** Backlight, warm indoor light or a cheap webcam degrade detection far more than any parameter tuning helps. | **光線與鏡頭品質差異極大。** 逆光、暖光、便宜鏡頭的劣化遠大於調參數能救回的幅度。 |
| 5 | **Mobile performance and heat.** Continuous inference plus WebGL drains battery and throttles after a few minutes on phones. | **手機效能與發熱。** 持續推論加 WebGL 很耗電，跑幾分鐘會降頻。 |
| 6 | **One-hand / two-hand switching is abrupt.** Going from a one-hand rotate to a two-hand scale (and back) can snap the view. | **單手／雙手切換不順。** 切換時畫面會跳一下。 |
| 7 | **No haptic feedback.** Air buttons rely on a dwell timer, so there is no way to feel whether you actually pressed something. | **沒有觸覺回饋。** 隔空按鈕靠停留計時，使用者感覺不到按到沒有。 |
| 8 | **Pointing vs. fist is a heuristic.** An extended index finger is excluded from the fist test, but half-open hands still sit in an ambiguous zone. | **指向與握拳靠啟發式判斷。** 半開的手仍落在模糊地帶。 |

---

## Contributing / 貢獻指南

The most valuable contributions are on the eight problems above. These directions are wide open:

最有價值的貢獻是上面那八個問題。這些方向都還很空：

- **Filtering and prediction** — replace or complement the One Euro Filter (Kalman, adaptive cutoff, velocity prediction to hide latency).
- **Calibration** — a short first-run routine that measures the user's hand span and normalizes pinch distance to it.
- **Gesture state machine** — a cleaner model than nested thresholds; ideas for making fast swipes and hand withdrawal read correctly.
- **Feedback without haptics** — audio, visual progress, or a better dwell affordance so air buttons feel pressable.
- **Mobile** — lower inference rate when idle, resolution scaling, thermal-aware throttling.
- **Robustness** — behaviour under backlight and low light, and with low-quality webcams.
- **Accessibility** — full keyboard control, reduced-motion support, screen reader labels for the data cards.
- **Data and content** — more moons, more nearby stars, better illustrative layers — as long as every number keeps a NASA source and unknown fields stay blank.

### How to open an issue / 怎麼開 issue

For a gesture bug, please include: browser and OS, device (and whether it has a discrete GPU), camera model if you know it, lighting conditions, whether one or two hands were in frame, and the `?debug` overlay reading when it happened. A short screen recording is worth more than a paragraph.

回報手勢問題時請附上：瀏覽器與作業系統、裝置、鏡頭型號、光線狀況、單手還是雙手，以及當下 `?debug` 面板的數字。一小段螢幕錄影勝過一大段文字。

For a data correction, please link the NASA page you are citing.

回報資料錯誤時，請附上你引用的 NASA 頁面連結。

### Pull requests / PR

Keep it dependency-free and keep it in one file where it makes sense — the point of this project is that anyone can open `index.html` and read the whole thing top to bottom. If a change affects gesture feel, please say how you tested it and with how many different hands, because that is the part no amount of code review can verify.

請維持零依賴，能放在同一個檔案裡就放——這個專案的重點是任何人打開 `index.html` 都能從頭讀到尾。如果改動影響手感，請說明你怎麼測的、找了幾雙不同的手試。

---

## Licenses / 授權

Source code: **MIT**.

**Textures are not MIT.** The planet and star maps in `tex/` are © Solar System Scope (INOVE) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) — free to use and modify, including commercially, **as long as attribution is kept**. The footer of the page carries that attribution; please keep it if you fork, redistribute, or deploy this.

**貼圖不是 MIT。** `tex/` 裡的貼圖版權屬 Solar System Scope (INOVE)，採 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)——可自由使用與修改（含商用），**但必須保留出處標註**。頁尾已放標註，fork、散布或部署時請保留。

Bundled libraries keep their own licenses: Three.js (MIT), MediaPipe Tasks Vision and the hand landmark model (Apache 2.0, © Google), One Euro Filter (BSD 3-Clause, © Inria). Full details in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
