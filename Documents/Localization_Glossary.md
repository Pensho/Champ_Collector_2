# Localization Glossary

The owner of translation decisions. Every `.po` file follows it: a term listed here is
translated as listed, everywhere it appears. English is the source text.

## Register

| | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Addressing the player | *du* | *tú* | *vous* | *du* | *你* | Polite *-세요* / *-습니다*, no pronoun | *вы* |
| Variety | Standard German | Neutral Spanish, read in Spain and Latin America | France French | Standard Swedish | Simplified Chinese, mainland | Standard South Korean | Standard Russian |
| Names | Nouns capitalised as German grammar requires | Sentence case | Sentence case | Sentence case | — | — | Sentence case |
| Percent | `15%` | `15 %` | `15 %` (non-breaking space) | `15 %` | `15%` | `15%` | `15 %` (non-breaking space) |
| Punctuation | — | Opening `¡` and `¿` | Non-breaking space before `:` `;` `!` `?` | — | Full-width `，。！？：；（）` and `「」` quotes | Half-width | `«»` quotes |

## Writing rules

- **Statuses take a form that never agrees with its bearer's gender or case**: a noun, or in
  Swedish a verb or participle where the noun reads wrong. English source names stay unchanged.
- **Translate the meaning in the Context column**, never the English word's other senses.
- **Rarities** are category labels: masculine singular in Spanish, French and Russian, whatever
  item they describe.
- **Champion names** take the champion's gender, as the Champions table lists it.
- **Natures** agree with the word for nature (*Wesen*, *temperamento*, *tempérament*,
  *läggning*, *характер*), never with the champion.
- **Russian templates keep a placed name in the nominative**: the sentence is worded around
  `{champion}`, `{status}` or `{tier}` rather than declining it.
- **The skill cooldown label** (`CD {cooldown}`) uses the listed short form.
- A term that appears in no table is translated freely in the `.po` file.

## Core vocabulary

### Attributes

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Health | Leben | Vida | Vie | Hälsa | 生命 | 체력 | Здоровье | *max Health*: maximales Leben, vida máxima, vie maximale, maximal hälsa |
| Attack | Angriff | Ataque | Attaque | Attack | 攻击 | 공격력 | Атака | |
| Defence | Verteidigung | Defensa | Défense | Försvar | 防御 | 방어력 | Защита | |
| Speed | Tempo | Velocidad | Vitesse | Snabbhet | 速度 | 속도 | Скорость | |
| Accuracy | Genauigkeit | Puntería | Précision | Träffsäkerhet | 命中 | 적중 | Меткость | |
| Resistance | Widerstand | Resistencia | Résistance | Motståndskraft | 抗性 | 저항 | Стойкость | The body's power to shrug off debuffs, not an act of resisting |
| Mysticism | Mystik | Mística | Mysticisme | Mystik | 秘法 | 신비력 | Мистика | Must stay distinct from Knowledge |
| Knowledge | Wissen | Saber | Savoir | Kunskap | 学识 | 지식 | Знание | Must stay distinct from Mysticism |
| Critical Chance | Kritische Trefferchance | Probabilidad de crítico | Chance de critique | Kritisk chans | 暴击率 | 치명타 확률 | Шанс крита | Short form on the inspect grid: Krit. Trefferchance, Prob. de crítico, Chance de crit. |
| Critical Damage | Kritischer Schaden | Daño crítico | Dégâts critiques | Kritisk skada | 暴击伤害 | 치명타 피해 | Критический урон | Short form on the inspect grid: Крит. урон |
| critical (hit) | kritischer Treffer | golpe crítico | coup critique | kritisk träff | 暴击 | 치명타 | критический удар | |
| primary attributes | Primärattribute | atributos principales | attributs principaux | primära attribut | 主属性 | 주요 능력치 | основные характеристики | |

### Mechanics

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| buff | Buff | mejora | bonus | buff | 增益 | 버프 | бафф | |
| debuff | Debuff | penalización | malus | debuff | 减益 | 디버프 | дебафф | |
| stack | Stapel | acumulación | cumul | stack | 层 | 중첩 | слой | A counted layer of a status or kit resource |
| charge | Ladung | carga | charge | charge | 充能 | 충전 | заряд | A counted unit of a kit resource (Calibration, Gilded Deck); avoid electrical senses |
| skill | Fertigkeit | habilidad | compétence | förmåga | 技能 | 스킬 | умение | |
| basic skill | Grundfertigkeit | habilidad básica | compétence de base | grundförmåga | 基础技能 | 기본 스킬 | базовое умение | |
| cooldown | Abklingzeit | tiempo de reutilización | temps de recharge | väntetid | 冷却 | 재사용 대기시간 | перезарядка | Turns until a skill can be used again, a wait, not cooling. Short form: AZ, Reut., Rech., Vänt., 冷却, Перезар, 대기. |
| turn | Zug | turno | tour | tur | 回合 | 턴 | ход | Swedish *tur* also means luck; see Luck |
| turn bar | Zugleiste | barra de turnos | barre de tour | turmätare | 行动条 | 턴 게이지 | шкала ходов | |
| zone | Zone | zona | zone | zon | 区域 | 구역 | зона | |
| Echo | Echo | Eco | Écho | Eko | 回响 | 메아리 | Эхо | |
| passive | Passiv | pasiva | passif | passiv | 被动 | 패시브 | пассивное умение | |
| champion | Champion | campeón | champion | kämpe | 英雄 | 챔피언 | чемпион | |
| relic | Relikt | reliquia | relique | relik | 遗物 | 유물 | реликвия | |
| reagent | Reagenz | reactivo | réactif | reagens | 道具 | 소모품 | реагент | |
| graft | Pfropfung | injerto | greffe | ympning | 嫁接 | 접목 | прививка | |
| nature | Wesen | temperamento | tempérament | läggning | 天性 | 성향 | характер | |
| level | Stufe | nivel | niveau | nivå | 等级 | 레벨 | уровень | |
| experience | Erfahrung | experiencia | expérience | erfarenhet | 经验 | 경험치 | опыт | |
| difficulty | Schwierigkeit | dificultad | difficulté | svårighetsgrad | 难度 | 난이도 | сложность | |
| roster | Kader | plantilla | effectif | trupp | 名册 | 명단 | коллекция | The champions a player owns |
| rank | Rang | rango | rang | rang | 阶 | 등급 | ранг | |
| stance | Faden | hilo | fil | tråd | 丝线 | 실 | нить | The Herald of the Loom's held thread |
| Release | Freilassen | Liberar | Libérer | Släpp | 遣散 | 방출 | Отпустить | Giving up a champion for currency |
| Ascend | Aufsteigen | Ascender | Élever | Upphöj | 升华 | 승천 | Возвысить | Spending a champion on another's bonus |
| Engage | Angehen | Afrontar | Engager | Engagera | 进发 | 진입 | Выступить | Entering a map node; not every node is a fight, so avoid *attack* |
| Prepare | Vorbereitung | Preparación | Préparation | Förberedelse | 备战 | 준비 | Подготовка | A pre-fight choice bought with supplies; a noun, paired with Bait |
| Bait | Köder | Cebo | Appât | Bete | 诱饵 | 미끼 | Приманка | A pre-fight choice bought with supplies; a noun, paired with Prepare |

### Rarities

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Common | Gewöhnlich | Común | Commun | Vanlig | 普通 | 일반 | Обычный |
| Uncommon | Ungewöhnlich | Poco común | Peu commun | Ovanlig | 优秀 | 고급 | Необычный |
| Rare | Selten | Raro | Rare | Sällsynt | 稀有 | 희귀 | Редкий |
| Epic | Episch | Épico | Épique | Episk | 史诗 | 영웅 | Эпический |
| Legendary | Legendär | Legendario | Légendaire | Legendarisk | 传说 | 전설 | Легендарный |

