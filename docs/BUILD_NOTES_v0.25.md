# LOVE YOU v0.25 — BUILD NOTES（菜单底部版本行已删 · 终章换用户最新 200×256 图 · 编辑器同步）

2026-12-27 · Godot 4.7.1 · Windows x86_64 · 12 关；终章 = 用户第二张 200×256 最新图（底部重做）。

## 本轮来由
用户贴开始菜单截图，圈出底部「v0.24 · 12 关 · 终章「山心 · 协奏试炼」· 快速上山通道 · 三座雪壁 · 望远镜 W」并说：
「开始菜单下面这一些话去掉（如图）……还有最后一关改一下，地图修改器上面也改成现在的这个」+ 新的 `LEVEL_ROWS` / `CHECKPOINTS` / `DARK_MASK` 全量文本。

## 1. 菜单底部版本行：删除
- `love_you.gd` 的 `_draw_menu` 中整行删除：
  `_cn("v0.24 · 12 关 · 终章「山心 · 协奏试炼」· 快速上山通道 · 三座雪壁 · 望远镜 W", 240.0, 251.0, 9, Color(1,1,1,0.66), 0.0, "center", false)`
- 菜单不再绘制任何底部版本/关卡/特性说明；其余标题、两位角色、心、开始按钮不变。
- 实拍 `exe_shots25/exe_01_menu_v09.png`（1920×1080，菜单底部为空）。

## 2. 终章：用户最新图原样合入
- 从会话日志提取本次 user 消息全文 `user_latest_map_message2.txt`（106,326 chars），解析 `const LEVEL_ROWS`（256×200）、`CHECKPOINTS`、`DARK_MASK`（256×200），写 `final_level_v025_user.json`；校验后复制为 `final_level.json`；v0.24 图备份 `final_level_v0.24.json`，当前另存 `final_level_v0.25.json`。
- 原图未改一字符：`#`10784 · O91 · H22 · V14 · G243 · L27 · `^`59 · `<`79 · `>`70 · `v`8 · N6 · M3 · B0 · W1(104,14) · P1(22,252) · T0 · dark3809；cp(84,244),(84,161),(112,87),(94,37)。
- 与 v0.24 差异：25 行（rows231–255）。新增 V(98,250)(103,245)(59,254)；H(120..123,239)(52,243)(69,246)(70,250)；O(48,253)(57,251)(61,248)；G 柱 x59、x102/104、x103、横梁99..104@243 等；新 `<`x99@232–238、`<`50@251/252、`<`62@245、`>`64@245、`v`98@231/59@237/63@246、`^`63@247、`>`20@250；移除旧 `<`98@240 与 L104@243、旧底部台阶。上半图与左侧快速通道未动；墙字(460,4950)仍在岩格(23,247)。
- `apply_map.py` 应用（备份 `tools/backups/love_you.gd.bak_20261227_050136`）。
- 打开新图检查：`v25_bottom_overview.png` / `v25_bottom_zoom.png` / `v25_bottom_segs.py` 等为临时分析文件。

## 3. 编辑器 v0.25
- `tools/map_editor.html` 230,984 B：`mk_editor_v25.py` 从 gd 重新生成，内嵌新图；标题/说明/版本 v0.25；计数新。
- 迁移：v0.24 终章存档→`loveyou_map_editor_v09_v24_final_backup`；v0.23→`..._v23...`；…；v0.15→`..._v15...`；旧火箭→`..._old_rocket11_backup`；新 v0.25 火箭/终章/level8 恢复；重置 v0.25。
- CDP `editor_cdp_v25.log`：errs=[]；counts: walls10784,V14,O91,H22,G243,L27,R59,Lt79,Gt70,Dn8,M3,W1,T0,dark3809,cps4；guards: oldV024Final ret=false/backup=true/walls10784, oldV015 ret=false/backup=true, newRocket/newFinal/customLevel8 ret=true。截图 `editor_v25_overview.png`、`editor_v25_summit_zoom.png`。

