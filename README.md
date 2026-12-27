# Razi Expansion - Resonance

<img src="thumbnail.png" width="120" height="120" align="right" alt="Resonance">

**Resonance** is an expansion for [Razi Protocol](https://mods.factorio.com/mod/razi-protocol) built around **deep integration of Exotic Space Industries into Razi Expansion**. The two now share machines, production lines and a research path from your first steel on Nauvis to Convergence.

**Shared production.** You can run 70 Exotic Industries recipes on machines you already use. Start by making charcoal in a stone furnace. Later, four 248k machines handle 43 of those recipes for ore washing, melting, casting and crystal growth.

**Shared research.** Resonance retires eight redundant science packs. Four specialized packs take you from engineering on Nauvis through alien biology on Gaia to quantum research and orbital certification. That certification unlocks Convergence ignition.

**Factorio 2.1 · Space Age · Razi Protocol · v0.1.5** · [MIT License](LICENSE)

[Install or upgrade](#install-or-upgrade) · [Research](#research-on-gaia) · [Progression checks](PROGRESSION.md) · [Українською](docs/mod-page.uk.md)

> [!IMPORTANT]
> **Upgrading an existing factory?** Keep an untouched save. If old Exotic Industries science packs are still in labs, [preserve the old slots for the first load](#moving-an-existing-save) so the mod can exchange their contents.

In Alt mode, lab cards now sit on the dome above the module slots. Look for a gold gear on the engineering card, a green leaf for biology, a blue atom for quantum research and a violet ring for stability.

![Four Exotic Industries research requirements merge into three technologies, and 70 recipes move to existing machines](docs/diagrams/en/integration.png)

## Follow the metal

Crush the ore, enrich it, then wash it in a purifier. The arc furnace melts the purified ore. Run iron and copper on separate lines. With this setup, 100 ore yields an average of 200 plates in a 248k caster or 300 in a Space Age foundry. Each metal has its own melt, shared by both casting systems. Tin, gold, platinum and molybdenum also work with both systems.

![Iron and copper from ore to plates](docs/diagrams/en/ore.png)

Combine wastewater from enrichment and washing for filtration. Keep metal-rich acid solution in a separate pipe.

## Choose a route for your factory

With limited power or space, direct smelting gets plates moving quickly. When ore is scarce, add crushing and enrichment. If calcite is plentiful, use Space Age foundries for both melting and casting. Their built-in productivity applies twice.

![Five routes compared per 100 ore](docs/diagrams/en/yield.png)

These are long-run averages with standard casting, normal quality, no modules and no credit for recovered ore. A single delivery may leave part of a batch in a machine.

## Make steel before launch

Research **Coal carbonization** to use all three recipes in standard furnaces, starting with the stone furnace. Two wood yield three charcoal. One coal or one charcoal yields one carbonized coal. Existing coke furnaces keep working.

Run two Krastorio crushers in parallel. Feed one iron plates and the other carbonized coal. Mix the powders, then smelt the blend. The steam crusher on Muluna gives you another option later. One blend of 40 iron powder and 8 crushed carbonized coal yields 10 steel plates.

![Early steel from iron plates and carbonized coal](docs/diagrams/en/steel.png)

Existing machines take over many jobs that used to require separate Exotic Industries buildings. Dedicated equipment stays where it has a distinct job, including deep drilling, alien biology and resonance processing.

The **electric drying furnace** unlocks alongside the electric furnace. Combine a drying furnace, two compact steam engines, four steel plates and two advanced circuits. It dries twice as fast, uses 300 kW and fits the same 2×2 space. Keep the steam outlet connected so the line can run continuously.

## Research on Gaia

The matrix button opens a supply planner for your current research progress. It counts shared prerequisites once. Pack heat, power and lightning protection for Gaia. Repair a terminal or buy its blueprint for 100 knowledge, then reserve another 100 for the bio-chamber. Stand within 16 tiles of a working terminal to buy it.

![Four research packs and the cost of certification](docs/diagrams/en/research.png)

Keep a spare alien seed. If you lose the last one, the bio-chamber can grow a replacement on Gaia. For certification, send 40 quantum references, 40 stability records and 40 Beetlejuice cards to a singularity lab on a zero-gravity platform.

## Keep the synthesizer running

Return one resonance data sample to the synthesizer and send the other to a resonance bench. Ship matrices out of Gaia for quantum research, supermagnets on Vesta and energy control units. Reserve 310 matrices for the full quantum research route at standard cost before budgeting for industry.

![Reference matrix production and uses](docs/diagrams/en/matrix.png)

The packaging station also makes processors, insulated wire and superconductors. The resonance bench can supply energy injector pylons.

## Finish Convergence

On Razi Protocol 3.8.3, craft a big crusher on the Athos research branch to unlock particulate science. Keep a platform with a hub in orbit around Linox while researching the landing site.

Certification opens the way to ignition. The campaign still requires five shipments. Before the last one, defeat all nine Nexus bosses, power a radar in each of seven systems, visit the destinations on the deep-space chart aboard a platform and build a Dyson receiver. The Exotic Industries black hole is an optional power project.

## Research and equipment reference

| Research | First production step | Where to use it |
| --- | --- | --- |
| W · Engineering | Combine circuits, engines and steel mechanical parts | Early engineering and electrical research |
| G · Biology | Bring heat, lightning protection, steam and acidic water to Gaia. Repair a broken terminal, or unlock its blueprint for 100 knowledge. Buy the bio-chamber nearby for another 100. | Alien computing and the resonance synthesizer |
| Q · Quantum | Reserve a resonance data sample. Imprint matrices at a resonance bench on Gaia. | Magnetics and power electronics |
| H · Stability | Supply the nanofactory with clean plating, simulation data, exotic parts, drives, deep space cards and promethium | Deliver H, Q and Beetlejuice cards to a singularity lab on a zero-gravity platform |

The in-game planner includes the Gaia checklist and links to recipes. Its totals exclude existing inventory and lab productivity. The optional **Razi Expansion - Resonance** preset in Milestones tracks 27 production and research goals. Your current preset stays selected until you switch.

Placed machines keep their inventories and recipes. See [where equipment moved](BALANCE.md#one-machine-per-job), [legacy science exchange rates](BALANCE.md#retired-science), [metal yields](FLUIDS.md) and [all six diagrams in PNG and SVG](docs/diagrams/README.md).

## Install or upgrade

Use Factorio 2.1.25 or later in the 2.1 series, Space Age and the complete Razi Protocol profile. The reference setup uses Razi Protocol 3.8.3 with Exotic Space Industries, Krastorio 2, K2 Spaced Out, 248k Redux, Lignumis and Muluna. See [info.json](info.json) for exact dependency versions. English and Ukrainian are included. The separate Razi Ukrainian translation pack is optional.

1. Install **Razi Expansion - Resonance** alongside the pack. For a manual installation, use `razi-expansion-resonance_0.1.5.zip`. GitHub’s source archive has a different directory structure.
2. Disable standalone Expansion (`razi-protocol-balance`) and the one-time transfer helper (`razi-resonance-transfer`). The single Resonance ZIP contains the full Expansion feature set.
3. For a new game, leave the legacy lab setting off, restart Factorio and start a map. For a saved game, follow the steps below.

### Moving an existing save

When adding Resonance to an existing save or upgrading from a version before 0.1.1, drain arc furnace and caster buffers for tin, gold, molybdenum and platinum into tanks. Include iron and copper on first installation. Upgrades from 0.1.1 and 0.1.2 keep the existing fluid scale. [Fluid migration details in Ukrainian](FLUIDS.md#оновлення-збереження).

Factorio removes the contents of deleted lab slots before a script can exchange them. If the labs still hold obsolete packs or you are unsure, follow these steps.

1. Keep the original save. Enable **Resonance · Preserve legacy lab slots for one load** under Mod settings → Startup and restart.
2. Open the original with the current mods. The exchange runs once. Save under a new name.
3. Disable the setting, restart, and load the new save. Leave the setting off for new games. If you missed step 1, repeat the process from the untouched original.

<details>
<summary>Українською · Встановлення, оновлення та перші кроки</summary>

[Повний опис із шістьма схемами українською](docs/mod-page.uk.md)

**Resonance** — розширення для [Razi Protocol](https://mods.factorio.com/mod/razi-protocol). Його головна мета — **поглиблена інтеграція Exotic Space Industries у Razi Expansion**. Обидва моди тепер мають спільні машини, виробничі лінії та шлях досліджень від першої сталі на Наувісі до Конвергенції.

Версія 0.1.5 містить усі функції колишнього балансера. Для встановлення достатньо одного архіву `razi-expansion-resonance_0.1.5.zip` на додачу до збірки Razi Protocol. Для нового фіналу потрібні Гея та сертифікація. Перед останньою поставкою Razi Protocol 3.8.3 також перевіряє дев’ять перемог у Nexus, робочі радари в семи системах, відвідані цілі експедицій і приймач Дайсона. Будувати чорну діру Exotic Industries необов’язково.

Після дослідження **«Карбонізація вугілля»** усі три рецепти доступні навіть у кам’яній печі. З 2 одиниць деревини виходить 3 одиниці деревного вугілля. З 1 одиниці кам’яного або деревного вугілля виходить 1 одиниця карбонізованого. Уже встановлені коксові печі продовжують працювати.

**Електрична сушильна піч** відкривається разом з електропіччю. Для неї потрібні звичайна сушильна піч, два компактні парові двигуни, чотири сталеві плити й дві покращені схеми. Вона сушить удвічі швидше, споживає 300 кВт і займає ті самі 2×2 клітинки. Відводьте пару через наявний вихід, інакше сушіння зупиниться.

**Перед переходом зі старої карти до 0.1.3 або новішої версії** збережіть оригінал. Якщо в лабораторіях залишилися старі пакети EI або ви в цьому не впевнені, виконайте три кроки. Інакше Factorio прибере вміст вилучених слотів до обміну.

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

</details>

## Development and verification

Use Python 3.10+ for the standard-library packaging and test scripts. The [progression report](PROGRESSION.md) explains how to repeat the accelerated research test and recipe checks. Run `python tools/mod_page.py` to build the offline guides and gallery in `dist/mod-page/`. See the [diagram sources](docs/diagrams/README.md) to regenerate the artwork.

```powershell
python tools/build.py
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.5.zip --prepare-labs --save "C:/path/to/old-save.zip"
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.5.zip
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.5.zip --fresh --no-uk --seed 739153 --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.5.zip --expansion ../razi-protocol-balance_0.1.14.zip --legacy-ore --no-uk --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.5.zip --expansion ../razi-protocol-balance_0.1.14.zip --legacy-ore --previous-zip ../razi-expansion-resonance_0.1.0.zip --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.5.zip --expansion ../razi-protocol-balance_0.1.14.zip --compare-split --previous-zip ../razi-expansion-resonance_0.1.1.zip
```

The Windows smoke test copies enabled mod ZIPs, settings, the executable and the newest save into a temporary directory. Use `--profile` and `--save` to select paths, or `--fresh` to generate a new map. Test Lua is loaded through a separate helper mod and is excluded from the distribution. The checks target the reference profile and can require adjustment after upstream releases. A short simulation cannot validate an entire campaign.

Use `--legacy-ore` to create a pre-Resonance save with ore, quality stacks, filters, connected pipes, stored melt, wastewater, acid solution and barrels. The test reloads it with Resonance and checks quantities. To test an update from the earlier 0.1.0 playtest, supply its archive via `--previous-zip` alongside `--legacy-ore` and the current `--zip`.

Use `--prepare-labs` to preserve old input slots in the disposable profile for one load. The normal test removes obsolete slots. Both paths exercise stock exchange in the test mod with all eight item types, quality, split stacks, filters and a belt. The helper has separate storage and runs the exchange twice to catch a duplicate payout.

Use `--compare-split` for a strict comparison with the previous split installation. It compares recipe availability and selected bills of materials, technologies, research queue and progress, machine assignments and progress, and molten stocks by fluid box. Changes to archived recipes and the retired rocket part technology in 0.1.3 can intentionally differ from 0.1.1. Inspect reported differences against the archive list.

Use `--production` for 11,010 ticks of powered machine tests. The helper provides ingredients and power, enables the recipes in the disposable world and copies planetary properties. It checks all 70 transferred jobs for assignment and 112 machine/recipe combinations for output, including six shared melts, all three carbonization recipes in six furnaces, and steam from the electric dryer. For 14 foundry recipes it supplies two batches of ingredients and requires output for three to verify the built-in +50% productivity. These checks isolate crafting and furnace selection. They do not simulate a supply network or planetary hazards.

### Optional recovery for a specific save

For a pre-0.1.1 save with standalone Expansion, `tools/transfer.py` can make a private, one-time transfer mod for **one unchanged save**. Run it while the installed profile still matches the old save. The tool copies the profile and map to a disposable folder, measures the melt in player-owned machines and networks, and benchmarks the same save with the combined ZIP and the helper. It exports a helper only after the measured metal totals match. It never writes to the original save or the game's mod directory.

```powershell
python tools/transfer.py --game "D:/Games/Steam/steamapps/common/Factorio" --save "C:/path/to/old-save.zip" --resonance dist/razi-expansion-resonance_0.1.5.zip --out ../private-transfer
```

Keep that helper private. It contains a map seed, tick, entity locations and amounts. Enable it together with both new mods, open a copy of the original save, and check for the transfer message. Save in a new slot and disable the helper. If the message is missing, keep the original and check that the helper matches the selected save. A later save requires a new measurement.

### Mod architecture and assets

The four recipe categories and new prototypes are registered in `data.lua`. The final-fixes pass reconciles balance, machine categories, research and retired recipes after the parent mods. Shared unlock and archive definitions also drive force migrations. The guide reads research on demand without scanning the factory every tick.

Razi Protocol is the host. It is deliberately omitted from the add-on manifest so the host can list Resonance. On Razi 3.8.3 the Convergence tree and rewritten recipes become available during the host's final pass. When Resonance runs first, it waits for the Nexus vault subgroup registration, restores the original registration function and applies the overlay once. Revisit that boundary if the host changes its final batch. Without the host the integration does not enable its prototypes or runtime controls.

After packaging, run `python tools/preview_labs.py --game "D:/Games/Steam/steamapps/common/Factorio"` to render a separate test map in `dist/preview/`. The left column reproduces 0.1.3, the middle uses the new layout, and the right shows the four Resonance cards and scattered slots. The test uses your installed Krastorio2Assets archive and a disposable profile.

The committed PNGs are ready to use. To regenerate the artwork, run `python tools/icons.py` with Pillow, then `node tools/cards.cjs` and `node tools/machine_art.cjs` with Sharp. Review the supported languages of the parent Razi Protocol before each release. Include its built-in and officially listed translation locales except Russian. The English files are the source for translations.