### Equipment slots

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Weapon | Waffe | Arma | Arme | Vapen | 武器 | 무기 | Оружие |
| Off-Hand | Nebenhand | Mano secundaria | Main secondaire | Sköldhand | 副手 | 보조 장비 | Вторая рука |
| Boots | Stiefel | Botas | Bottes | Stövlar | 靴子 | 부츠 | Сапоги |
| Primary (relic slot) | Primär | Primario | Primaire | Primär | 主位 | 첫째 | Основной |
| Secondary (relic slot) | Sekundär | Secundario | Secondaire | Sekundär | 次位 | 둘째 | Второй |
| Tertiary (relic slot) | Tertiär | Terciario | Tertiaire | Tertiär | 三位 | 셋째 | Третий |

### Currencies

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Silver | Silber | Plata | Argent | Silver | 银币 | 은화 | Серебро | |
| Supplies | Vorräte | Suministros | Provisions | Förnödenheter | 补给 | 보급품 | Припасы | |
| Tallies | Kerben | Muescas | Encoches | Skåror | 刻痕 | 새김표 | Зарубки | Tally marks cut into wood |
| Fortune's Favor | Gunst Fortunas | Favor de la Fortuna | Faveur de la Fortune | Fortunas gunst | 命运眷顾 | 행운의 은총 | Милость Фортуны | |
| Bone | Knochen | Hueso | Os | Ben | 骨 | 뼈 | Кость | Fortune's Favor tier |
| Brass | Messing | Latón | Laiton | Mässing | 黄铜 | 황동 | Латунь | Fortune's Favor tier |
| Parchment | Pergament | Pergamino | Parchemin | Pergament | 羊皮纸 | 양피지 | Пергамент | Fortune's Favor tier |

### Threads

The Herald of the Loom's thread colours; Spanish and French agree with *hilo* and *fil*.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Silver | Silber | Plateado | Argenté | Silver | 银 | 은 | Серебряная |
| Golden | Gold | Dorado | Doré | Guld | 金 | 금 | Золотая |
| Black | Schwarz | Negro | Noir | Svart | 黑 | 흑 | Чёрная |

## Natures

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Arcane | Arkan | Arcano | Arcanique | Arkan | 奥术 | 비전 | Чародейский |
| Calculating | Berechnend | Calculador | Calculateur | Beräknande | 精算 | 계산적 | Расчётливый |
| Conjurer | Beschwörer | Conjurador | Invocateur | Besvärjare | 召唤 | 소환사 | Колдовской |
| Dexterous | Geschickt | Diestro | Adroit | Smidig | 灵巧 | 민첩 | Ловкий |
| Fierce | Wild | Feroz | Féroce | Vild | 凶猛 | 맹렬 | Свирепый |
| Gluttonous | Gefräßig | Glotón | Glouton | Glupsk | 贪食 | 탐식 | Прожорливый |
| Learned | Gelehrt | Erudito | Érudit | Lärd | 博学 | 박식 | Учёный |
| Marksman | Scharfschütze | Tirador | Tireur d'élite | Skarpskytt | 神射 | 명사수 | Снайперский |
| Reckless | Rücksichtslos | Temerario | Téméraire | Dumdristig | 鲁莽 | 무모 | Безрассудный |
| Resilient | Widerstandsfähig | Resiliente | Résilient | Motståndskraftig | 坚韧 | 강인 | Выносливый |
| Sturdy | Robust | Robusto | Robuste | Robust | 强健 | 튼튼 | Крепкий |

## Places and screens

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Reclaimed City | Verwilderte Stadt | Ciudad Asilvestrada | Cité ensauvagée | Den återtagna staden | 野化之城 | 잠식된 도시 | Одичавший город | Reclaimed by nature and by scavengers |
| Iron Ledger | Eisernes Hauptbuch | Libro Mayor de Hierro | Grand Livre de fer | Järnbandet | 铁账簿 | 철의 장부 | Железный гроссбух | *Ledger* is an account book; Swedish names the bound volume |
| Clockwork Spire | Uhrwerkturm | Torre de Relojería | Flèche d'horlogerie | Urverksspiran | 发条尖塔 | 태엽 첨탑 | Часовой шпиль | |
| Pirate Coves | Piratenbuchten | Calas Piratas | Criques des pirates | Piratvikarna | 海盗湾 | 해적 만 | Пиратские бухты | |
| Jungle | Dschungel | Jungla | Jungle | Djungel | 丛林 | 정글 | Джунгли | |
| Magic Ruins | Magische Ruinen | Ruinas mágicas | Ruines magiques | Magiska ruiner | 魔法遗迹 | 마법 유적 | Магические руины | |
| Town | Stadt | Ciudad | Ville | Stad | 城镇 | 마을 | Город | |
| Adventurers Guild | Abenteurergilde | Gremio de Aventureros | Guilde des aventuriers | Äventyrargillet | 冒险者公会 | 모험가 길드 | Гильдия искателей приключений | |
| Recruitment | Rekrutierung | Reclutamiento | Recrutement | Rekrytering | 招募 | 모집 | Вербовка | |
| Hollow Ledger | Hohles Hauptbuch | Libro Mayor Hueco | Grand Livre creux | Ihåliga bandet | 空账簿 | 텅 빈 장부 | Пустой гроссбух | Keeps the *Ledger* word of Iron Ledger |
| Pity | Garantie | Garantía | Garantie | Garanti | 保底 | 천장 | Гарант | The guaranteed-drop counter |
| Tally Board | Kerbtafel | Tablón de muescas | Tableau des encoches | Skårtavlan | 刻痕榜 | 새김판 | Доска зарубок | |
| Quest Board | Auftragsbrett | Tablón de misiones | Tableau des quêtes | Uppdragstavlan | 任务板 | 의뢰 게시판 | Доска заданий | |
| Armory | Waffenkammer | Armería | Armurerie | Vapenförråd | 军械库 | 무기고 | Арсенал | |
| Shop | Laden | Tienda | Boutique | Butik | 商店 | 상점 | Лавка | |
| Caravan | Karawane | Caravana | Caravane | Karavan | 商队 | 캐러밴 | Караван | |
| Rest Stop | Rastplatz | Lugar de descanso | Halte | Viloplats | 休憩地 | 쉼터 | Привал | A place to recover, not a short break |
| Gamble | Glücksspiel | Apuesta | Pari | Chansning | 赌局 | 도박 | Пари | |
| Gauntlet | Feuerprobe | Prueba de fuego | Épreuve du feu | Eldprov | 试炼 | 시련 | Испытание | Up to 3 fights in a row with no healing between; name the ordeal, not the running-the-gauntlet punishment |
| Boss | Boss | Jefe | Boss | Boss | 首领 | 보스 | Босс | |
| Mini-boss | Zwischenboss | Minijefe | Mini-boss | Miniboss | 精英 | 중간 보스 | Мини-босс | |
| Haul | Beute | Botín | Butin | Byte | 战利品 | 전리품 | Добыча | |
| Overworld | Weltkarte | Mapa del mundo | Carte du monde | Världskarta | 世界地图 | 월드맵 | Карта мира | |
| Tutorial | Tutorial | Tutorial | Tutoriel | Handledning | 教程 | 튜토리얼 | Обучение | |

### Danger markers

Same form rule as statuses.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Ambush | Hinterhalt | Emboscada | Embuscade | Överrumplad | 伏击 | 매복 | Засада |
| Hardened | Abhärtung | Endurecimiento | Endurcissement | Härdad | 硬化 | 단련 | Закалка |
| Harried | Bedrängnis | Acoso | Harcèlement | Ansatt | 袭扰 | 시달림 | Изматывание |
| Watched | Beobachtung | Vigilancia | Surveillance | Bevakad | 监视 | 감시당함 | Слежка |

