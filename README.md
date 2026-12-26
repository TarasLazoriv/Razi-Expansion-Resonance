# Razi Expansion - Resonance

![Resonance](thumbnail.png)

A Factorio 2.1 add-on for Razi Protocol with Space Age. All ore processing lines and equipment changes from Razi Protocol - Expansion are included. Build a semiconductor line on Nauvis, recover alien technology on Gaia and turn resonance data into reference matrices for quantum research and Convergence.

**Before opening an existing save with 0.1.3**, check whether any laboratories still hold obsolete EI packs. Factorio removes the contents of deleted input slots before a script can exchange them. If unsure, follow these steps.

1. Keep the original save. Enable **Resonance · Preserve legacy lab slots for one load** under Mod settings → Startup and restart.
2. Open the original with the current mods. The exchange runs once. Save under a new name.
3. Disable the setting, restart, and load the new save. Leave the setting off for new games. If you missed step 1, repeat the process from the untouched original.

**Version 0.1.3 is a single ZIP.** When upgrading from Resonance 0.1.1 with Expansion 0.1.14, disable the separate `razi-protocol-balance` and `razi-resonance-transfer` mods. Enable only Resonance alongside the Razi pack. The fluid scale is unchanged.

**Only for saves from before 0.1.1**, drain the old arc furnace and caster buffers for tin, gold, molybdenum and platinum. Also drain iron and copper on a first install. Store excess in tanks. The volume of 100-unit arc fluids is divided by ten during conversion. Existing 0.1.0 iron and copper and all native foundry stocks keep their volume. [Migration checklist in Ukrainian](FLUIDS.md#оновлення-збереження).

[Українською](#українською) · [Development and verification](#development-and-verification)

## Requirements

Use the complete Razi Protocol profile with Space Age. The reference setup includes Razi Protocol 3.8.3, Exotic Space Industries: Razi Protocol 1.1.11 or later, Krastorio 2, K2 Spaced Out, 248k Redux, Lignumis and Muluna. See [info.json](info.json) for the exact dependencies. The separate Ukrainian translation pack is optional.

Install the built `razi-expansion-resonance_0.1.3.zip` alongside these mods. Enable Resonance in the mod manager, restart Factorio and load a copy of your save. GitHub's source archive includes development files and has a different directory structure.

## A route through the expansion

| Research | First production step | Where to use it |
| --- | --- | --- |
| W · Engineering | Combine circuits, engines and steel mechanical parts | Early engineering and electrical research |
| G · Biology | Bring heat, lightning protection, steam and acidic water to Gaia. Repair a broken terminal, or unlock its blueprint for 100 knowledge. Buy the bio-chamber nearby for another 100. | Alien computing and the resonance synthesizer |
| Q · Quantum | Reserve a resonance data sample. Imprint matrices at a resonance bench on Gaia. | Magnetics and power electronics |
| H · Stability | Supply the nanofactory with clean plating, simulation data, exotic parts, drives, deep space cards and promethium | Deliver H, Q and Beetlejuice cards to a singularity lab on a zero-gravity platform |

Open the matrix button at the top of the screen for supply estimates, the Gaia checklist and recipe links. The estimates count shared prerequisites once. They exclude existing inventory and laboratory productivity.

- Start steel blending before your first rocket. Feed iron plates and carbonized coal into separate Krastorio crushers. Mix 40 iron powder with 8 crushed carbonized coal, then smelt the blend for 10 steel plates. The Muluna steam crusher remains an option later.
- The packaging station makes processors, insulated wire, energy control units and superconductors. The resonance bench also makes supermagnets on Vesta and energy injector pylons. Send matrices from Gaia and keep an extra sample for the synthesizer.
- Gaia is required for a new victory. Nexus and construction of a black hole remain optional. Razi retains control of its original shipments and victory logic.
- Arc furnaces, 248k casters and Space Age foundries now share a melt for each of iron, copper, tin, gold, platinum and molybdenum. For 100 raw iron or copper ore, crushing, enriching, washing and arc melting give enough liquid for 200 plates in 248k casters or 300 in standard foundries at +50%. Using calcite and foundries for both melting and casting gives 337.5 on average. These comparisons exclude modules and recovered ore. Keep industrial wastewater separate from metal-rich acid solution.
- Placed machines keep their inventories and recipes. See [legacy science exchange rates](BALANCE.md#retired-science). For new factories, see [where the equipment moved](BALANCE.md#one-machine-per-job). The optional **Razi Expansion - Resonance** preset in Milestones tracks 27 production and research goals. It leaves the current preset alone.

See the [balance notes and playtest checklist](BALANCE.md) for the production targets, material tradeoffs and remaining manual tests.

## Українською

**Razi Expansion - Resonance** 0.1.3 містить усі функції колишнього балансера. Для встановлення достатньо одного архіву `razi-expansion-resonance_0.1.3.zip` на додачу до збірки Razi Protocol. Для нового фіналу потрібні Гея та сертифікація. Чорна діра залишається додатковим енергетичним проєктом.

**Перед першим відкриттям старої карти у 0.1.3** збережіть оригінал. Якщо в лабораторіях залишилися старі пакети EI або ви в цьому не впевнені, виконайте три кроки. Інакше Factorio прибере вміст вилучених слотів до обміну.

1. У початкових налаштуваннях модів увімкніть **Resonance · Зберегти старі слоти лабораторій на одне завантаження** та перезапустіть гру.
2. Завантажте оригінал з поточними модами. Після обміну збережіть гру під новою назвою.
3. Вимкніть параметр, перезапустіть гру й відкрийте нове збереження. Для нових карт залиште параметр вимкненим. Якщо пропустили перший крок, почніть знову з оригіналу.

**Перехід з 0.1.1.** Вимкніть окремий Razi Protocol - Expansion і одноразовий Resonance Transfer. Повторно переносити розплави й спорожняти ливарні не потрібно.

**Лише для карт зі старіших версій, ніж 0.1.1, або першого встановлення** збережіть копію карти. Зупиніть подачу сировини на дугову плавку олова, золота, молібдену й платини. Під час першого встановлення так само підготуйте залізо та мідь. Дайте ливарням завершити лиття, відведіть решту розплаву в резервуари й перевірте пороги насосів.

**Спільні розплави.** Кожен із шести металів можна подавати з дугової печі просто в ливарню Space Age. Зі 100 одиниць залізної або мідної руди після подрібнення, збагачення, промивання й дугової плавки виходить 200 плит у ливарні 248k або в середньому 300 у ливарні Space Age. Стоки промивання та збагачення можна змішувати. Для кислотного розчину потрібна окрема труба. [Вихід металів і перехід зі старих версій](FLUIDS.md).

1. Відкрийте довідник кнопкою з матрицею. Він покаже залишок чотирьох видів наукових пакетів.
2. До першого рейсу на Гею підготуйте тепло, захист від блискавок, бурову рідину, пару, кислу воду та комплект ремонту. Знайдіть і відремонтуйте зламаний термінал або відкрийте його рецепт за 100 знань і збудуйте власний. Біокамера коштує ще 100 знань.
3. Повертайте перший зразок у синтезатор. Решту записуйте на еталонні матриці. Якщо зразок або насіння втрачено, доступні резервні рецепти.
4. Перед екзотичним складанням установіть стабілізатор. Завершіть обидві спеціалізації та синхронізацію. Для сертифікації доставте на космічну платформу із сингулярною лабораторією по 40 протоколів стійкості, квантових еталонів і технологічних карток Бітлджуса за базової продуктивності.

Усі власні тексти постачаються разом із модом. Англійська й українська локалізації працюють незалежно від окремого українізатора Razi.

**Куди поділися машини EI.** Нові лінії промивання, дугової плавки, лиття та вирощування кристалів використовують обладнання 248k. Подрібнення перенесено в електричну й велику дробарки. Для хімії підійде звичайний хімзавод, а протоколи випробувань готує мала камера моделювання. Старі машини на карті залишаються. [Таблиця замін і пояснення балансу](BALANCE.md#заміни-обладнання).

## Development and verification

Use Python 3.10+ for the standard-library packaging and test scripts.

```powershell
python tools/build.py
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.3.zip --prepare-labs --save "C:/path/to/old-save.zip"
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.3.zip
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.3.zip --fresh --no-uk --seed 739153 --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.3.zip --expansion ../razi-protocol-balance_0.1.14.zip --legacy-ore --no-uk --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.3.zip --expansion ../razi-protocol-balance_0.1.14.zip --legacy-ore --previous-zip ../razi-expansion-resonance_0.1.0.zip --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.3.zip --expansion ../razi-protocol-balance_0.1.14.zip --compare-split --previous-zip ../razi-expansion-resonance_0.1.1.zip
```

The Windows smoke test copies enabled mod ZIPs, settings, the executable and the newest save into a temporary directory. Use `--profile` and `--save` to select paths, or `--fresh` to generate a new map. Test Lua is loaded through a separate helper mod and is excluded from the distribution. The checks target the reference profile and can require adjustment after upstream releases. A short simulation cannot validate an entire campaign.

Use `--legacy-ore` to create a pre-Resonance save with ore, quality stacks, filters, connected pipes, stored melt, wastewater, acid solution and barrels. The test reloads it with Resonance and checks quantities. To test an update from the earlier 0.1.0 playtest, supply its archive via `--previous-zip` alongside `--legacy-ore` and the current `--zip`.

Use `--prepare-labs` to preserve old input slots in the disposable profile for one load. The normal test removes obsolete slots. Both paths exercise stock exchange in the test mod with all eight item types, quality, split stacks, filters and a belt. The helper has separate storage and runs the exchange twice to catch a duplicate payout.

Use `--compare-split` for a strict comparison with the previous split installation. It compares recipe availability and selected bills of materials, technologies, research queue and progress, machine assignments and progress, and molten stocks by fluid box. Changes to archived recipes and the retired rocket part technology in 0.1.3 can intentionally differ from 0.1.1. Inspect reported differences against the archive list.

Use `--production` for 11,010 ticks of powered machine tests. The helper provides ingredients and power, enables the recipes in the disposable world and copies planetary properties. It checks all 67 transferred jobs for assignment and 92 machine/recipe combinations for output, including six shared melts and legacy equipment. For 14 foundry recipes it supplies two batches of ingredients and requires output for three to verify the built-in +50% productivity. These checks isolate crafting and furnace selection. They do not simulate a supply network or planetary hazards.

### Optional recovery for a specific save

For a pre-0.1.1 save with standalone Expansion, `tools/transfer.py` can make a private, one-time transfer mod for **one unchanged save**. Run it while the installed profile still matches the old save. The tool copies the profile and map to a disposable folder, measures the melt in player-owned machines and networks, and benchmarks the same save with the combined ZIP and the helper. It exports a helper only after the measured metal totals match. It never writes to the original save or the game's mod directory.

```powershell
python tools/transfer.py --game "D:/Games/Steam/steamapps/common/Factorio" --save "C:/path/to/old-save.zip" --resonance dist/razi-expansion-resonance_0.1.3.zip --out ../private-transfer
```

Keep that helper private. It contains a map seed, tick, entity locations and amounts. Enable it together with both new mods, open a copy of the original save, and check for the transfer message. Save in a new slot and disable the helper. If the message is missing, keep the original and check that the helper matches the selected save. A later save requires a new measurement.

### Mod architecture and assets

The four recipe categories and new prototypes are registered in `data.lua`. The final-fixes pass reconciles balance, machine categories, research and retired recipes after the parent mods. Shared unlock and archive definitions also drive force migrations. The guide reads research on demand without scanning the factory every tick.

Razi Protocol is the host. It is deliberately omitted from the add-on manifest so the host can list Resonance. On Razi 3.8.3 the Convergence tree and rewritten recipes become available during the host's final pass. When Resonance runs first, it waits for the Nexus vault subgroup registration, restores the original registration function and applies the overlay once. Revisit that boundary if the host changes its final batch. Without the host the integration does not enable its prototypes or runtime controls.

The committed PNGs are ready to use. To regenerate the artwork, run `python tools/icons.py` with Pillow and `node tools/machine_art.cjs` with Sharp. Review the supported languages of the parent Razi Protocol before each release. Include its built-in and officially listed translation locales except Russian. The English files are the source for translations.
