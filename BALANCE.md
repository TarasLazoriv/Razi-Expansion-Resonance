# Resonance 0.1.3 · Production notes

Reference profile · Factorio 2.1.28, Razi Protocol 3.8.3, Resonance 0.1.3, Exotic Space Industries Razi 1.1.12. Figures assume normal quality, standard cost, no modules or beacons and full power. The comparisons include native productivity where indicated. They measure direct ingredients. Shipping, heating, mining, research bonuses and by-product recovery depend on the factory.

## Retired science

Eight EI packs no longer have a research consumer. The exchange runs once per save. Follow the [lab upgrade steps](README.md) before loading an existing map. Fractions carry across inventories and stacks of the same force, surface, pack and quality. Each total rounds to the nearest whole item, with halves rounded up. The exchange never awards biological samples, quantum references or final certification stock.

| Retired pack | Old → new | Replacement | Reason |
| --- | ---: | --- | --- |
| Dark age | 9 → 5 | Automation | Nine plate equivalents for five cards, including the core |
| Steam age | 5 → 2 | Logistics | A steam pack takes 1.75 plate equivalents. The green card needs a circuit, a gear and a blank card |
| Computer | 1 → 1 | Chemical | Both consume one advanced circuit per pack |
| Advanced computer | 2 → 1 | Engineering | Credits simulation data and part of an electric engine against an engineering batch |
| Fusion quantum | 5 → 1 | Production | The neutron container is normally returned. Credit the remaining fusion and simulation data |
| Imersite quantum | 10 → 1 | Advanced tech card | Ten imersium plates per batch. The replacement also requires batteries and a robot frame |
| Matter quantum | 10 → 1 | Matter tech card | Restores the card in the original batch |
| Exotic | 1 → 1 | Utility | Late components earn a standard late card without bypassing certification |

The dark age rate counts only standard plates. Two old packs cost one iron and one copper plate. Five blank cards cost two iron plates and one copper plate in wire. One automation core costs three iron and three copper plates. The other rates are balance choices for unequal bills, without module or productivity bonuses. Research progress stays separate.

The default archive removes obsolete inputs from every lab, including derived variants. Four other inputs are dropped only when K2SO or Razi already hide the item and recipe and no technology uses the item. This rule never pays out for a third-party pack. Scripted items such as planetary samples, drones and the alien resonance pack still have uses outside the technology tree.

## Planning the route

| Pack | Units to ignition | Crafts | One machine with inputs ready |
| --- | ---: | ---: | --- |
| W · Engineering | 3,140 | 628 | 188 min 24 s at speed 1 |
| G · Biology | 3,100 | 310 | 62 min in a chemical plant on Gaia |
| Q · Quantum | 2,480 | 310 | 124 min at speed 1 |
| H · Stability | 40 | 20 | 20 min in a speed-2 nanofactory |

The 716 prerequisites of ignition share branches. Count each technology once. The final 40 Q are already included. Optional technologies and science consumed by other processes are extra. Use the matrix button for your force's remaining demand.