## Statuses

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Aegis | Ägis | Égida | Égide | Egid | 神盾 | 아이기스 | Эгида | |
| Anchor | Anker | Ancla | Ancre | Ankare | 锚定 | 닻 | Якорь | |
| Attune | Einstimmung | Sintonía | Harmonisation | Avstämning | 调谐 | 조율 | Настрой | |
| Barrier | Barriere | Barrera | Barrière | Barriär | 屏障 | 보호막 | Барьер | |
| Battle Orders | Schlachtbefehle | Órdenes de batalla | Ordres de bataille | Stridsorder | 战令 | 전투 명령 | Боевой приказ | |
| Bleed | Blutung | Sangrado | Saignement | Blödning | 流血 | 출혈 | Кровотечение | |
| Blight | Fäule | Tizón | Flétrissure | Förtvining | 枯萎 | 마름병 | Порча | |
| Blind | Blendung | Ceguera | Aveuglement | Bländning | 致盲 | 실명 | Ослепление | |
| Borrowed Time | Geborgte Zeit | Tiempo prestado | Sursis | Lånad tid | 借时 | 빌린 시간 | Время взаймы | |
| Burning | Brand | Quemadura | Brûlure | Brinner | 灼烧 | 화상 | Горение | Also for the keyword *Burn*; Swedish *brand* is a fire, not the state of burning |
| Catalyst | Katalysator | Catalizador | Catalyseur | Katalysator | 催化 | 촉매 | Катализ | |
| Clarity | Klarheit | Claridad | Clarté | Klarhet | 清明 | 명료 | Ясность | |
| Confound | Verwirrung | Confusión | Confusion | Förvirring | 混淆 | 혼란 | Смятение | |
| Consigned | Verpfändung | Consignación | Consignation | Överlämnad | 托付 | 위탁 | Передача | |
| Cracked Facet | Gesprungene Facette | Faceta agrietada | Facette fêlée | Sprucken fasett | 裂面 | 금 간 단면 | Треснувшая грань | |
| Daunting Strength | Einschüchternde Kraft | Fuerza intimidante | Force intimidante | Skräckinjagande styrka | 威慑之力 | 위압적인 힘 | Устрашающая сила | |
| Dead Weight | Ballast | Peso muerto | Poids mort | Dödvikt | 累赘 | 짐덩이 | Мёртвый груз | |
| Deathward | Todesbann | Guarda de muerte | Garde-mort | Dödsvärn | 护命 | 죽음 방지 | Оберег от смерти | |
| Empower | Stärkung | Potenciación | Puissance | Kraft | 增强 | 강화 | Усиление | |
| Enfeeble | Schwächung | Debilitación | Affaiblissement | Kraftlöshet | 虚弱 | 약화 | Ослабление | |
| Exert | Überanstrengung | Sobreesfuerzo | Surmenage | Överansträngning | 透支 | 혹사 | Перенапряжение | |
| Expose Weakness | Offengelegte Schwäche | Debilidad expuesta | Faiblesse exposée | Blottad svaghet | 破绽 | 약점 노출 | Уязвимость | |
| Exposed Facet | Freiliegende Facette | Faceta expuesta | Facette exposée | Blottad fasett | 暴露面 | 드러난 단면 | Открытая грань | |
| Fatigue | Erschöpfung | Fatiga | Fatigue | Utmattning | 疲劳 | 피로 | Усталость | |
| Fortify | Befestigung | Fortificación | Fortification | Befästning | 坚固 | 견고 | Укрепление | |
| Frenzy | Raserei | Frenesí | Frénésie | Raseri | 狂乱 | 광란 | Неистовство | |
| Haste | Eile | Celeridad | Hâte | Brådska | 急速 | 가속 | Ускорение | |
| Hemorrhage | Blutsturz | Hemorragia | Hémorragie | Blodstörtning | 大出血 | 대출혈 | Кровоизлияние | |
| Hexed | Verhexung | Maleficio | Maléfice | Förhäxning | 诅咒 | 저주 | Сглаз | |
| Insight | Einsicht | Perspicacia | Perspicacité | Insikt | 洞察 | 통찰 | Прозрение | |
| Keen Edge | Scharfe Klinge | Filo agudo | Fil acéré | Vass egg | 锋锐 | 예리한 날 | Острая кромка | |
| Lethal Precision | Tödliche Präzision | Precisión letal | Frappe chirurgicale | Dödlig precision | 致命精准 | 치명적 정밀 | Смертельная точность | French avoids *Précision* (Accuracy) |
| Luck | Glück | Suerte | Veine | Lycka | 幸运 | 행운 | Удача | French avoids *chance*, Swedish avoids *tur* (turn) |
| Mana Burn | Manabrand | Quemadura de maná | Brûlure de mana | Manabränna | 法力燃烧 | 마나 연소 | Сожжение маны | |
| Mirror Coat | Spiegelmantel | Manto espejo | Manteau miroir | Spegelmantel | 镜甲 | 거울 갑옷 | Зеркальный покров | |
| Momentum | Schwung | Impulso | Élan | Momentum | 冲势 | 기세 | Разгон | |
| Opportunist | Opportunismus | Oportunismo | Opportunisme | Opportunism | 投机 | 기회주의 | Оппортунизм | |
| Overflow | Überlauf | Desbordamiento | Débordement | Överflöde | 溢流 | 범람 | Переполнение | |
| Phalanx Guard | Phalanxwehr | Guardia de falange | Garde de phalange | Falangvakt | 方阵守护 | 방진 수비 | Фаланга | |
| Plague | Seuche | Peste | Peste | Pest | 瘟疫 | 역병 | Чума | |
| Premonition | Vorahnung | Premonición | Prémonition | Föraning | 预兆 | 예감 | Предчувствие | |
| Refracted | Brechung | Refracción | Réfraction | Brytning | 折射 | 굴절 | Преломление | |
| Regeneration | Regeneration | Regeneración | Régénération | Regenerering | 持续恢复 | 재생 | Регенерация | Healing every turn, not rebirth |
| Rehearsed | Probe | Ensayo | Répétition | Repetition | 排练 | 예행연습 | Репетиция | A theatre rehearsal |
| Resonance | Resonanz | Resonancia | Résonance | Resonans | 共鸣 | 공명 | Резонанс | |
| Rush | Rausch | Arrebato | Ruée | Rusning | 亢奋 | 질주 | Порыв | |
| Sanction | Sanktion | Sanción | Sanction | Sanktion | 制裁 | 제재 | Санкция | |
| Sanguine Pact | Blutpakt | Pacto sanguíneo | Pacte sanguin | Blodspakt | 血契 | 피의 계약 | Кровавый договор | |
| Sea Legs | Seefestigkeit | Pie marinero | Pied marin | Sjöben | 稳如船老大 | 뱃사람 걸음 | Морская походка | Each language's own idiom |
| Sequence Lock | Sequenzsperre | Bloqueo de secuencia | Verrou de séquence | Sekvenslås | 序列锁 | 순서 고정 | Блокировка очерёдности | |
| Severance | Abtrennung | Escisión | Rupture | Avskiljning | 断绝 | 단절 | Отсечение | |
| Signed Writ | Unterzeichneter Erlass | Orden firmada | Ordonnance signée | Undertecknad skrivelse | 签署令状 | 서명된 영장 | Подписанный указ | |
| Slipstream | Windschatten | Rebufo | Aspiration | Kölvatten | 尾流 | 후류 | Попутный поток | |
| Slow | Verlangsamung | Ralentización | Ralentissement | Långsamhet | 减速 | 감속 | Замедление | |
| Spotlight | Rampenlicht | Foco | Projecteur | Rampljus | 聚光 | 스포트라이트 | Прожектор | |
| Spotted | Markierung | Marca | Repérage | Markering | 锁定 | 포착 | Метка | |
| Steadfast | Standhaftigkeit | Firmeza | Fermeté | Ståndaktighet | 坚定 | 불굴 | Непоколебимость | |
| Stun | Betäubung | Aturdimiento | Étourdissement | Bedövning | 眩晕 | 기절 | Оглушение | |
| Suppress | Unterdrückung | Supresión | Étouffement | Undertryckning | 压制 | 억제 | Подавление | |
| Temporal Leak | Zeitleck | Fuga temporal | Fuite temporelle | Tidsläcka | 时间泄漏 | 시간 누수 | Утечка времени | |
| True Aim | Zielsicherheit | Ojo certero | Visée parfaite | Säkert sikte | 准星 | 정조준 | Верный прицел | Spanish avoids *Puntería* (Accuracy) |
| Unravel | Auflösung | Deshilado | Effilochage | Upplösning | 瓦解 | 해체 | Распад | |
| Vigor | Vitalität | Vigor | Vigueur | Livskraft | 活力 | 활력 | Бодрость | |
| Volatile Mixture | Flüchtige Mischung | Mezcla volátil | Mélange volatil | Flyktig blandning | 挥发混剂 | 휘발성 혼합물 | Летучая смесь | |
| Wanderlust | Fernweh | Ansia viajera | Bougeotte | Reslust | 漫游癖 | 방랑벽 | Тяга к странствиям | |
| Warped | Verzerrung | Distorsión | Distorsion | Förvrängning | 扭曲 | 왜곡 | Искажение | |

