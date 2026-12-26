# Razi Expansion - Resonance

![Resonance](thumbnail.png)

A Factorio 2.1 add-on for Razi Protocol and Razi Protocol - Expansion. Build a semiconductor line on Nauvis, recover alien technology on Gaia and turn resonance data into reference matrices for quantum research and Convergence.

**0.1.0 is a playtest build.** It changes existing recipes and research requirements. Keep a separate save from before enabling it. The first installation can invalidate queued research before Lua migration code runs. Finish any affected research first if you need to preserve that progress.

**Before replacing an earlier build**, stop feeding the 248k iron and copper arc furnaces. Let the casters finish their batches and move surplus melt into tanks. The upgrade test preserved stored metal in tanks and connected pipes, but a caster's 100-unit internal copper buffer read zero after the recipe changed. Check circuit signals and divide old 248k melt thresholds by ten.

[Українською](#українською) · [Development and verification](#development-and-verification)

## Requirements

Use the complete Razi Protocol profile with Space Age. The reference setup includes Razi Protocol 3.8.3, Razi Protocol - Expansion 0.1.13 (internal name `razi-protocol-balance`), Exotic Space Industries: Razi Protocol 1.1.11 or later, Krastorio 2, K2 Spaced Out, 248k Redux, Lignumis and Muluna. See [info.json](info.json) for the exact dependencies. The separate Ukrainian translation pack is optional.

Install the built `razi-expansion-resonance_0.1.0.zip` alongside these mods. Enable Resonance in the mod manager, restart Factorio and load a copy of your save. GitHub's source archive includes development files and has a different directory structure.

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
- EI and Expansion share one purified ore, one arc melt and one casting recipe per metal for iron and copper. Route ordinary wastewater from both washers and K2 enrichment into one pipe. Keep the metal-rich acid solution and Space Age melts separate. Per 100 ore, expect 50 plates from straight smelting, 75 after washing, 100 after washing and casting, or an average of 200 after crushing, enrichment, washing and casting. These figures exclude modules and recovered by-products.
- Existing machines keep their prototypes and old science stock stays in storage. For new factories, see [where the equipment moved](BALANCE.md#one-machine-per-job). The optional **Razi Expansion - Resonance** preset in Milestones tracks 27 production and research goals. It leaves the current preset alone.

See the [balance notes and playtest checklist](BALANCE.md) for the production targets, material tradeoffs and remaining manual tests.

## Українською

**Razi Expansion - Resonance** поєднує виробництво Exotic Space Industries з кампанією Razi. Для нового фіналу потрібні Гея та сертифікація. Чорна діра залишається додатковим енергетичним проєктом.

Перед встановленням завершіть поточне дослідження, якщо його умови змінюються, і зробіть резервну копію збереження. Factorio може очистити чергу несумісних досліджень до запуску міграції. Перевірте виробництво сталі, заліза, міді, свинцю й золота. Вихід за деякими рецептами зменшився.

**Перед оновленням** зупиніть подачу сировини в дугові печі 248k, дайте ливарням завершити лиття та відведіть надлишок розплаву в резервуари. У тесті перехід зберіг рідину в резервуарах і трубах, але спорожнив внутрішній буфер мідної ливарні. Перевірте сигнали й пороги керування насосами.

**Залізо й мідь.** З кожної очищеної руди виходить 20 одиниць дугового розплаву. На плиту потрібно 10. Змішуйте стоки звичайного промивання та збагачення в одній трубі. Кислотний розчин металів і розплави Space Age тримайте окремо. [Що об’єднано, які є ризики та як оновити старі лінії](FLUIDS.md).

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
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.0.zip
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.0.zip --fresh --no-uk --seed 739153 --production
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.0.zip --legacy-ore --no-uk --production
```

The Windows smoke test copies enabled mod ZIPs, settings, the executable and the newest save into a temporary directory. Use `--profile` and `--save` to select paths, or `--fresh` to generate a new map. Test Lua is loaded through a separate helper mod and is excluded from the distribution. The checks target the reference profile and can require adjustment after upstream releases. A short simulation cannot validate an entire campaign.

Use `--legacy-ore` to create a pre-Resonance save with ore, quality stacks, filters, connected pipes, stored melt, wastewater, acid solution and barrels. The test reloads it with Resonance and checks quantities. To test an update from the earlier 0.1.0 playtest, supply its archive via `--previous-zip` alongside `--legacy-ore` and the current `--zip`.

Use `--production` for 11,010 ticks of powered machine tests. The helper provides ingredients and power, enables the recipes in the disposable world and copies planetary properties. It checks all 67 transferred jobs for assignment and 63 machine/recipe combinations for output, including both metals and legacy equipment. These checks isolate crafting and furnace selection. They do not simulate a supply network or planetary hazards.

The four recipe categories and new prototypes are registered in `data.lua`. The final-fixes pass reconciles balance, machine categories, research and retired recipes after the parent mods. Shared unlock and archive definitions also drive force migrations. The guide reads research on demand without scanning the factory every tick.

The committed PNGs are ready to use. To regenerate the artwork, run `python tools/icons.py` with Pillow and `node tools/machine_art.cjs` with Sharp. Review the supported languages of the parent Razi Protocol before each release. Include its built-in and officially listed translation locales except Russian. The English files are the source for translations.
