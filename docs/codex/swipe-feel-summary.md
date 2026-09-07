# Solar Atlas 撥動手感改善 — 2026-09-07

實作只修改 `index.html`，另新增本摘要。沒有改 vendor、依賴、後端、貼圖、天體資料、日食曆表、時間軸或尺度層的規則，也沒有 commit。原有 `docs/codex/swipe-feel-brief.md` 保留。

## 行為與函式

- `runLoop()` 現在只初始化一次；`frame()` 負責取鏡頭結果，抽出的 `processHands(hands, now)` 執行完整手型與動作判定。無鏡頭注入也走相同判定，不需載入模型或要求相機權限。
- `processHands()` 的開掌分支：慢移直接增量寫入 `spinX/spinY`，追蹤中設 `dragging=true`，不由渲染迴圈積分動量。超過起動死區當幀補入累積位移。掌心專用 OneEuro 提高快速移動的響應；捏合與指尖濾波維持原值。
- `endPalm(coast, now)`：放鬆手型／失去手時，僅釋放最近 100ms 的拖動速度；停手不繼續累加濾波尾巴。切換、指向、捏合、收手、座標跳點會取消掌心慣性；握拳清零速度。渲染迴圈只對掌心釋放速度使用較快衰減，降至零。
- 快撥判定使用**原始掌心的速度與短時間淨位移雙門檻**，配合橫向佔比、穩定手軸與完整開掌手型。保留原指向／捏合優先判定，再要求四指伸展與拇指張開，排除過渡姿勢。
- 快撥後鎖住同一次動作；持續掃動或反向回手不會連跳。停留於小範圍 180ms，或離開開掌狀態至少 180ms 才重新待命；短暫丟手不解除鎖定。共用 cooldown 拒絕的快掃也會鎖住，避免稍後補跳。
- `switchBody(direction, source)`：`+1` 下一個、`-1` 上一個；共用 cooldown 與環繞選取。太陽系順序為水星至海王星，再接目前可見的矮行星；衛星維持指選／點選，不插入這條切換序列。未選中時，向前從水星開始、向後從最後一個候選開始。其他尺度使用本層可見天體，不因快撥自動跨層。
- `flyToBody()`、`renderSwitchCue()`：所有快撥入口共用 420ms cubic ease-out 飛行；在縮放後的空間插值平移，避免先放大、再對中。精確到位後結束飛行，最後 28% 有最多 1.8% 的縮放回彈。大字名稱進場 ease-out、停留後淡出，下一個顯示左向光帶／箭頭、上一個顯示右向光帶／箭頭；不加聲音。減少動態效果偏好會關閉名稱横移與到位回彈。
- `cancelBodyFlight()`：滑鼠／觸控開始操作、慢掌拖動、捏合、點選、還原、自動導覽等接手時取消飛行，從目前縮放接續；不把中途較小倍率當成退出焦點的縮放手勢。
- `pointerdown/pointermove/endPtr`、`keydown`：單指或滑鼠快滑、左右鍵共用 `switchBody()`。向左快滑＝下一個，向右＝上一個；鍵盤遵循一般順序，右鍵＝下一個、左鍵＝上一個。長按鍵盤不連跳，輸入欄位與修飾鍵不攔截。雙指觸控不切換，拿掉一指後也不把剩下的位移判成快滑；取消事件不觸發點選。
- `__cineTour()`：WATCH THE TOUR 開場用同一飛行與提示先到土星，再向下一個天體切到天王星。電影導覽倍率維持最高 3，避免提前觸發原本的尺度切換；之後沿用原有尺度導覽。
- `tutDraw()`、`UI`、`applyLangStatic()`：教學示範慢移跟手／快撥只切一次，提示與教學字串使用中／英陣列；顯示中的切換提示可跟隨語言切換。
- 新增 UI 節點只在初始化取得，動畫使用 `transform/opacity`。掌心連續處理沒有新增每幀 DOM 查詢；文字與動畫僅在切換事件更新。

## 參數前後

位移為 MediaPipe 正規化座標；速度為正規化座標／秒（不是像素／秒）。舊版速度門檻則在旋轉增益與限速之後，不能直接與新版數字比較。

