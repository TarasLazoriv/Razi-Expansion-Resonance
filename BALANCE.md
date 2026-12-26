# Resonance 0.1.0 · Production notes

Reference profile · Factorio 2.1.28, Razi Protocol 3.8.3, Expansion 0.1.13, Exotic Space Industries Razi 1.1.12. Figures assume normal quality, standard cost, no modules or beacons and full power. The comparisons include native productivity where indicated. They measure direct ingredients. Shipping, heating, mining, research bonuses and by-product recovery depend on the factory.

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

The parent Expansion already retires 21 containers, four loaders and four tanks. Resonance first retired five early machines. The second pass retires 24 more equipment types from production. The tally counts hardware, excluding recipes for upgrades, synthetic copies and variants.

| Former EI equipment | Count | Where the work goes |
| --- | ---: | --- |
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

Resonance owns this change because it already balances the EI recipes and depends on both mods. Expansion alone still supports profiles without EI. Both washers and morphium extraction supply `el_pure_iron` or `el_pure_copper`. Each metal can use a single belt, chest and filter.

| Route from 100 raw ore | Purified ore | Plates |
| --- | ---: | ---: |
| Smelt raw ore | — | 50 |
| Wash, smelt | 50 | 75 |
| Wash, arc melt, cast | 50 | 100 |
| Enrich, wash, arc melt, cast | 66⅔ | 133⅓ |
| Crush, enrich, wash, smelt | 100 | 150 |
| Crush, enrich, wash, arc melt, cast | 100 | 200 |

These are long-run averages for either metal, excluding modules, by-products and ore returns. Crushing yields an average of 1.5 crushed ore per raw ore. Enrichment converts nine to six, then the washer converts enriched ore one to one. Direct smelting takes 9.6 seconds for three plates at crafting speed 1, preserving 3.2 seconds per plate. Crushing and enrichment retain productivity bonuses. The two ore washing recipes, enriched washing, direct smelting of purified ore, arc melting and casting have a productivity cap of zero.

Both washes turn 10 raw ore into 5 purified ore. Fast washing uses 50 water in one second and supports water recovery. Water-saving washing uses 10 water in two seconds and can feed fluorite recovery. Keep their effluents separate. Each purified ore yields either 200 units for casting at 100 per plate or 20 units for casting at 10 per plate. The concentrated melt can share pipes with remelted scrap of the same metal. The iron variant also feeds EI steelmaking.

The recycler has a 25% chance to return the same purified ore. Refunding raw ore from a mixed stack would let the player run the same material through crushing and enrichment bonuses again.

### Sizing an ore line

With normal machines at crafting speed 1, one fast washer or two water-saving washers produce five purified ore per second from ten raw ore per second. One arc furnace on the 200-unit recipe feeds two 100-unit casters for **10 plates per second**. A furnace on the 20-unit recipe feeds four 10-unit casters for **8 plates per second**. The latter also accepts remelted scrap through the same fluid network. Separate the two types of wastewater even if the washers feed a common belt.

In a full crushing and enrichment line, the crusher returns 5 ore per 100 on average. Filtering the 416⅔ units of K2 dirty water for the same metal returns another 0.4167 ore. Recirculating both streams gives a long-run average of **211.45 plates per 100 fresh ore** (`200 / (1 − 0.05 − 1/240)`). This assumes a steady supply of acid and water, no modules and no other input streams.

The later Space Age foundry retains a reason to ship calcite. On the reference profile, 40 enriched ore and one calcite yield 600 molten metal before productivity. With the foundry's built-in 50% bonus at both steps, standard casting gives 135 plates per 40 enriched ore over time. The arc route gives 80 without calcite. This comparison uses the separate Space Age melt, which cannot feed the two arc casting recipes.

## Material accounting

- Lead has an important tradeoff in the parent Expansion mod. Per 100 ore, smelting crushed lead averages 125 lead plates. Enrichment, purification and arc casting average 83.3 lead plates plus 27.8 extra copper ore from enrichment. Both alternatives also receive the same initial crushing by-products. If lead is the constraint, use the short route. Resonance leaves this parent recipe unchanged.
- 75 neodymium chunks smelt into 25 ingots. Crushing yields 25 powder. With 15 hydrofluoric acid, purification yields 15 purified powder and 5 solution. Arc melting yields 300 molten neodymium. Casting with 30 crushed coal yields 30 ingots. The previous route yielded 10.
- Two mechanical parts return 8 molten metal, below the 10 required to recast a plate. Productivity is capped on both directions, including the metalworks variants.
- The recycler refunds one quarter of solid inputs per product for purified neodymium powder, steel blend and stabilizers. A stabilizer now returns plasma cubes and EU circuits. High-tech parts still require a protected exotic assembler.