1. **First steel.** Two Krastorio crushers handle plates and carbonized coal before space travel. One batch takes 20 iron plates and 4 carbonized coal through crushing, blending and smelting for 10 steel. Stone retains its original K2 sand route. After reaching Muluna, steam crushers can run these operations too.
2. **First landing.** Pack a terminal repair kit, heat, lightning protection, reserve power and pump equipment. Collect resonance data after repairing artifacts. If a terminal ruin is hard to find, spend 100 knowledge on the terminal blueprint remotely after discovering Gaia. Build it with 10 resonance data, 10 electronic parts and 10 energy crystals. Reserve 100 knowledge for the bio-chamber. Stand within 16 tiles of a working terminal to buy it.
3. **Seed safety.** A resin cycle returns the seed with 90% probability. The chance of keeping a lone seed for 30 cycles is only 4.24%. Reserve a seed and four resin for propagation. Grow a flowering seed with oxygen and phytogas and harvest three seeds with morphium. The Gaia recovery recipe can replace a lost seed.
4. **Quantum line.** Plan for 310 matrices, or 78 bench cycles with 2 spare matrices. Return the first resonance sample to the synthesizer each cycle. The 78 net samples take 39 minutes on one synthesizer. Save one high-energy crystal per grower before shipping crystals to the Q line. Standard growth adds one per minute. For 620 crystals per hour, use 11 growers or 6 with the biological recipe and biomass.
5. **Shared computing.** Direct G, Q and H recipes plus those 78 matrix crafts use 9,948 simulation data. Three small simulators in batch mode can supply 216 per minute. Allocate extra capacity for upstream intermediates and optional orders.
6. **Certification.** The H line consumes 160 clean plating, 800 simulation data, 20 promethium chunks, 40 high-tech parts, 20 fusion drives and 20 deep space cards. At 40 seconds per plate and speed 2, one dedicated bioreactor makes that plating in 53 min 20 s. The previous bill took 133 min 20 s. Supply the other lines separately. Take 40 H, 40 Q and 40 Beetlejuice cards to a singularity lab on a zero-gravity platform.

## Choosing a production line

The comparison uses an electromagnetic plant with its native 50% productivity. Fractional batches are averaged across a continuous run. Resonance batches cannot take productivity bonuses. A fully upgraded plant can still win, especially when off-world components are expensive.

| Target | Electromagnetic plant | Resonance | Additional inputs for Resonance |
| --- | --- | --- | --- |
| 12 processors | 24 advanced circuits, 12 rare metals, 40 sulfuric acid | 24, 10, 40 | 1 advanced semiconductor, 4 crushed copper |
| 30 superconductors | 10 each of holmium, copper, tin and plastic, 50 light oil | 8 each, 40 light oil | 1 test report, 2 carbon nanotubes |
| 6 energy control units | 24 low density structures, 12 imersite crystals, 36 components, 12 batteries, 12 activated carbon | 20, 12, 30, 12, 10 | 2 matrices, 2 fusion data |
| 10 energy control units after certification | 40 structures, 20 crystals, 60 components, 20 batteries, 20 activated carbon | 24, 12, 24, 12, 8 | 8 matrices, 4 high-tech parts, 1 fusion drive, 8 fusion data, 12 holmium plates |

Supermagnets inherit Vesta's surface requirements. Build the bench there and supply electrolyte locally. Each batch consumes 4 matrices on top of the science estimate. For superconductors, unlock test reports in the alien tree and supply computing power to a small simulation chamber.

## One machine per job

The integrated Expansion rules retire 21 containers, four loaders and four tanks. After the first five early machines, Resonance retired another 24 equipment types in 0.1.3 and the coke furnace in 0.1.5. The tally counts hardware, excluding recipes for upgrades, synthetic copies and variants.

| Former EI equipment | Count | Where the work goes |
| --- | ---: | --- |
| Coke furnace | 1 | Standard smelting after Coal carbonization. Two wood make three charcoal. One coal or one charcoal makes one carbonized coal. Placed furnaces keep the same recipes. |
| Metalworks I–IV | 4 | Existing furnaces and assemblers. Twelve copies used the same inputs, outputs and durations. Original metalworks retain their private recipes. |
| Electric and advanced crushers | 2 | Electric crusher or big crusher for 18 jobs. The automatic Krastorio crusher gets only three unambiguous inputs. |
| Purifier, arc furnace, caster, grower | 4 | Their 248k counterparts take 14 wash, 16 melting, 7 casting and 6 growth recipes. Set the recipe before connecting pipes. |
| Advanced chemical plant and refinery | 2 | Chemical plant for four processes, oil refinery for biological rocket fuel. The Krastorio advanced chemical plant covers all five. |
| Advanced centrifuge and Neo assembler | 2 | Centrifuge or Mk2, assembler 3 or advanced Krastorio assembler. No exclusive categories disappear. |
| Advanced electric mining drill | 1 | Krastorio Mk2 has the same 0.75 speed and three slots. Use it as the chassis for the 1.25-speed superior drill. |
| Large lab and data center | 2 | Use the advanced Krastorio lab for early shared packs, then specialized labs as needed. The small simulator prepares reports. The unchanged research bill now includes 200 cycles of batch simulation. |
| Air processor | 1 | Krastorio atmospheric condenser supplies oxygen and nitrogen. Research fluid excess handling for the flare stack. |
| Neo belt, underground belt and splitter | 3 | Krastorio superior logistics at 90 items/s. Existing underground pairs remain in place. |
| Advanced steam locomotive and two wagons | 3 | Standard rail. Basic steam trains retain an early role. Electromagnetic trains retain their charging infrastructure. |