## Kit resources

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Steel | Stahl | Acero | Acier | Stål | 钢 | 강철 | Сталь | Tidal Corsair stack; its slot tooltips (*Steel Stack*, *Sea Stack*, *Empty Stack*) join the resource and *stack* |
| Sea | See | Mar | Mer | Hav | 海 | 바다 | Море | Tidal Corsair stack |
| The Gilded Deck | Vergoldetes Deck | Cubierta dorada | Pont doré | Förgyllda däcket | 镀金甲板 | 도금된 갑판 | Позолоченная палуба | A ship's deck |
| Calibration | Kalibrierung | Calibración | Calibrage | Kalibrering | 校准 | 보정 | Калибровка | |
| Infraction | Verstoß | Infracción | Infraction | Överträdelse | 违规 | 위반 | Нарушение | |
| Tension | Spannung | Tensión | Tension | Spänning | 张力 | 장력 | Натяжение | |
| Instability | Instabilität | Inestabilidad | Instabilité | Instabilitet | 不稳 | 불안정 | Нестабильность | |
| Vessel | Gefäß | Receptáculo | Réceptacle | Kärl | 容器 | 그릇 | Сосуд | |
| Scrap | Schrott | Chatarra | Ferraille | Skrot | 废料 | 고철 | Лом | |
| Overgrowth | Wucherung | Proliferación | Prolifération | Igenväxning | 疯长 | 과성장 | Разрастание | |
| Hardened | Abhärtung | Endurecimiento | Endurcissement | Härdad | 硬化 | 단련 | Закалка | Same term as the danger marker |
| Wild Glyph | Wilde Glyphe | Glifo salvaje | Glyphe sauvage | Vild glyf | 狂野符文 | 야생 문양 | Дикий глиф | |

## Champions

| English | Gender | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|---|
| Alchemist | Female | Alchemistin | Alquimista | Alchimiste | Alkemist | 炼金术士 | 연금술사 | Алхимик |
| Appraiser | Male | Gutachter | Tasador | Expert | Värderingsman | 鉴定师 | 감정사 | Оценщик |
| Architect | Female | Architektin | Arquitecta | Architecte | Arkitekt | 建筑师 | 건축가 | Архитектор |
| Bar Brawler | Male | Kneipenschläger | Camorrista de taberna | Bagarreur de comptoir | Krogbråkare | 酒馆斗士 | 술집 싸움꾼 | Кабацкий драчун |
| Bloodmage | Male | Blutmagier | Mago de sangre | Mage de sang | Blodmagiker | 血法师 | 혈마법사 | Маг крови |
| Chronophage | Male | Chronophage | Cronófago | Chronophage | Kronofag | 噬时者 | 시간 포식자 | Хронофаг |
| Cultist | Male | Kultist | Cultista | Cultiste | Kultist | 邪教徒 | 광신도 | Культист |
| Diviner | Female | Wahrsagerin | Adivina | Devineresse | Sierska | 占卜师 | 점술가 | Гадалка |
| Emissary | Male | Gesandter | Emisario | Émissaire | Sändebud | 使者 | 사절 | Эмиссар |
| Herald of the Loom | Male | Herold des Webstuhls | Heraldo del telar | Héraut du métier à tisser | Vävstolens härold | 织机传令者 | 베틀의 전령 | Глашатай Ткацкого станка |
| Hunter | Male | Jäger | Cazador | Chasseur | Jägare | 猎人 | 사냥꾼 | Охотник |
| Jester | Female | Närrin | Bufona | Bouffonne | Narr | 弄臣 | 광대 | Шутиха |
| Knight | Male | Ritter | Caballero | Chevalier | Riddare | 骑士 | 기사 | Рыцарь |
| Plague Doctor | Female | Pestärztin | Médica de la peste | Médecin de peste | Pestdoktor | 瘟疫医生 | 역병 의사 | Чумной доктор |
| Sorcerer | Male | Zauberer | Hechicero | Sorcier | Trollkarl | 术士 | 마법사 | Чародей |
| Symbiote | Male | Symbiont | Simbionte | Symbiote | Symbiont | 共生体 | 공생체 | Симбионт |
| Tactician | Female | Taktikerin | Estratega | Tacticienne | Taktiker | 战术家 | 전술가 | Тактик |
| Thief | Female | Diebin | Ladrona | Voleuse | Tjuv | 盗贼 | 도적 | Воровка |
| Tidal Corsair | Female | Gezeitenkorsarin | Corsaria de las mareas | Corsaire des marées | Tidvattenskorsar | 潮汐私掠者 | 조류의 사략선장 | Корсарка приливов |
| Warlord | Male | Kriegsherr | Señor de la guerra | Seigneur de guerre | Krigsherre | 军阀 | 군벌 | Военачальник |

## Opponents

Personal names (*Bor*, *Ulfrac*, *Vael*, *Vesper*) stay unchanged.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Almsbearer | Almosenträger | Portador de limosnas | Porteur d'aumônes | Allmosebärare | 施舍者 | 구호품 운반자 | Податель милостыни | |
| Bor Bulwark | Bor-Bollwerk | Baluarte Bor | Rempart Bor | Bor-bålverket | 博尔壁垒 | 보르 방벽 | Бастион Бор | |
| Hold the Line | Die Linie halten | Mantener la línea | Tenir la ligne | Håll ställningarna | 坚守阵线 | 전선 사수 | Держать строй | Same as the skill |
| Hue-Eater | Farbfresserin | Devoracolores | Mange-teintes | Färgätaren | 噬色者 | 색 포식자 | Пожирательница красок | Coinage on *hue* |
| Lotling | Lotling | Lotling | Lotling | Lotling | Lotling | Lotling | Lotling | Kept as a name |
| Militia | Miliz | Milicia | Milice | Milis | 民兵 | 민병 | Ополченец | |
| Molten Glass Hound | Schmelzglashund | Sabueso de vidrio fundido | Molosse de verre fondu | Smältglashund | 熔玻猎犬 | 녹은 유리 사냥개 | Пёс из жидкого стекла | |
| Ossuary Keeper | Beinhauswächter | Guardián del osario | Gardien de l'ossuaire | Benhusväktare | 骨堂守卫 | 납골당 관리인 | Хранитель оссуария | |
| Ridge Marksman | Kammschütze | Tirador de la cresta | Tireur des crêtes | Åsskytt | 山脊射手 | 능선 사수 | Стрелок с хребта | |
| Rubble Breaker | Schuttbrecher | Rompescombros | Brise-gravats | Rasbrytare | 碎石者 | 잔해 파쇄자 | Крушитель завалов | |
| Salvage Baron | Bergungsbaron | Barón de la chatarra | Baron de la récupération | Bärgningsbaron | 拾荒男爵 | 고물 남작 | Барон-старьёвщик | |
| Scavenger Skirmisher | Plündererplänkler | Escaramuzador carroñero | Tirailleur charognard | Plundrarskärmytslare | 拾荒游击兵 | 약탈자 척후병 | Застрельщик-мародёр | |
| Spore Hound | Sporenhund | Sabueso de esporas | Molosse sporifère | Sporhund | 孢子猎犬 | 포자 사냥개 | Споровый пёс | |
| Sporeback Matron | Sporenrücken-Matrone | Matrona lomoespora | Matrone dos-de-spores | Sporryggsmatrona | 孢背母兽 | 포자등 여왕 | Спороспинная матка | |
| Vinecutter | Rankenschneider | Cortalianas | Coupe-lianes | Rankskärare | 斩藤者 | 덩굴 절단자 | Лозоруб | |