| 項目 | 修改前 | 修改後 |
| --- | --- | --- |
| 掌心 OneEuro `(freq, minCutoff, beta, dCutoff)` | `(30, 1.0, 0.007, 1.0)` | `(30, 2.5, 8.0, 1.0)`，僅 `fPx/fPy` |
| 捏合位置 OneEuro `fHx/fHy` | `(30, 1.0, 0.007, 1.0)` | 不變 |
| 捏合比值 OneEuro | `(30, 1.5, 0.25, 1.0)` | 不變 |
| 指尖 OneEuro | `(30, 0.55, 0.014, 1.0)` | 不變 |
| 掌心起動 | 增益／限速後 `speed > 0.45`，沒有位移門檻 | 原始速度 ≥ `0.045` **且**濾波位移 ≥ `0.009` |
| 追蹤方式 | `INJECT=0.3` 注入速度，再靠渲染迴圈旋轉 | 直接跟手；移除 `INJECT` |
| 旋轉增益 | 水平 `6.5`、垂直 `6.5 × 0.6` | 不變 |
| 釋放速度 | 掌心移動中直接注入全域速度 | 局部速度估計 `1-exp(-18×dt)`，100ms 內有效，放手才釋放 |
| 掌心慣性衰減 | `DAMP=0.8`，回到自轉基準速度 | `4.2`，衰減至零；其餘操作保留原值 |
| 快撥速度／淨位移 | 無離散切換 | 水平速度 ≥ `0.75` 且水平淨位移 ≥ `0.028` |
| 快撥時間窗／方向 | 無 | `180ms`，淨橫向佔比 ≥ `0.78`，同時通過原 `mo.waving` |
| 快撥幀數 | 無離散判定 | 不加額外連續幀等待；雙門檻達成當幀觸發 |
| 快撥 cooldown | 無 | 跨手勢／鍵盤／觸控共用 `650ms` |
| 同次掃動鎖定 | 無 | 停於半徑 `0.008` 範圍 `180ms`，或非開掌狀態 `180ms` 後解除 |
| 停手速度 | 無 | `<0.04` 時不積分濾波尾巴、清零釋放速度 |
| 掌心跳點排除 | 任一軸位移 `>0.4` | 原始任一軸 `>0.18`，取消並重新建立基準 |
| 追蹤時間中斷 | `dt` 最多 200ms | 保留上限；間隔 `>200ms` 另重置掌心與濾波，避免跨間隔跳動 |
| 完整開掌 | 平均伸展進入 `1.52`／保持 `1.42` | 保留；再加最短四指伸展 `>1.35`、原始 pinch `>CAL.off`、tipRoot `>1.00` |
| 捏合 release grace | `130ms` | 不變 |
| 捏合後掌心冷卻 | `420ms`，速度 `>1.1` 連續 2 幀可提前解除 | `420ms` 全程排除，不允許鬆捏後殘留橫移提前解鎖 |
| 指向／捏合 guard | `PINCH_TR_ON=.75`、`PINCH_TR_OFF=1.00` 等 | 不變 |
| 收手保護 | `ROT_STABLE=95`、`ROT_TURN=140`、底緣 `.74/.94` | 不變；方向改為一致的鏡像畫面座標 |
| 觸控／滑鼠快滑 | 無 | 淨水平距離 ≥ `max(28px, 視窗寬×.045)`，水平速度 ≥ `視窗寬×.75/s`，水平距離 > 垂直距離×2.5，按下後 `≤280ms` |
| 離散飛行 | 焦點 `lerp` + 縮放彈簧，沒有固定終點時間 | `420ms`、`1-(1-t)^3`；到位回彈 `1.8%` |
| 名稱／邊緣提示 | 無 | 名稱 `1100ms`，邊緣光帶 `360ms` |

1–2 幀是**已看到開掌後的移動幀**，不包含相機開啟、模型推論延遲、首次建立掌心基準或捏合後的保護冷卻。合成測試在 15／30／60Hz、速度 1.0 正規化座標／秒均於 1–2 移動幀切換；剛過速度門檻的動作仍需累積足夠位移，不能為了固定幀數繞過雙門檻。

## 不開鏡頭的驗證

從原本開發網站開啟頁面，或在專案目錄執行 `python3 -m http.server 8765` 後開啟 `http://localhost:8765`。不要按 ENABLE CAMERA。等待畫面出現後，在 Console 貼入以下完整程式；若剛重新載入，需等 `window.__gtest` 與天體清單就緒。