The small burner and electric quarries search radii of 10 and 20 tiles, compared with 5.49 for the AAI area drill. Steam mining, thermal furnaces, deep drilling, bulk inserters, scripted alien structures and stabilizer fields retain distinct roles.

**Balance tradeoffs.** The 248k arc furnace uses 400 kW instead of the retired furnace's 30 MW and selects a recipe manually. Casting and growth also use less power. The new hosts require more floor space in several cases. The standard chemical plant and refinery are slower than the former speed-3 machines. The separate six-slot lab is no longer buildable. Measure the impact on power demand and the number of parallel labs in a campaign.

**Save compatibility.** Placed machines retain their internal IDs. Factorio migrates the two EI ore items to their Expansion equivalents, including filters. The common stack limit accommodates a full stack of either original item. Recheck any circuit that used stack counts to measure ore. Hidden machines cannot be manufactured for new blueprints. Check old production lines for changed unlocks and inputs, especially the plasma heater, void engine and superior mining drill. If using Milestones, select the Resonance preset to avoid EI-only goals.

## Shared purified iron and copper

Both washers and morphium extraction supply `el_pure_iron` or `el_pure_copper`. Each metal can use a single belt, chest and filter.

| Route from 100 raw ore | Purified ore | Plates |
| --- | ---: | ---: |
| Smelt raw ore | — | 50 |
| Wash, smelt | 50 | 75 |
| Wash, arc melt, cast | 50 | 100 |
| Enrich, wash, arc melt, cast | 66⅔ | 133⅓ |
| Crush, enrich, wash, smelt | 100 | 150 |
| Crush, enrich, wash, arc melt, cast | 100 | 200 |

These are long-run averages for either metal, excluding modules, by-products and ore returns. Crushing yields an average of 1.5 crushed ore per raw ore. Enrichment converts nine to six, then the washer converts enriched ore one to one. Direct smelting takes 9.6 seconds for three plates at crafting speed 1, preserving 3.2 seconds per plate. Crushing and enrichment retain productivity bonuses. The two ore washing recipes, enriched washing, direct smelting of purified ore, arc melting and 248k casting have a productivity cap of zero.

Both washes turn 10 raw ore into 5 purified ore. Fast washing uses 50 water in one second. Water-saving washing uses 10 water in two seconds. Both discharge industrial dirty water into the same network as K2 enrichment. Acid purification still produces a separate metal-rich solution. Each purified ore yields 20 units of arc melt. Casting uses 10 per plate. Remelted plates and scrap feed the same line. Iron also feeds steelmaking.

The recycler has a 25% chance to return the same purified ore. Refunding raw ore from a mixed stack would let the player run the same material through crushing and enrichment bonuses again.

### Sizing an ore line

At crafting speed 1, one fast washer or two water-saving washers produce five purified ore per second from ten raw ore per second. One arc furnace feeds two casters for **10 plates per second**. Adding an extra furnace to process scrap requires extra casting capacity.