## Skills

Status and resource names inside skill names follow their own tables.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Acrid Splash | Ätzender Spritzer | Salpicadura acre | Éclaboussure âcre | Frätande stänk | 酸液泼溅 | 산성 물보라 | Едкий всплеск | |
| Aimed Shot | Gezielter Schuss | Disparo certero | Tir ajusté | Riktat skott | 瞄准射击 | 조준 사격 | Прицельный выстрел | |
| Arc Lash | Lichtbogenhieb | Latigazo de arco | Fouet d'arc | Ljusbågsslag | 电弧鞭 | 전호 채찍 | Дуговой хлыст | An electric arc |
| Bar Fight | Kneipenschlägerei | Pelea de taberna | Bagarre de comptoir | Krogslagsmål | 酒馆斗殴 | 술집 난투 | Кабацкая драка | |
| Bash | Wuchthieb | Porrazo | Cogne | Smäll | 猛击 | 강타 | Мощный удар | |
| Blood Bolt | Blutgeschoss | Proyectil de sangre | Trait de sang | Blodspil | 血箭 | 피의 화살 | Кровавая стрела | |
| Boarding Strike | Enterangriff | Golpe de abordaje | Frappe d'abordage | Äntringshugg | 接舷攻击 | 승선 공격 | Абордажный удар | |
| Brace for Impact | Aufprall abfangen | Prepararse para el impacto | Parer au choc | Stålsättning | 严阵以待 | 충격 대비 | Держись крепче | |
| Breaching Charge | Durchbruchsansturm | Carga de brecha | Charge de percée | Genombrytningsstöt | 破阵冲锋 | 돌파 돌격 | Прорывной натиск | |
| Break Guard | Deckungsbrecher | Rompeguardia | Brise-garde | Garderbrytare | 破防 | 방어 파괴 | Пробить защиту | |
| Burning Bolas | Brennende Bolas | Boleadoras ardientes | Bolas enflammées | Brinnande bolas | 燃烧流星索 | 불타는 볼라 | Горящие болас | |
| Cash In | Abkassieren | Hacer caja | Encaisser | Inkassera | 兑现 | 현금화 | Сорвать куш | Idiom: each language's word for collecting a payout |
| Cataclysm | Kataklysmus | Cataclismo | Cataclysme | Kataklysm | 浩劫 | 대격변 | Катаклизм | |
| Catalyst Cloud | Katalysatorwolke | Nube catalizadora | Nuage catalyseur | Katalysatormoln | 催化云 | 촉매 구름 | Облако катализа | |
| Center Stage | Im Mittelpunkt | Centro del escenario | Sur le devant de la scène | Mitt på scenen | 万众瞩目 | 무대 중앙 | В центре сцены | |
| Chant | Gesang | Cántico | Psalmodie | Mässande | 吟诵 | 영창 | Песнопение | |
| Cinder Sermon | Aschepredigt | Sermón de ceniza | Sermon de cendres | Askpredikan | 余烬布道 | 잿불 설교 | Пепельная проповедь | |
| Cinder Spit | Glutspucke | Escupitajo de brasas | Crachat de braises | Glödspott | 余烬吐息 | 잿불 뱉기 | Плевок углями | |
| Citation | Vorladung | Citación | Contravention | Stämning | 传票 | 소환장 | Повестка | A legal summons or ticket |
| Cornerstone | Grundstein | Piedra angular | Pierre angulaire | Hörnsten | 基石 | 초석 | Краеугольный камень | |
| Corsair's Reckoning | Abrechnung der Korsarin | Ajuste de cuentas de la corsaria | Règlement de comptes de la corsaire | Korsarens uppgörelse | 私掠者的清算 | 사략선장의 청산 | Расплата корсарки | The Tidal Corsair is female |
| Crush | Zermalmen | Aplastar | Écrasement | Krossa | 碾碎 | 분쇄 | Сокрушение | |
| Cut Purse | Beutelschneider | Cortabolsas | Coupe-bourse | Fickstöld | 扒窃 | 소매치기 | Щипач | Idiom: a pickpocket |
| Cut the Cloth | Zuschnitt | Cortar el paño | Tailler l'étoffe | Skära tyget | 量体裁衣 | 옷감 재단 | Скроить по мерке | Idiom from tailoring |
| Desecrated Blade | Entweihte Klinge | Hoja profanada | Lame profanée | Vanhelgat blad | 亵渎之刃 | 모독된 칼날 | Осквернённый клинок | |
| Devour Blessing | Segen verschlingen | Devorar bendición | Dévorer la bénédiction | Sluka välsignelse | 吞噬祝福 | 축복 포식 | Пожрать благословение | |
| Disarm | Entwaffnen | Desarmar | Désarmement | Avväpna | 缴械 | 무장 해제 | Обезоруживание | |
| Dissolving Agent | Lösungsmittel | Agente disolvente | Agent dissolvant | Lösningsmedel | 溶解剂 | 용해제 | Растворитель | |
| Escapement Kick | Hemmungstritt | Patada de escape | Coup d'échappement | Gångverksspark | 擒纵踢 | 탈진기 차기 | Удар спуска | A clock's escapement |
| Expose Fallacy | Trugschluss entlarven | Exponer la falacia | Démasquer le sophisme | Avslöja felslutet | 揭穿谬误 | 오류 폭로 | Разоблачить софизм | |
| Fatal Flaw | Fatale Schwäche | Defecto fatal | Faille fatale | Dödlig brist | 致命缺陷 | 치명적 결함 | Роковой изъян | A flaw as a shortcoming, not an error; a pun on the tragic flaw |
| Fateful Glimpse | Schicksalsblick | Vistazo fatídico | Regard fatidique | Ödesblick | 命运一瞥 | 운명의 일별 | Взгляд судьбы | |
| Final Calculation | Letzte Berechnung | Cálculo final | Calcul final | Slutberäkning | 终极演算 | 최후의 계산 | Последний расчёт | |
| Flank Cut | Flankenschnitt | Corte de flanco | Taille de flanc | Flankhugg | 侧翼斩 | 측면 베기 | Удар во фланг | |
| Flaw Analysis | Schwächenanalyse | Análisis de defectos | Analyse des failles | Bristanalys | 缺陷分析 | 결함 분석 | Анализ изъянов | |
| Flicker Zone | Flimmerzone | Zona parpadeante | Zone vacillante | Flimmerzon | 闪烁区域 | 명멸 구역 | Мерцающая зона | |
| Foreclosure | Pfändung | Embargo | Saisie | Utmätning | 查封 | 압류 | Взыскание | |
| Full Appraisal | Vollständiges Gutachten | Tasación completa | Expertise complète | Fullständig värdering | 全面鉴定 | 정밀 감정 | Полная оценка | |
| Grafted Flesh | Gepfropftes Fleisch | Carne injertada | Chair greffée | Ympat kött | 嫁接血肉 | 접목된 살점 | Привитая плоть | |
| Heap On | Draufpacken | Echar más leña | En rajouter | Ösa på | 变本加厉 | 설상가상 | Поддать жару | Idiom for piling more on |
| Hold the Line | Die Linie halten | Mantener la línea | Tenir la ligne | Håll ställningarna | 坚守阵线 | 전선 사수 | Держать строй | |
| Ill Omen | Böses Omen | Mal presagio | Mauvais présage | Ont omen | 凶兆 | 흉조 | Дурное знамение | |
| Inscribe | Einritzen | Inscribir | Graver | Inrista | 铭刻 | 새기기 | Начертание | |
| Inscription Surge | Inschriftwoge | Oleada de inscripciones | Déferlante d'inscriptions | Inskriftsvåg | 铭文涌动 | 각인 쇄도 | Всплеск надписей | |
| Lance Thrust | Lanzenstoß | Embestida de lanza | Coup de lance | Lansstöt | 长枪突刺 | 창 찌르기 | Удар копьём | |
| Lava Zone | Lavazone | Zona de lava | Zone de lave | Lavazon | 熔岩区域 | 용암 구역 | Лавовая зона | |
| Leech Light | Egellicht | Luz sanguijuela | Lumière sangsue | Igelljus | 吸光 | 빛 흡수 | Пиявочный свет | |
| Levied Sanction | Verhängte Sanktion | Sanción impuesta | Sanction infligée | Utdömd sanktion | 课以制裁 | 부과된 제재 | Наложенная санкция | |
| Liquid Courage | Angetrunkener Mut | Valor embotellado | Courage en bouteille | Flytande mod | 酒壮怂人胆 | 술김의 용기 | Храбрость из бутылки | Idiom: courage from drink |
| March Cadence | Marschtakt | Cadencia de marcha | Cadence de marche | Marschtakt | 行军节拍 | 행진 박자 | Маршевый шаг | |
| Miasma | Miasma | Miasma | Miasme | Miasma | 瘴气 | 독기 | Миазмы | |
| Outbreak | Ausbruch | Brote | Épidémie | Utbrott | 爆发 | 창궐 | Вспышка | |
| Pierce Weakness | Schwachstelle durchbohren | Perforar debilidad | Percer la faille | Genomborra svaghet | 洞穿弱点 | 약점 관통 | Пронзить слабину | |
| Power Tide | Kraftflut | Marea de poder | Marée de puissance | Kraftflod | 力量之潮 | 힘의 물결 | Прилив силы | |
| Pratfall Sting | Slapstick-Stich | Aguijón de tropiezo | Piqûre de culbute | Snubbelstick | 摔跤一刺 | 엉덩방아 찌르기 | Укол с кульбитом | A comic fall |
| Prismatic Rain | Prismatischer Regen | Lluvia prismática | Pluie prismatique | Prismatiskt regn | 棱彩之雨 | 무지갯빛 비 | Призматический дождь | |
| Pull the Thread | Am Faden ziehen | Tirar del hilo | Tirer le fil | Dra i tråden | 抽丝 | 실 당기기 | Потянуть за нить | |
| Raise the Frame | Das Gerüst errichten | Alzar el armazón | Monter la charpente | Res stommen | 搭建框架 | 골조 세우기 | Возвести каркас | |
| Rally the Crew | Die Mannschaft sammeln | Reunir a la tripulación | Rallier l'équipage | Samla besättningen | 鼓舞船员 | 선원 규합 | Сплотить команду | |
| Refutation | Widerlegung | Refutación | Réfutation | Vederläggning | 驳斥 | 반박 | Опровержение | |
| Reliquary Ward | Reliquienschutz | Guarda del relicario | Garde du reliquaire | Relikvarieskydd | 圣匣庇护 | 성유물함 수호 | Оберег реликвария | |
| Rending Charge | Reißender Ansturm | Carga desgarradora | Charge déchirante | Slitande anfall | 撕裂冲锋 | 찢는 돌격 | Разрывающий натиск | |
| Rite of Severance | Ritus der Abtrennung | Rito de escisión | Rite de rupture | Avskiljningsrit | 断绝仪式 | 단절의 의식 | Обряд отсечения | |
| Saltwater Shot | Salzwasserschuss | Disparo de agua salada | Tir d'eau salée | Saltvattenskott | 海水射击 | 바닷물 사격 | Солёный выстрел | |
| Septic Lance | Septische Lanze | Lanza séptica | Lance septique | Septisk lans | 腐毒长枪 | 부패의 창 | Гнилостное копьё | |
| Sharp Rebuttal | Scharfe Erwiderung | Réplica mordaz | Riposte acérée | Skarp replik | 犀利反驳 | 날카로운 반론 | Острое возражение | |
| Shield Slam | Schildschlag | Golpe de escudo | Coup de bouclier | Sköldslag | 盾击 | 방패 강타 | Удар щитом | |
| Signal Strike | Signalschlag | Golpe de señal | Frappe signal | Signalslag | 信号打击 | 신호 공격 | Сигнальный удар | |
| Size Up | Abschätzen | Tantear | Jauger | Bedöma | 打量 | 견적 내기 | Прикинуть на глаз | |
| Sizing Cut | Maßschnitt | Corte a medida | Coupe sur mesure | Måttsnitt | 量身斩 | 치수 베기 | Мерный разрез | |
| Slab Toss | Plattenwurf | Lanzamiento de losa | Lancer de dalle | Plattkast | 掷石板 | 석판 던지기 | Бросок плиты | |
| Spore Lash | Sporenpeitsche | Latigazo de esporas | Fouet de spores | Sporpiska | 孢子鞭 | 포자 채찍 | Споровый хлыст | |
| Sporeburst Mend | Sporenheilung | Cura de esporas | Soin sporulé | Sporläkning | 孢爆愈合 | 포자 폭발 치유 | Споровое исцеление | |
| Spotting Shot | Markierschuss | Disparo de marca | Tir de repérage | Markeringsskott | 标记射击 | 포착 사격 | Выстрел-метка | |
| Stab | Stich | Puñalada | Estoc | Stöt | 刺击 | 찌르기 | Укол | |
| Symbiotic Overdrive | Symbiotische Überlastung | Sobrecarga simbiótica | Surrégime symbiotique | Symbiotisk överväxel | 共生超载 | 공생 폭주 | Симбиотический форсаж | |
| Temporal Sinkhole | Zeitschlund | Sumidero temporal | Gouffre temporel | Tidsslukhål | 时间陷坑 | 시간 함몰 | Временная воронка | |
| Thread Snap | Fadenriss | Rotura del hilo | Fil cassé | Trådbrott | 断丝 | 실 끊기 | Обрыв нити | |
| Tithe of Vitality | Zehnt der Lebenskraft | Diezmo de vitalidad | Dîme de vitalité | Livskraftens tiondel | 生命什一税 | 생명의 십일조 | Десятина жизни | |
| Transfusion | Transfusion | Transfusión | Transfusion | Transfusion | 输血 | 수혈 | Переливание | |
| Unstable Rift | Instabiler Riss | Grieta inestable | Brèche instable | Instabil reva | 不稳裂隙 | 불안정한 균열 | Нестабильный разлом | |
| Vault Slam | Sprungschlag | Golpe en salto | Saut écrasant | Hoppslag | 跃击 | 도약 강타 | Удар в прыжке | |
| Weight of Law | Gewicht des Gesetzes | Peso de la ley | Poids de la loi | Lagens tyngd | 法律之重 | 법의 무게 | Тяжесть закона | |
| Wind the Mainspring | Die Zugfeder aufziehen | Dar cuerda al resorte | Remonter le ressort | Dra upp drivfjädern | 上紧发条 | 태엽 감기 | Завести пружину | |
| Woven Blessing | Gewobener Segen | Bendición tejida | Bénédiction tissée | Vävd välsignelse | 编织祝福 | 엮인 축복 | Сотканное благословение | |
| Writ of Seizure | Beschlagnahmebefehl | Orden de decomiso | Mandat de saisie | Beslagsorder | 扣押令 | 압수 영장 | Ордер на изъятие | |
| Zap | Funke | Chispazo | Décharge | Gnista | 电击 | 찌릿 | Разряд | |