## Manual playtest checklist

- Start from an empty factory. Check the pacing of the first crusher, heat and steel costs, and the first reason to build the packaging station.
- Try both Gaia landings, one with an accessible terminal and one using the remote blueprint. Record time to the first ten G, repair materials, seed losses and heating outages.
- Run the Q line for an hour with real logistics. Track samples lost during restarts, material waiting in cargo and the share of time growers are starved.
- Compare one complete shipment of conventional and Resonance electronics with the modules, power and shipping available at that point in the campaign.
- On a copy of a late save, verify the zero-gravity lab, certification, ignition and victory. Repeat with previously completed ignition. Check co-op force changes and inspect the guide at different UI scales.

## Заміни обладнання

| Раніше в EI | Тепер |
| --- | --- |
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

Очищену залізну руду з різних рецептів можна змішувати на одному конвеєрі. Те саме стосується мідної. Швидке промивання дає змогу повернути воду, а ощадне витрачає вп’ятеро менше води й дає сировину для флюориту. Стічні води відводьте окремими трубами.

Зі 100 руди без модулів і повернення побічних продуктів ви отримаєте 50 плит у звичайній печі, 75 після промивання або 100 після промивання й дугової плавки з литтям. Якщо перед промиванням подрібнити та збагатити руду, у середньому вийде 150 плит у печі або 200 у ливарні. Для виходу дугової печі 20 виберіть лиття на 10, для 200 — на 100.

Для 10 плит за секунду без модулів поставте один очисник зі швидким промиванням або два з ощадним, одну дугову піч на 200 і дві ливарні на 100. Витрата становитиме 10 одиниць звичайної руди за секунду. На повній лінії зі збагаченням повертайте руду з дробарки та фільтра брудної води K2 на вхід дробарки. Тоді зі 100 одиниць свіжої руди в середньому вийде 211,45 плити.

На старті поставте окремі дробарки K2 для заліза й карбонізованого вугілля. Із 20 залізних плит і 4 одиниць карбонізованого вугілля отримаєте 10 сталевих плит. Повна переробка 75 шматків неодиму дає 30 зливків, звичайна плавка дає 25.

Якщо бракує свинцю, плавте подрібнену руду напряму. Зі 100 руди в середньому виходить 125 свинцевих плит. Якщо потрібна також мідь, довгий шлях через збагачення, очищення й лиття дає приблизно 83 свинцеві плити та додаткові 28 одиниць мідної руди. Спільні побічні продукти дроблення в обох випадках однакові.

Станцію корпусування варто ставити там, де постачання обмежене конкретним матеріалом. Порівняно з електромагнітним заводом без модулів вона економить 2 одиниці рідкісних металів на 12 процесорів або 2 гольмієві плити на 30 надпровідників. За це доведеться налагодити виробництво напівпровідників або підвозити протоколи випробувань і нанотрубки. Якщо стандартна лінія вже працює з потужними модулями продуктивності, перевірте витрати перед перебудовою.

На Геї відремонтуйте термінал або придбайте його технологію дистанційно за 100 знань. Для будівництва знадобиться по 10 зразків даних про резонанс, електронних деталей та енергетичних кристалів. Збережіть 100 знань на біокамеру. Відкладіть насінину та 4 смоли для розмноження. Перший зразок даних повертайте в синтезатор.

Для обов’язкового маршруту за базової вартості потрібно 3 140 W, 3 100 G, 2 480 Q і 40 H. На квантові дослідження відведіть 78 циклів запису матриць. Для супермагнітів на Весті потрібні додаткові матриці. На завершення доставте на орбіту по 40 пакетів Q, H і карток Бітлджуса. Останні 40 Q уже входять до загальної кількості.

Якщо хочете підготувати партію квантових еталонів за годину, для 620 високоенергетичних кристалів без бонусів знадобиться 11 звичайних вирощувачів або 6 із біологічним рецептом. Залиште в кожному хоча б один кристал на наступний цикл. Для 40 протоколів стійкості виділіть окремий біореактор під 160 чистих пластин. За безперервної подачі сировини він упорається за 53 хв 20 с.