In a full crushing and enrichment line, the crusher returns 5 ore per 100 on average. Enrichment produces 416⅔ units of industrial dirty water. Washing the enriched ore adds another 500. With same-metal filters, every 100 water returns an average of 0.1 ore. Sending only the enrichment stream to the filters yields 211.45 plates per 100 fresh ore on average. Filtering both streams for the same ore and recirculating it yields **212.58** (`200 / (1 − 0.05 − 1/240 − 0.005)`). This assumes a steady supply of acid and water, no modules and no other input streams.

After unlocking the foundry, 40 enriched iron or copper ore give three options. Washing and arc melting produce 800 units. A 248k caster makes 80 plates from this or a standard foundry at +50% averages 120. Smelting those 40 enriched ore in a foundry with one calcite gives 600 × 1.5 = 900 units, enough for 135 plates with the second foundry bonus. This keeps a 12.5% advantage for calcite over the hybrid route.

Standard and pickled iron and copper casting, including cable, sticks and gears, allow up to +100% total productivity. The caster and arc furnace have no bonus. One plate returns 3 units of melt. At the cap, the best pickling recipe returns 4 plates per 15 units plus hydrogen chloride. The loop returns at most 3 × 4 / 15 = 0.8 plates. Ordinary casting returns at most 0.6. Recovering one plate from four gears or a single part from four cables or sticks yields less.

An ordinary gear costs 5 molten iron. Pickling now takes 3.75 molten iron and 5 hydrogen chloride per gear, saving 25% of the metal.

| Metal per 100 raw ore | Full arc line with caster | Same arc line with +50% foundry | Native calcite line with two +50% bonuses |
| --- | ---: | ---: | ---: |
| Iron or copper | 200 | 300 | 337.5 |
| Gold | 200 | 300 | 225 |
| Tin | 180 | 270 | 337.5 |
| Platinum | 45 | 67.5 | 56.25 |
| Molybdenum | 120 | 180 | 225 |

The table uses standard casting without pickling. Gold and platinum benefit from the extra processing. Native gold and tin start from crushed ore, iron and copper start from enriched ore and the other two use raw ore. The molybdenum washer also consumes calcite. Each alternative retains its existing unlock.

## Material accounting

- The integrated purifier recovers nine purified ore per ten enriched lead or tin. Full processing gives 125 lead plates plus 27.8 extra copper ore, or 180 tin plates per 100 raw ore. Titanium yields one plate per purified ore for an average of 50 on the short route or 100 on the full route.
- 75 neodymium chunks smelt into 25 ingots. Crushing yields 25 powder. With 15 hydrofluoric acid, purification yields 15 purified powder and 5 solution. Arc melting yields 300 molten neodymium. Casting with 30 crushed coal yields 30 ingots. The previous route yielded 10.
- Two iron or copper parts return 2 units of melt. Two steel parts still return 8 units of steel. Parts fabrication and remelting do not receive productivity bonuses.
- The recycler refunds one quarter of solid inputs per product for purified neodymium powder, steel blend and stabilizers. A stabilizer now returns plasma cubes and EU circuits. High-tech parts still require a protected exotic assembler.

## Manual playtest checklist

- Start from an empty factory. Check the pacing of the first crusher, heat and steel costs, and the first reason to build the packaging station.
- Try both Gaia landings, one with an accessible terminal and one using the remote blueprint. Record time to the first ten G, repair materials, seed losses and heating outages.
- Run the Q line for an hour with real logistics. Track samples lost during restarts, material waiting in cargo and the share of time growers are starved.
- Compare one complete shipment of conventional and Resonance electronics with the modules, power and shipping available at that point in the campaign.
- On a copy of a late save, verify the zero-gravity lab, certification, ignition and victory. Repeat with previously completed ignition. Check co-op force changes and inspect the guide at different UI scales.

## Очищення у 0.1.3

