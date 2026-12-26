# Razi Expansion - Resonance

![Resonance](thumbnail.png)

A Factorio 2.1 add-on for Razi Protocol and Razi Protocol - Expansion. Build a semiconductor line on Nauvis, recover alien technology on Gaia and turn resonance data into reference matrices for quantum research and Convergence.

**0.1.0 is a playtest build.** It changes existing recipes and research requirements. Keep a separate save from before enabling it. The first installation can invalidate queued research before Lua migration code runs. Finish any affected research first if you need to preserve that progress.

[Українською](#українською) · [Development and verification](#development-and-verification)

## Requirements

Use the complete Razi Protocol profile with Space Age. The reference setup includes Razi Protocol 3.8.3, Razi Protocol - Expansion 0.1.13 (internal name `razi-protocol-balance`), Exotic Space Industries: Razi Protocol 1.1.11 or later, Krastorio 2, K2 Spaced Out, 248k Redux, Lignumis and Muluna. See [info.json](info.json) for the exact dependencies. The separate Ukrainian translation pack is optional.

Install the built `razi-expansion-resonance_0.1.0.zip` alongside these mods. Enable Resonance in the mod manager, restart Factorio and load a copy of your save. GitHub's source archive includes development files and has a different directory structure.

## A route through the expansion

| Research | First production step | Where to use it |
| --- | --- | --- |
| W · Engineering | Combine circuits, engines and steel mechanical parts | Early engineering and electrical research |
| G · Biology | Bring heat, lightning protection, steam and acidic water to Gaia. Repair a ruin and buy the bio-chamber at an alien terminal. | Alien computing and the resonance synthesizer |
| Q · Quantum | Reserve a resonance data sample. Imprint matrices at a resonance bench on Gaia. | Magnetics and power electronics |
| H · Stability | Supply the nanofactory with exotic parts, drives, deep space cards and promethium | Research certification in a singularity lab before ignition |

Open the matrix button at the top of the screen for supply estimates, the Gaia checklist and recipe links. The estimates count shared prerequisites once. They exclude existing inventory and laboratory productivity.

- The packaging station makes processors, insulated wire, energy control units and superconductors. The resonance bench also makes supermagnets and energy injector pylons.
- Gaia is required for a new victory. Nexus and construction of a black hole remain optional. Razi retains control of its original shipments and victory logic.
- The conventional ore path through Expansion remains profitable. With 100 iron ore, no modules and no recovery of by-products, EI arc casting now yields 100 plates instead of 500. The crushed and enriched Expansion route yields an average of 200.
- Duplicate steam equipment is retired from new production. Existing entities keep their prototypes. Old science stock is retained without conversion. Back up your save before adding or removing the mod.

## Українською

**Razi Expansion - Resonance** поєднує виробництво Exotic Space Industries з кампанією Razi. Для нового фіналу потрібні Гея та сертифікація. Чорна діра залишається додатковим енергетичним проєктом.

Перед встановленням завершіть поточне дослідження, якщо його умови змінюються, і зробіть резервну копію збереження. Factorio може очистити чергу несумісних досліджень до запуску міграції. Перевірте виробництво сталі, заліза, міді, свинцю й золота. Вихід за деякими рецептами зменшився.

1. Відкрийте довідник кнопкою з матрицею. Він покаже залишок чотирьох видів наукових пакетів.
2. До першого рейсу на Гею підготуйте тепло, захист від блискавок, бурову рідину, пару та кислу воду. Біокамеру відкриває інопланетний термінал за 100 знань.
3. Повертайте перший зразок у синтезатор. Решту записуйте на еталонні матриці. Якщо зразок або насіння втрачено, доступні резервні рецепти.
4. Перед екзотичним складанням установіть стабілізатор. Завершіть обидві спеціалізації та синхронізацію. Для сертифікації потрібно по 40 протоколів стійкості, квантових еталонів і карт Beetlejuice за базової продуктивності.

Усі власні тексти постачаються разом із модом. Англійська й українська локалізації працюють незалежно від окремого українізатора Razi.

## Development and verification

Use Python 3.10+ for the standard-library packaging and test scripts.

```powershell
python tools/build.py
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.0.zip
python tools/smoke.py --game "D:/Games/Steam/steamapps/common/Factorio" --zip dist/razi-expansion-resonance_0.1.0.zip --fresh --no-uk
```

The Windows smoke test copies enabled mod ZIPs, settings, the executable and the newest save into a temporary directory. Use `--profile` and `--save` to select paths, or `--fresh` to generate a new map. Test Lua is loaded through a separate helper mod and is excluded from the distribution. The checks target the reference profile and can require adjustment after upstream releases. A short simulation cannot validate an entire campaign.

The three recipe categories and new prototypes are registered in `data.lua`. The final-fixes pass reconciles balance, machine categories, research and retired recipes after the parent mods. Shared unlock and archive definitions also drive force migrations. The guide reads research on demand without scanning the factory every tick.

The committed PNGs are ready to use. To regenerate the artwork, run `python tools/icons.py` with Pillow and `node tools/machine_art.cjs` with Sharp. Review the supported languages of the parent Razi Protocol before each release. Include its built-in and officially listed translation locales except Russian. The English files are the source for translations.