```js
(async () => {
  const g = window.__gtest;
  if (!g?.pose || !window.__bodyList?.().length) {
    throw new Error('請等頁面與天體載入完成再執行 / Wait for the page to load.');
  }
  window.__cineStop();
  const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
  const rows = [];

  // 既有教學手型產生器：21 個 MediaPipe landmark，並非直接呼叫 switchBody。
  const hand = x => g.pose('open', x, 0.5, 0.24);
  const run = async (label, positions, expected) => {
    await sleep(750); // 跨過共用 cooldown
    g.reset();
    const before = window.__switchState().count;
    const spinBefore = g.state().spinY;
    window.__inject = positions.map(x => [hand(x)]).concat([[], [], []]);
    // frame() 在 video.readyState 檢查之前消耗這個序列，不用相機或模型。
    while (window.__inject.length) await sleep(20);
    const switches = window.__switchState().count - before;
    console.assert(switches === expected, label, { switches, expected });
    rows.push({ label, switches, expected,
      rotation: +(g.state().spinY - spinBefore).toFixed(3),
      selected: window.__bodyList().find(b => b.i === window.__focusState().sel)?.en });
    await sleep(500); // 看完整個飛行終點
    console.assert(!window.__switchState().active, 'Flight should finish');
  };

  // 鏡頭座標 x 增加，鏡像畫面是向左：下一個。一次長掃只切一次。
  await run('左撥：下一個 / left: next',
    [0.35, 0.39, 0.43, 0.47, 0.51, 0.55, 0.59, 0.63], 1);
  await run('右撥：上一個 / right: previous',
    [0.65, 0.61, 0.57, 0.53, 0.49, 0.45, 0.41, 0.37], 1);
  await run('微抖：不切換 / jitter: no switch',
    Array.from({ length: 60 }, (_, i) => 0.5 + (i % 2 ? 0.003 : -0.003)), 0);
  console.table(rows);
  g.reset();
})();
```

也可用 `__gtest.feed([landmarks], timestampMs)` 同步注入、`__gtest.feed([], timestampMs)` 注入無手幀，時間戳須遞增；`__gtest.state()` 可看 `spinX/spinY`、`velX/velY`、`palmActive`、`swipeLocked`、捏合狀態及切換次數。`__gtest.reset()` 只清手勢暫態，不更動儲存的校正值，也不跳過共用 cooldown。需要切回真鏡頭測試時，等佇列清空並 reset 後再啟用相機。

手動驗收：

1. WATCH THE TOUR：先出現土星名稱，再出現天王星與左向光帶，接著照常進入尺度導覽。
2. 右方向鍵切下一個、左方向鍵切上一個；長按只觸發一次。650ms 內重按不連跳。
3. 單指／滑鼠向左快滑，應只切一顆；慢拖仍轉動視角；双指捏放應只縮放，拿掉一指不切換。
4. 名稱應在約 240ms 內完成進場、約 1.1 秒消失；切換中的名稱可跟隨中／英切換。到位視角沒有持續追趕目標的拖尾。
5. 真鏡頭：張掌慢移確認直接跟手；放鬆後慣性減速；向左／向右自然橫掃各切一顆；停手帶微抖後仍可再次撥動；捏合鬆開、改指向與向下收手不切換。

## 已執行驗證與限制

- Node 語法檢查：主 script 與 module script 通過；`git diff --check` 通過。
- 34 項 Node 行為驗證通過：直接載入頁面主 script、完整手勢 module、原始 OneEuro 與本地 Three.js；替代 DOM、WebGL renderer、時間與動畫排程，執行真實判定／輸入事件／鏡頭變換邏輯。涵蓋多幀率雙向快撥、慢移與放手衰減、抖動、停留重啟、短暫丟手、長掃／反向回手不連跳、捏合／指向／拳／收手／跳點排除、双手捏合、觸控與鍵盤、跨輸入 cooldown、語言切換、隱藏矮行星與首尾環繞、取消飛行、免鏡頭注入、導覽開場與後續尺度導覽。
- 420ms 飛行完成時，以真實 Three.js 矩陣與投影確認目標落在畫面中心，倍率到位；連續慢掌測試沒有新增 DOM 查詢。
- 本執行環境禁止綁定本機 HTTP port（`Operation not permitted`），Chrome 啟動亦被限制，因此**未完成真瀏覽器畫面、Web Animations API 合成效果與手機相機實測**。以上測試不是畫面驗收；實際裝置上的濾波手感、辨識延遲與視覺提示仍需 Leo 親測。