Перед оновленням старої карти перегляньте [порядок перенесення запасів](README.md#українською). Старі пакети в лабораторіях можна обміняти, лише поки в них збережені відповідні слоти.

У контрольній збірці з Razi Protocol 3.8.3 перевірено 45 типів лабораторій. Під час перенесення вони зберігають 95 слотів для восьми старих пакетів EI. Після вимкнення параметра таких слотів немає. Усі 187 доступних досліджень EI та Resonance мають сумісну лабораторію. Вартість обов’язкової гілки W, G, Q і H збереглася.

Перевірка охопила 25 322 ефекти технологій із посиланнями на рецепти, 121 прихований предмет і 115 прихованих прототипів споруд та обладнання. Це загальні числа з попередніми змінами й похідними варіантами. Тести перевіряють видимість у Факторіопедії, зв’язки поліпшення, виробництво та споживання вилучених предметів.

| Що перевірено | Рішення |
| --- | --- |
| Старі пакети EI | Прибрано 8 видів із лабораторій та з вимог 7 прихованих технологій. «Темна доба» й надалі відкриває кар’єр за 25 червоних пакетів. |
| Інші приховані пакети | Базову картку Krastorio, два пакети Енея й старий пакет Лінокса прибираємо зі слотів лише за відсутності досліджень і за умови, що збірка вже приховала і предмет, і рецепт. |
| Диски Void Processing | Приховано 9 дисків, які втратили призначення після закриття синтезу. Вилучено пов’язані бонуси продуктивності. |
| Частини ракет EI | Прибрано окрему технологію, два способи виготовлення та синтетичну копію. Справжні частини ракет і запуск супутників збережено. |
| Насос Геї, удосконалений соленоїд матриці та ракетне паливо EI | Razi уже закрив їхнє виробництво. Приховано залишкові записи предметів, будівель і похідних рецептів. |
| Копії обладнання | Приховано похідні варіанти застарілого обладнання та радіостанцій. Забрано несумісні зв’язки поліпшення. Поставлені споруди залишаються на карті. |
| Предмети зі скриптовою дією | Збережено дронів, планетарні проби для воріт, інопланетні резонансні пакети для термінала, відходи реактора й об’єкти для ремонту на Геї. |
| Виробництво на старій базі | Закриті від нового будівництва металообробні машини та повітрообробники зберігають робочі рецепти. Доступна утилізація старого обладнання. |

За звичайними рецептами 9 пакетів темної доби коштують стільки ж металу, скільки 5 червоних. Для парової доби прийнято 5 старих за 2 зелених. [Усі вісім коефіцієнтів](#retired-science) застосовуються один раз. Дробові залишки враховуються окремо для кожної команди, поверхні, якості й типу пакета. Схеми, сигнали комбінаторів і персональні запити на доставку слід перевірити вручну.

## Заміни обладнання

| Раніше в EI | Тепер |
| --- | --- |
| Коксова піч | Усі три рецепти доступні у звичайних печах після дослідження «Карбонізація вугілля». Старі печі працюють і далі. |
| Чотири металообробні верстати | Звичайні печі й складальні автомати |
| Дві електричні дробарки | Електрична та велика дробарки збірки. Для сталевої суміші також підійде K2 |
| Очисник, дугова піч, ливарня, вирощувач | Відповідні машини 248k. Спершу виберіть рецепт, а потім під’єднуйте труби |
| Покращені хімзавод і нафтопереробний завод | Звичайні заводи або покращений хімзавод K2 |
| Покращена центрифуга й неоавтомат | Центрифуга або Mk2, складальний автомат 3 або покращений автомат K2 |
| Покращений електробур | Бур K2 Mk2. Він також потрібен для наступного бура EI зі швидкістю 1,25 |
| Велика лабораторія й центр даних | Лабораторії збірки залежно від пакетів. Протоколи готує мала камера моделювання |
| Установка для отримання газів | Атмосферний конденсатор K2. Для надлишків дослідіть факельну установку |
| Неоконвеєри й пізній паровий транспорт | Конвеєри K2 на 90 предметів/с і звичайна залізниця |

Встановлені будівлі залишаються на карті. Для старих креслень із прихованими машинами знадобляться складські запаси або заміна обладнання. У Milestones можна вибрати окремий набір **Razi Expansion - Resonance** із 27 цілями.

## Коротко для гравця

Для кожного металу є одна очищена руда, спільний розплав і вибір між литтям у 248k та Space Age. Швидке промивання дає вдвічі більшу пропускну здатність, а ощадне витрачає вп’ятеро менше води на партію. Стоки обох способів сумісні зі стоками збагачення. Кислотний розчин металів потребує окремої труби.

Зі 100 руди без модулів і повернення побічних продуктів ви отримаєте 50 плит у звичайній печі, 75 після промивання або 100 після промивання й дугової плавки з литтям. Якщо перед промиванням подрібнити та збагатити руду, у середньому вийде 150 плит у печі або 200 у ливарні 248k. За стандартного лиття в Space Age із вбудованими +50% вийде в середньому 300 плит. Заміна промивання й дугової плавки на плавку збагаченої руди з кальцитом піднімає результат до 337,5.

Для 10 плит за секунду без модулів поставте один очисник зі швидким промиванням або два з ощадним, одну дугову піч і дві ливарні. Витрата становитиме 10 одиниць звичайної руди за секунду. Якщо подрібнювати та збагачувати руду, фільтрувати стоки збагачення й промивання на той самий метал і повертати всю отриману руду в дробарку, зі 100 одиниць свіжої руди в середньому вийде 212,58 плити. [Аудит сумісності рідин](FLUIDS.md).

На старті поставте окремі дробарки K2 для заліза й карбонізованого вугілля. Із 20 залізних плит і 4 одиниць карбонізованого вугілля отримаєте 10 сталевих плит. Повна переробка 75 шматків неодиму дає 30 зливків, звичайна плавка дає 25.

Повна лінія зі 100 свинцевої руди дає в середньому 125 свинцевих плит і додаткові 27,8 одиниці мідної руди. Для олова вихід піднято до 180 плит, для титану знижено до 100. Можна й надалі плавити подрібнений свинець напряму заради тих самих 125 плит.

Станцію корпусування варто ставити там, де постачання обмежене конкретним матеріалом. Порівняно з електромагнітним заводом без модулів вона економить 2 одиниці рідкісних металів на 12 процесорів або 2 гольмієві плити на 30 надпровідників. За це доведеться налагодити виробництво напівпровідників або підвозити протоколи випробувань і нанотрубки. Якщо стандартна лінія вже працює з потужними модулями продуктивності, перевірте витрати перед перебудовою.

На Геї відремонтуйте термінал або придбайте його технологію дистанційно за 100 знань. Для будівництва знадобиться по 10 зразків даних про резонанс, електронних деталей та енергетичних кристалів. Збережіть 100 знань на біокамеру. Відкладіть насінину та 4 смоли для розмноження. Перший зразок даних повертайте в синтезатор.

Для обов’язкового маршруту за базової вартості потрібно 3 140 W, 3 100 G, 2 480 Q і 40 H. На квантові дослідження відведіть 78 циклів запису матриць. Для супермагнітів на Весті потрібні додаткові матриці. На завершення доставте на орбіту по 40 пакетів Q, H і карток Бітлджуса. Останні 40 Q уже входять до загальної кількості.

Якщо хочете підготувати партію квантових еталонів за годину, для 620 високоенергетичних кристалів без бонусів знадобиться 11 звичайних вирощувачів або 6 із біологічним рецептом. Залиште в кожному хоча б один кристал на наступний цикл. Для 40 протоколів стійкості виділіть окремий біореактор під 160 чистих пластин. За безперервної подачі сировини він упорається за 53 хв 20 с.