## Passives

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Arcane Instability | Arkane Instabilität | Inestabilidad arcana | Instabilité arcanique | Arkan instabilitet | 奥术不稳 | 비전 불안정 | Чародейская нестабильность | |
| Between the Plates | Zwischen den Platten | Entre las placas | Entre les plaques | Mellan plåtarna | 甲缝之间 | 갑옷 틈새 | Между пластин | |
| Bloodscent | Blutwitterung | Rastro de sangre | Flair du sang | Blodvittring | 嗅血 | 피 냄새 | Запах крови | |
| Calibration | Kalibrierung | Calibración | Calibrage | Kalibrering | 校准 | 보정 | Калибровка | |
| Caravan Cadence | Karawanentakt | Cadencia de caravana | Cadence de caravane | Karavantakt | 商队节拍 | 캐러밴의 박자 | Ритм каравана | |
| Carrion Bloom | Aasblüte | Flor de carroña | Floraison charognarde | Asblomning | 腐尸之花 | 시체꽃 | Падальный цвет | |
| Chosen Vessel | Auserwähltes Gefäß | Receptáculo elegido | Réceptacle élu | Utvalt kärl | 天选容器 | 선택된 그릇 | Избранный сосуд | |
| Comorbidity | Komorbidität | Comorbilidad | Comorbidité | Komorbiditet | 并发症 | 합병증 | Коморбидность | |
| Contagion Bond | Ansteckungsband | Vínculo de contagio | Lien de contagion | Smittoband | 传染纽带 | 전염 유대 | Заразная связь | |
| Couched Lance | Eingelegte Lanze | Lanza en ristre | Lance couchée | Fälld lans | 平举骑枪 | 겨눈 창 | Копьё наперевес | The historical term for a lance lowered to charge |
| Detritivore | Detritusfresser | Detritívoro | Détritivore | Detritivor | 食腐者 | 잔해 포식자 | Детритофаг | |
| Double the fun! | Doppelter Spaß! | ¡Doble diversión! | Double plaisir ! | Dubbelt så kul! | 双倍快乐！ | 재미 두 배! | Вдвое веселее! | |
| Field of Study | Fachgebiet | Campo de estudio | Domaine d'étude | Studieområde | 研究领域 | 연구 분야 | Область знаний | |
| Foresight | Voraussicht | Previsión | Prévoyance | Förutseende | 远见 | 선견지명 | Предусмотрительность | |
| Fresh Batch | Frische Charge | Hornada fresca | Fournée fraîche | Färsk sats | 新鲜出炉 | 갓 끓인 한 솥 | Свежая партия | |
| Glamour | Blendwerk | Encanto | Charme | Bländverk | 魅惑 | 매혹 | Чары | |
| Glass Refraction | Glasbrechung | Refracción del cristal | Réfraction du verre | Glasbrytning | 玻璃折射 | 유리 굴절 | Преломление стекла | |
| Graft | Pfropfung | Injerto | Greffe | Ympning | 嫁接 | 접목 | Прививка | |
| Gravitic Rot | Gravitationsfäule | Podredumbre gravítica | Pourriture gravitique | Gravitationsröta | 重力腐蚀 | 중력 부패 | Гравитационная гниль | |
| Hemoclarity | Hämoklarheit | Hemoclaridad | Hémoclarté | Hemoklarhet | 血明 | 혈명 | Гемоясность | |
| Hollow Hunger | Hohler Hunger | Hambre hueca | Faim creuse | Ihålig hunger | 空虚饥饿 | 공허한 굶주림 | Пустой голод | |
| Living Bloom | Lebende Blüte | Flor viva | Floraison vivante | Levande blomning | 活体之花 | 살아있는 꽃 | Живое цветение | |
| No Wasted Margin | Kein Spielraum verschenkt | Sin margen desperdiciado | Aucune marge perdue | Ingen marginal till spillo | 物尽其用 | 남김없이 | Ни капли зря | |
| On the House! | Geht aufs Haus! | ¡Invita la casa! | C'est la maison qui offre ! | Huset bjuder! | 本店请客！ | 서비스입니다! | За счёт заведения! | |
| Overgrowth | Wucherung | Proliferación | Prolifération | Igenväxning | 疯长 | 과성장 | Разрастание | |
| Plan ahead | Vorausplanen | Planificar con antelación | Prévoir | Planera i förväg | 未雨绸缪 | 미리 계획 | На шаг вперёд | |
| Reactive Plating | Reaktive Panzerung | Blindaje reactivo | Blindage réactif | Reaktivt pansar | 反应装甲 | 반응 장갑 | Реактивная броня | |
| Rootfeeder | Wurzelzehrer | Devorarraíces | Mange-racines | Rotätare | 吸根者 | 뿌리 포식자 | Корнеед | |
| Shield Wall | Schildwall | Muro de escudos | Mur de boucliers | Sköldborg | 盾墙 | 방패벽 | Стена щитов | |
| Spreading Rot | Ausbreitende Fäule | Pudrición rampante | Pourriture rampante | Spridande röta | 蔓延腐烂 | 번지는 부패 | Ползучая гниль | |
| Standing Record | Gültiges Protokoll | Acta vigente | Registre en vigueur | Gällande protokoll | 在案记录 | 현행 기록 | Действующий протокол | |
| Strength in Numbers | Gemeinsam stark | La unión hace la fuerza | L'union fait la force | Styrka i enighet | 人多力量大 | 뭉치면 산다 | В единстве сила | Each language's proverb |
| Symbiotic Anchor | Symbiotischer Anker | Ancla simbiótica | Ancre symbiotique | Symbiotiskt ankare | 共生锚 | 공생 닻 | Симбиотический якорь | |
| Time Tithe | Zeitzehnt | Diezmo del tiempo | Dîme du temps | Tidstiondel | 时间什一税 | 시간의 십일조 | Десятина времени | |
| Undertow | Sog | Resaca | Ressac | Underström | 暗流 | 역류 | Подводное течение | |
| Weft and Warp | Schuss und Kette | Trama y urdimbre | Trame et chaîne | Inslag och varp | 经纬 | 씨실과 날실 | Уток и основа | |
| Wretched Conscript | Elender Rekrut | Recluta miserable | Conscrit misérable | Eländig värnpliktig | 可怜的新兵 | 비참한 징집병 | Жалкий рекрут | |