## 4. 验证（如实）
- **结构测试** `tests/love_mech_test.gd`：**242 PASS / 0 FAIL**（v0.24 的 241 条 + 新底部元素断言；3 条计数断言更新为 10784/91O/22H/14V/243G/27L/59^/79</70>/8v；旧位置断言全部仍过）。
- **导出 smoke**：**64 PASS / 0 FAIL**（v0.25 verify exe，`v25_smoke_stdout.log`，`exe_shots25/` 21 张；v0.24 的 63 条 + 新底部元素 check；含菜单实拍、歌单、三句、第1关键位；smoke 走 teleport 检查，不依赖完整旧路线）。
- **编辑器 CDP**：过（见上）。
- **正式 exe**：启动 6s 存活、窗口标题 LOVE YOU；153,267,656 B，SHA 下。
- **自动通关：未通过（未重解）**。旧 `tests/final_playtest.gd` 在新底部失败：出生右行在 x50 被 `<` 与墙挡住/反复受伤；传送到旧 O(93..96,245) 后 r240 的 G(103,240) 与加宽 H(120..123,239) 仍阻挡；旧 665 帧路线不再成立。**本轮不声称新图已自动通关；需要按新底部解谜重写 ops。**
- **性能**：`final_perf.gd` 本轮测量时后台 Blender(404s CPU) + 多 Edge 页面运行，读数不稳：final_entry avg12.07ms p95 30.4 >20ms=34；final_summit avg11.74 p95 28.8；**不作稳定基线**（v0.24 空载曾 16.70ms/0帧>20ms）。新图更密（entry drawcalls 39 vs 26，objects 1753 vs 1736）；建议空载复测。
- **截图**：`final_shots/` 20 张按新图重拍 + `_contact.jpg`；`final_map_overview.png`（v0.25 标题、**无旧路线绿线**）；`previews_v25/` 9 张（含 v24 出生地拼图）。旧 `final_route_samples.json` 是 v0.24 路线，不引用；地图包不附。
- 未改：v0.24 的第1关键位牌、02/04/06 出生句、连续歌单（title→day→night→battle loop=false finished才切）；08 修改、火箭「它」；火箭关/11 关、1–11 关全部未动。

## 交付（v0.25）
| 文件 | 大小 | SHA-256 |
|---|---:|---|
| `D:\3DGame_New\deliverables\LOVE_YOU_v0.25_Windows.exe` | 153,267,656 B | `0c4434cbda9e18ba155165334be839de6563ffbd86f474e5433b03482ab50f6f` |
| `D:\3DGame_New\deliverables\LOVE_YOU_v0.25_Windows.zip` | 85,180,765 B | `9794cd1e2293b99188f54d51b5faa3d78c4de63a5c1fb8f418ff7f64e0e0327d` |
| `...\LOVE YOU v0.25.exe` | 153,267,656 B | 同上 |
| `README.md` / `HOW_TO_PLAY.txt` | v0.25 | — |
| `map_editor.html` | 230,984 B | v0.25 新图 |
| `final_level_12_200x256.json` | 104,592 B | 用户最新图 |
| `final_level_11_rocket_68x24.json` | 未改 | — |
| `preview_final_map.png` / `preview_final_rooms.jpg` | 新图 v0.25 / 20 场景 | — |
| `preview_editor.jpg` / `preview_editor_zoom.jpg` | v0.25 编辑器 | — |
| 旧 preview_rocket / scope_ending / text_clarity / telescope + 3 telescope PNG | 沿用 | — |
- 包 18 文件；`C:\Users\42781\Documents\LOVE YOU v0.25 Windows\` 同 18；`.sha256.txt`。
- 地图包 `FINAL_MAP_SHANXIN_v1`：新 JSON、new editor images、rooms(20)、overview、README v0.25；不附旧路线样本。
- 保留 v0.8–v0.24；旧图 `final_level_v0.24.json` 等。
- extras：`LOVE_YOU_v0.24_captions_preview.jpg`（出生地拼图沿用）+ `exe_shots25/exe_01_menu_v09.png`（菜单实拍）。

## 修改文件
`scripts/love/love_you.gd`（删菜单底部行、LEVELS[11]/cps/dark 经 apply_map 更新）· `project.godot`/`export_presets.cfg` 0.25.0 · `tests/love_mech_test.gd` 242 · `tools/export_smoke_autoload.gd` 64 · `tools/map_editor.html` v0.25 · README/HOWTO · map README/BUILD NOTES · previews_v25/final_shots/exe_shots25/editor_v25_* · `mk_editor_v25*` / `mk_previews25.py` 等。
* `tests/final_playtest.gd` 未改（旧路线，已不适用于 v0.25）；不是本轮验证依据。*

## 备注 / 待办
- **需要的话下一轮重解新底部自动路线**（新 G/H/V/O/刺组合），或由用户游玩验证。
- 菜单版本行已彻底删除（全代码中该字符串不再绘制）；`project.godot` 仍有 version 0.25.0（不影响菜单显示）。
- 固定图未动：用户最新图上"左侧快速上山通道"与旧底部新机关并存；旧 `final_playtest` 的 10,548 samples / 路线图不再代表本版本。
2026-12-27