## Items

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Briar Staff | Dornenstab | Bastón de zarza | Bâton de ronces | Törnstav | 荆棘法杖 | 가시나무 지팡이 | Посох из шиповника | |
| Hueless Slippers | Farblose Pantoffeln | Pantuflas descoloridas | Chaussons délavés | Färglösa tofflor | 褪色拖鞋 | 빛바랜 슬리퍼 | Бесцветные туфли | Coinage on *hue* |
| Pew Shield | Kirchenbankschild | Escudo-banco | Bouclier-banc | Kyrkbänkssköld | 长椅盾 | 장의자 방패 | Щит-скамья | A church pew |
| Scaled Greaves | Schuppenbeinschienen | Grebas de escamas | Jambières d'écailles | Fjällbenskenor | 鳞甲护胫 | 비늘 경갑 | Чешуйчатые поножи | |
| Seed Lantern | Samenlaterne | Linterna de semillas | Lanterne à graines | Frölykta | 种子灯笼 | 씨앗 등불 | Фонарь с семенами | |
| Shard Pike | Splitterpike | Pica de esquirlas | Pique d'éclats | Skärvpik | 碎片长枪 | 파편 창 | Пика из осколков | |

## Relics

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Ceded Ground | Abgetretener Boden | Terreno cedido | Terrain cédé | Avträdd mark | 让出之地 | 내어준 땅 | Уступленная земля | |
| Flintbrace | Feuersteinspange | Brazal de pedernal | Brassard de silex | Flintspänne | 燧石护腕 | 부싯돌 팔찌 | Кремнёвый наруч | |
| Kiln Brand | Brennofenklinge | Hoja del horno | Lame de four | Ugnsklinga | 窑火之剑 | 가마불 검 | Печной меч | *Brand*: a sword |
| Laden Coffer | Volle Truhe | Cofre repleto | Coffre garni | Fylld kista | 满载宝箱 | 가득 찬 금고 | Полный сундук | |
| Lantern of the Standing Ward | Laterne der stehenden Wacht | Linterna de la guardia firme | Lanterne de la garde fixe | Den stående vaktens lykta | 驻守之灯 | 상주 경비의 등불 | Фонарь неусыпной стражи | |
| Mercy Stitch | Gnadenstich | Puntada de piedad | Point de miséricorde | Barmhärtighetsstygn | 慈悲针脚 | 자비의 바늘땀 | Стежок милосердия | |
| Prism of Small Favors | Prisma der kleinen Gefälligkeiten | Prisma de pequeños favores | Prisme des petites faveurs | Småtjänsternas prisma | 小恩棱镜 | 작은 호의의 프리즘 | Призма малых милостей | |
| Quorum Bell | Quorumglocke | Campana del quórum | Cloche du quorum | Kvorumklocka | 法定之钟 | 정족수 종 | Колокол кворума | |
| Remnant-Fed Edge | Restgenährte Klinge | Filo alimentado de restos | Tranchant nourri de restes | Restnärd egg | 噬残之刃 | 잔반 먹은 칼날 | Клинок на объедках | |
| Signatory's Seal | Siegel des Unterzeichners | Sello del signatario | Sceau du signataire | Undertecknarens insegel | 签署人印章 | 서명인의 인장 | Печать подписанта | |
| Sunderplate Nail | Plattenspalter-Nagel | Clavo rompeplacas | Clou fend-plaque | Plåtklyvarspik | 裂甲钉 | 갑옷 쪼개는 못 | Гвоздь-латолом | |
| The Answering Boss | Der antwortende Schildbuckel | La bloca que responde | L'umbo qui répond | Den svarande sköldbucklan | 回应之盾心 | 응답하는 방패 돌기 | Отвечающий умбон | *Boss*: a shield's centre boss |
| The Closed Wound | Die geschlossene Wunde | La herida cerrada | La plaie refermée | Det slutna såret | 愈合之伤 | 아문 상처 | Закрытая рана | |
| The Even Tread | Der gleichmäßige Schritt | El paso firme | Le pas régulier | Det jämna steget | 稳步 | 고른 발걸음 | Ровный шаг | |
| The Frayed Hour | Die ausgefranste Stunde | La hora deshilachada | L'heure effilochée | Den fransade timmen | 磨损之时 | 해진 시간 | Истрёпанный час | |
| The Long Furrow | Die lange Furche | El largo surco | Le long sillon | Den långa fåran | 长垄 | 긴 고랑 | Долгая борозда | |
| The Long Second | Die lange Sekunde | El largo segundo | La longue seconde | Den långa sekunden | 漫长一秒 | 긴 1초 | Долгая секунда | |
| The Ossuary Ledger | Hauptbuch des Beinhauses | Libro mayor del osario | Grand livre de l'ossuaire | Benhusets liggare | 骨堂账簿 | 납골당 장부 | Гроссбух оссуария | Keeps the *Ledger* word of Iron Ledger |
| The Quiet Mass | Die stille Masse | La masa silenciosa | La masse silencieuse | Den tysta massan | 静默之躯 | 고요한 덩어리 | Тихая масса | *Mass*: body weight |
| The Sealed Docket | Die versiegelte Akte | El expediente sellado | Le dossier scellé | Den förseglade akten | 密封案卷 | 봉인된 사건 기록 | Запечатанное дело | |
| The Solvent Mark | Das solvente Mal | La marca solvente | La marque solvante | Det solventa märket | 清偿印记 | 청산의 표식 | Знак погашения | Pun on financial and chemical *solvent* |
| The Unguarded Glass | Das ungeschützte Glas | El cristal desprotegido | Le verre sans garde | Det obevakade glaset | 无防之镜 | 무방비한 유리 | Неохраняемое стекло | |
| Threefold Bite | Dreifacher Biss | Mordisco triple | Morsure triple | Trefaldigt bett | 三重噬咬 | 세 겹 물기 | Тройной укус | |
| Understudy's Coat | Mantel der Zweitbesetzung | Abrigo del suplente | Manteau de la doublure | Inhopparens rock | 替角外套 | 대역의 외투 | Плащ дублёра | |

## Reagents

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Absolving Tablet | Lossprechungstafel | Tablilla de absolución | Tablette d'absolution | Absolutionstavla | 赦罪石板 | 사면의 석판 | Скрижаль отпущения | |
| Chaotic Blessing | Chaotischer Segen | Bendición caótica | Bénédiction chaotique | Kaotisk välsignelse | 混沌祝福 | 혼돈의 축복 | Хаотичное благословение | |
| Fractured Idol | Zerbrochenes Idol | Ídolo fracturado | Idole fracturée | Spräckt idol | 破碎神像 | 깨진 우상 | Расколотый идол | |
| Lesser Barrier Brew | Schwacher Barrierentrank | Brebaje menor de barrera | Breuvage mineur de barrière | Mindre barriärbrygd | 次级屏障药剂 | 하급 보호막 물약 | Малое зелье барьера | |
| Lesser Purging Brew | Schwacher Läuterungstrank | Brebaje menor de purga | Breuvage mineur de purge | Mindre reningsbrygd | 次级净化药剂 | 하급 정화 물약 | Малое очищающее зелье | |
| Lesser Restorative Brew | Schwacher Heiltrank | Brebaje menor reconstituyente | Breuvage mineur reconstituant | Mindre läkebrygd | 次级恢复药剂 | 하급 회복 물약 | Малое восстанавливающее зелье | |
| Lesser Tincture | Schwache Tinktur | Tintura menor | Teinture mineure | Mindre tinktur | 次级酊剂 | 하급 팅크 | Малая настойка | |
| Mending Icon | Heilende Ikone | Icono sanador | Icône de guérison | Läkande ikon | 治愈圣像 | 치유의 성상 | Исцеляющая икона | |
| Pilgrim's Waystone | Wegstein des Pilgers | Piedra miliar del peregrino | Borne du pèlerin | Pilgrimens milstolpe | 朝圣者路石 | 순례자의 이정표 | Путевой камень паломника | |
| Rewinding Cog | Rückdrehendes Zahnrad | Engranaje de retroceso | Rouage rembobineur | Återspolande kugghjul | 倒转齿轮 | 되감기 톱니 | Обратная шестерня | |
| Second Wind Chime | Windspiel der zweiten Luft | Carillón del segundo aire | Carillon du second souffle | Vindspel för andra andningen | 重振风铃 | 재기의 풍경 | Колокольчик второго дыхания | Each language's *second wind* idiom, kept with the wind chime |
| Sigil of {attribute} | {Attribut}-Sigille | Sigilo de {atributo} | Sigille de {attribut} | {Attribut}sigill | {属性}符印 | {attribute}의 인장 | Сигил: {характеристика} | One per attribute, from the Attributes table; German adds the linking *s* where needed (*Angriffssigille*) |
| Thief's Regret | Reue des Diebes | Remordimiento del ladrón | Remords du voleur | Tjuvens ånger | 盗贼之悔 | 도적의 후회 | Раскаяние вора | |
| Unbinding Shard | Lösender Splitter | Esquirla liberadora | Éclat déliant | Lösgörande skärva | 解缚碎片 | 해방의 파편 | Освобождающий осколок | |
