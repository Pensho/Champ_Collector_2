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
| Health | Leben | Vida | Vie | Hälsa | 生命 |  |  | *max Health*: maximales Leben, vida máxima, vie maximale, maximal hälsa |
| Attack | Angriff | Ataque | Attaque | Attack | 攻击 |  |  | |
| Defence | Verteidigung | Defensa | Défense | Försvar | 防御 |  |  | |
| Speed | Tempo | Velocidad | Vitesse | Snabbhet | 速度 |  |  | |
| Accuracy | Genauigkeit | Puntería | Précision | Träffsäkerhet | 命中 |  |  | |
| Resistance | Widerstand | Resistencia | Résistance | Motståndskraft | 抗性 |  |  | The body's power to shrug off debuffs, not an act of resisting |
| Mysticism | Mystik | Mística | Mysticisme | Mystik | 秘法 |  |  | Must stay distinct from Knowledge |
| Knowledge | Wissen | Saber | Savoir | Kunskap | 学识 |  |  | Must stay distinct from Mysticism |
| Critical Chance | Kritische Trefferchance | Probabilidad de crítico | Chance de critique | Kritisk chans | 暴击率 |  |  | Short form on the inspect grid: Krit. Trefferchance, Prob. de crítico, Chance de crit. |
| Critical Damage | Kritischer Schaden | Daño crítico | Dégâts critiques | Kritisk skada | 暴击伤害 |  |  | |
| critical (hit) | kritischer Treffer | golpe crítico | coup critique | kritisk träff | 暴击 |  |  | |
| primary attributes | Primärattribute | atributos principales | attributs principaux | primära attribut | 主属性 |  |  | |

### Mechanics

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| buff | Buff | mejora | bonus | buff | 增益 |  |  | |
| debuff | Debuff | penalización | malus | debuff | 减益 |  |  | |
| stack | Stapel | acumulación | cumul | stack | 层 |  |  | A counted layer of a status or kit resource |
| charge | Ladung | carga | charge | charge | 充能 |  |  | A counted unit of a kit resource (Calibration, Gilded Deck); avoid electrical senses |
| skill | Fertigkeit | habilidad | compétence | förmåga | 技能 |  |  | |
| basic skill | Grundfertigkeit | habilidad básica | compétence de base | grundförmåga | 基础技能 |  |  | |
| cooldown | Abklingzeit | tiempo de reutilización | temps de recharge | väntetid | 冷却 |  |  | Turns until a skill can be used again, a wait, not cooling. Short form: AZ, Reut., Rech., Vänt., 冷却 |
| turn | Zug | turno | tour | tur | 回合 |  |  | Swedish *tur* also means luck; see Luck |
| turn bar | Zugleiste | barra de turnos | barre de tour | turmätare | 行动条 |  |  | |
| zone | Zone | zona | zone | zon | 区域 |  |  | |
| Echo | Echo | Eco | Écho | Eko | 回响 |  |  | |
| passive | Passiv | pasiva | passif | passiv | 被动 |  |  | |
| champion | Champion | campeón | champion | kämpe | 英雄 |  |  | |
| relic | Relikt | reliquia | relique | relik | 遗物 |  |  | |
| reagent | Reagenz | reactivo | réactif | reagens | 道具 |  |  | |
| graft | Pfropfung | injerto | greffe | ympning | 嫁接 |  |  | |
| nature | Wesen | temperamento | tempérament | läggning | 天性 |  |  | |
| level | Stufe | nivel | niveau | nivå | 等级 |  |  | |
| experience | Erfahrung | experiencia | expérience | erfarenhet | 经验 |  |  | |
| difficulty | Schwierigkeit | dificultad | difficulté | svårighetsgrad | 难度 |  |  | |
| roster | Kader | plantilla | effectif | trupp | 名册 |  |  | The champions a player owns |
| rank | Rang | rango | rang | rang | 阶 |  |  | |
| stance | Haltung | postura | posture | hållning | 丝线 |  |  | The Herald of the Loom's held thread |
| Release | Freilassen | Liberar | Libérer | Släpp | 遣散 |  |  | Giving up a champion for currency |
| Ascend | Aufsteigen | Ascender | Élever | Upphöj | 升华 |  |  | Spending a champion on another's bonus |
| Engage | Angehen | Afrontar | Engager | Engagera | 进发 |  |  | Entering a map node; not every node is a fight, so avoid *attack* |
| Prepare | Vorbereitung | Preparación | Préparation | Förberedelse | 备战 |  |  | A pre-fight choice bought with supplies; a noun, paired with Bait |
| Bait | Köder | Cebo | Appât | Bete | 诱饵 |  |  | A pre-fight choice bought with supplies; a noun, paired with Prepare |

### Rarities

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Common | Gewöhnlich | Común | Commun | Vanlig | 普通 |  |  |
| Uncommon | Ungewöhnlich | Poco común | Peu commun | Ovanlig | 优秀 |  |  |
| Rare | Selten | Raro | Rare | Sällsynt | 稀有 |  |  |
| Epic | Episch | Épico | Épique | Episk | 史诗 |  |  |
| Legendary | Legendär | Legendario | Légendaire | Legendarisk | 传说 |  |  |

### Equipment slots

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Weapon | Waffe | Arma | Arme | Vapen | 武器 |  |  |
| Off-Hand | Nebenhand | Mano secundaria | Main secondaire | Sköldhand | 副手 |  |  |
| Boots | Stiefel | Botas | Bottes | Stövlar | 靴子 |  |  |
| Primary (relic slot) | Primär | Primario | Primaire | Primär | 主位 |  |  |
| Secondary (relic slot) | Sekundär | Secundario | Secondaire | Sekundär | 次位 |  |  |
| Tertiary (relic slot) | Tertiär | Terciario | Tertiaire | Tertiär | 三位 |  |  |

### Currencies

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Silver | Silber | Plata | Argent | Silver | 银币 |  |  | |
| Supplies | Vorräte | Suministros | Provisions | Förnödenheter | 补给 |  |  | |
| Tallies | Kerben | Muescas | Encoches | Skåror | 刻痕 |  |  | Tally marks cut into wood |
| Fortune's Favor | Gunst Fortunas | Favor de la Fortuna | Faveur de la Fortune | Fortunas gunst | 命运眷顾 |  |  | |
| Bone | Knochen | Hueso | Os | Ben | 骨 |  |  | Fortune's Favor tier |
| Brass | Messing | Latón | Laiton | Mässing | 黄铜 |  |  | Fortune's Favor tier |
| Parchment | Pergament | Pergamino | Parchemin | Pergament | 羊皮纸 |  |  | Fortune's Favor tier |

### Threads

The Herald of the Loom's thread colours; Spanish and French agree with *hilo* and *fil*.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Silver | Silber | Plateado | Argenté | Silver | 银 |  |  |
| Golden | Gold | Dorado | Doré | Guld | 金 |  |  |
| Black | Schwarz | Negro | Noir | Svart | 黑 |  |  |

## Natures

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Arcane | Arkan | Arcano | Arcanique | Arkan | 奥术 |  |  |
| Calculating | Berechnend | Calculador | Calculateur | Beräknande | 精算 |  |  |
| Conjurer | Beschwörer | Conjurador | Invocateur | Besvärjare | 召唤 |  |  |
| Dexterous | Geschickt | Diestro | Adroit | Smidig | 灵巧 |  |  |
| Fierce | Wild | Feroz | Féroce | Vild | 凶猛 |  |  |
| Gluttonous | Gefräßig | Glotón | Glouton | Glupsk | 贪食 |  |  |
| Learned | Gelehrt | Erudito | Érudit | Lärd | 博学 |  |  |
| Marksman | Scharfschütze | Tirador | Tireur d'élite | Skarpskytt | 神射 |  |  |
| Reckless | Rücksichtslos | Temerario | Téméraire | Dumdristig | 鲁莽 |  |  |
| Resilient | Widerstandsfähig | Resiliente | Résilient | Motståndskraftig | 坚韧 |  |  |
| Sturdy | Robust | Robusto | Robuste | Robust | 强健 |  |  |

## Places and screens

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Reclaimed City | Zurückeroberte Stadt | Ciudad Reconquistada | Cité reconquise | Den återtagna staden | 野化之城 |  |  | Reclaimed by nature and by scavengers |
| Iron Ledger | Eisernes Hauptbuch | Libro Mayor de Hierro | Grand Livre de fer | Järnbandet | 铁账簿 |  |  | *Ledger* is an account book; Swedish names the bound volume |
| Clockwork Spire | Uhrwerkturm | Torre de Relojería | Flèche d'horlogerie | Urverksspiran | 发条尖塔 |  |  | |
| Pirate Coves | Piratenbuchten | Calas Piratas | Criques des pirates | Piratvikarna | 海盗湾 |  |  | |
| Jungle | Dschungel | Jungla | Jungle | Djungel | 丛林 |  |  | |
| Magic Ruins | Magische Ruinen | Ruinas mágicas | Ruines magiques | Magiska ruiner | 魔法遗迹 |  |  | |
| Town | Stadt | Ciudad | Ville | Stad | 城镇 |  |  | |
| Adventurers Guild | Abenteurergilde | Gremio de Aventureros | Guilde des aventuriers | Äventyrargillet | 冒险者公会 |  |  | |
| Recruitment | Rekrutierung | Reclutamiento | Recrutement | Rekrytering | 招募 |  |  | |
| Hollow Ledger | Hohles Hauptbuch | Libro Mayor Hueco | Grand Livre creux | Ihåliga bandet | 空洞账簿 |  |  | Keeps the *Ledger* word of Iron Ledger |
| Pity | Garantie | Garantía | Garantie | Garanti | 保底 |  |  | The guaranteed-drop counter |
| Tally Board | Kerbtafel | Tablón de muescas | Tableau des encoches | Skårtavlan | 刻痕榜 |  |  | |
| Quest Board | Auftragsbrett | Tablón de misiones | Tableau des quêtes | Uppdragstavlan | 任务板 |  |  | |
| Armory | Waffenkammer | Armería | Armurerie | Vapenförråd | 军械库 |  |  | |
| Shop | Laden | Tienda | Boutique | Butik | 商店 |  |  | |
| Caravan | Karawane | Caravana | Caravane | Karavan | 商队 |  |  | |
| Rest Stop | Rastplatz | Lugar de descanso | Halte | Viloplats | 休憩地 |  |  | A place to recover, not a short break |
| Gamble | Glücksspiel | Apuesta | Pari | Chansning | 赌局 |  |  | |
| Gauntlet | Feuerprobe | Prueba de fuego | Épreuve du feu | Eldprov | 试炼 |  |  | Up to 3 fights in a row with no healing between; name the ordeal, not the running-the-gauntlet punishment |
| Boss | Boss | Jefe | Boss | Boss | 首领 |  |  | |
| Mini-boss | Zwischenboss | Minijefe | Mini-boss | Miniboss | 精英 |  |  | |
| Haul | Beute | Botín | Butin | Byte | 战利品 |  |  | |
| Overworld | Weltkarte | Mapa del mundo | Carte du monde | Världskarta | 世界地图 |  |  | |
| Tutorial | Tutorial | Tutorial | Tutoriel | Handledning | 教程 |  |  | |

### Danger markers

Same form rule as statuses.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Ambush | Hinterhalt | Emboscada | Embuscade | Överrumplad | 伏击 |  |  |
| Hardened | Abhärtung | Endurecimiento | Endurcissement | Härdad | 硬化 |  |  |
| Harried | Bedrängnis | Acoso | Harcèlement | Ansatt | 袭扰 |  |  |
| Watched | Beobachtung | Vigilancia | Surveillance | Bevakad | 监视 |  |  |

## Statuses

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Aegis | Ägis | Égida | Égide | Egid | 神盾 |  |  | |
| Anchor | Anker | Ancla | Ancre | Ankare | 锚定 |  |  | |
| Attune | Einstimmung | Sintonía | Harmonisation | Avstämning | 调谐 |  |  | |
| Barrier | Barriere | Barrera | Barrière | Barriär | 屏障 |  |  | |
| Battle Orders | Schlachtbefehle | Órdenes de batalla | Ordres de bataille | Stridsorder | 战令 |  |  | |
| Bleed | Blutung | Sangrado | Saignement | Blödning | 流血 |  |  | |
| Blight | Fäule | Tizón | Flétrissure | Förtvining | 枯萎 |  |  | |
| Blind | Blendung | Ceguera | Aveuglement | Bländning | 致盲 |  |  | |
| Borrowed Time | Geborgte Zeit | Tiempo prestado | Sursis | Lånad tid | 借时 |  |  | |
| Burning | Brand | Quemadura | Brûlure | Brinner | 灼烧 |  |  | Also for the keyword *Burn*; Swedish *brand* is a fire, not the state of burning |
| Catalyst | Katalysator | Catalizador | Catalyseur | Katalysator | 催化 |  |  | |
| Clarity | Klarheit | Claridad | Clarté | Klarhet | 清明 |  |  | |
| Confound | Verwirrung | Confusión | Confusion | Förvirring | 混淆 |  |  | |
| Consigned | Verpfändung | Consignación | Consignation | Överlämnad | 托付 |  |  | |
| Cracked Facet | Gesprungene Facette | Faceta agrietada | Facette fêlée | Sprucken fasett | 裂面 |  |  | |
| Daunting Strength | Einschüchternde Kraft | Fuerza intimidante | Force intimidante | Skräckinjagande styrka | 威慑之力 |  |  | |
| Dead Weight | Ballast | Peso muerto | Poids mort | Dödvikt | 累赘 |  |  | |
| Deathward | Todesbann | Guarda de muerte | Garde-mort | Dödsvärn | 护命 |  |  | |
| Empower | Stärkung | Potenciación | Puissance | Kraft | 增强 |  |  | |
| Enfeeble | Schwächung | Debilitación | Affaiblissement | Kraftlöshet | 虚弱 |  |  | |
| Exert | Überanstrengung | Sobreesfuerzo | Surmenage | Överansträngning | 透支 |  |  | |
| Expose Weakness | Offengelegte Schwäche | Debilidad expuesta | Faiblesse exposée | Blottad svaghet | 破绽 |  |  | |
| Exposed Facet | Freiliegende Facette | Faceta expuesta | Facette exposée | Blottad fasett | 暴露面 |  |  | |
| Fatigue | Erschöpfung | Fatiga | Fatigue | Utmattning | 疲劳 |  |  | |
| Fortify | Befestigung | Fortificación | Fortification | Befästning | 坚固 |  |  | |
| Frenzy | Raserei | Frenesí | Frénésie | Raseri | 狂乱 |  |  | |
| Haste | Eile | Celeridad | Hâte | Brådska | 急速 |  |  | |
| Hemorrhage | Blutsturz | Hemorragia | Hémorragie | Blodstörtning | 大出血 |  |  | |
| Hexed | Verhexung | Maleficio | Maléfice | Förhäxning | 诅咒 |  |  | |
| Insight | Einsicht | Perspicacia | Perspicacité | Insikt | 洞察 |  |  | |
| Keen Edge | Scharfe Klinge | Filo agudo | Fil acéré | Vass egg | 锋锐 |  |  | |
| Lethal Precision | Tödliche Präzision | Precisión letal | Frappe chirurgicale | Dödlig precision | 致命精准 |  |  | French avoids *Précision* (Accuracy) |
| Luck | Glück | Suerte | Veine | Lycka | 幸运 |  |  | French avoids *chance*, Swedish avoids *tur* (turn) |
| Mana Burn | Manabrand | Quemadura de maná | Brûlure de mana | Manabränna | 法力燃烧 |  |  | |
| Mirror Coat | Spiegelmantel | Manto espejo | Manteau miroir | Spegelmantel | 镜甲 |  |  | |
| Momentum | Schwung | Impulso | Élan | Momentum | 冲势 |  |  | |
| Opportunist | Opportunismus | Oportunismo | Opportunisme | Opportunism | 投机 |  |  | |
| Overflow | Überlauf | Desbordamiento | Débordement | Överflöde | 溢流 |  |  | |
| Phalanx Guard | Phalanxwehr | Guardia de falange | Garde de phalange | Falangvakt | 方阵守护 |  |  | |
| Plague | Seuche | Peste | Peste | Pest | 瘟疫 |  |  | |
| Premonition | Vorahnung | Premonición | Prémonition | Föraning | 预兆 |  |  | |
| Refracted | Brechung | Refracción | Réfraction | Brytning | 折射 |  |  | |
| Regeneration | Regeneration | Regeneración | Régénération | Regenerering | 再生 |  |  | |
| Rehearsed | Probe | Ensayo | Répétition | Repetition | 排练 |  |  | A theatre rehearsal |
| Resonance | Resonanz | Resonancia | Résonance | Resonans | 共鸣 |  |  | |
| Rush | Ansturm | Arrebato | Ruée | Rusning | 亢奋 |  |  | |
| Sanction | Sanktion | Sanción | Sanction | Sanktion | 制裁 |  |  | |
| Sanguine Pact | Blutpakt | Pacto sanguíneo | Pacte sanguin | Blodspakt | 血契 |  |  | |
| Sea Legs | Seefestigkeit | Pie marinero | Pied marin | Sjöben | 稳如船老大 |  |  | Each language's own idiom |
| Sequence Lock | Sequenzsperre | Bloqueo de secuencia | Verrou de séquence | Sekvenslås | 序列锁 |  |  | |
| Severance | Abtrennung | Escisión | Rupture | Avskiljning | 断绝 |  |  | |
| Signed Writ | Unterzeichneter Erlass | Orden firmada | Ordonnance signée | Undertecknad skrivelse | 签署令状 |  |  | |
| Slipstream | Windschatten | Rebufo | Aspiration | Kölvatten | 尾流 |  |  | |
| Slow | Verlangsamung | Ralentización | Ralentissement | Långsamhet | 减速 |  |  | |
| Spotlight | Rampenlicht | Foco | Projecteur | Rampljus | 聚光 |  |  | |
| Spotted | Markierung | Marca | Repérage | Markering | 锁定 |  |  | |
| Steadfast | Standhaftigkeit | Firmeza | Fermeté | Ståndaktighet | 坚定 |  |  | |
| Stun | Betäubung | Aturdimiento | Étourdissement | Bedövning | 眩晕 |  |  | |
| Suppress | Unterdrückung | Supresión | Étouffement | Undertryckning | 压制 |  |  | |
| Temporal Leak | Zeitleck | Fuga temporal | Fuite temporelle | Tidsläcka | 时间泄漏 |  |  | |
| True Aim | Zielsicherheit | Ojo certero | Visée parfaite | Säkert sikte | 准星 |  |  | Spanish avoids *Puntería* (Accuracy) |
| Unravel | Auflösung | Deshilado | Effilochage | Upplösning | 瓦解 |  |  | |
| Vigor | Vitalität | Vigor | Vigueur | Livskraft | 活力 |  |  | |
| Volatile Mixture | Flüchtige Mischung | Mezcla volátil | Mélange volatil | Flyktig blandning | 挥发混剂 |  |  | |
| Wanderlust | Fernweh | Ansia viajera | Bougeotte | Reslust | 漫游癖 |  |  | |
| Warped | Verzerrung | Distorsión | Distorsion | Förvrängning | 扭曲 |  |  | |

## Kit resources

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Steel | Stahl | Acero | Acier | Stål | 钢 |  |  | Tidal Corsair stack; its slot tooltips (*Steel Stack*, *Sea Stack*, *Empty Stack*) join the resource and *stack* |
| Sea | See | Mar | Mer | Hav | 海 |  |  | Tidal Corsair stack |
| The Gilded Deck | Vergoldetes Deck | Cubierta dorada | Pont doré | Förgyllda däcket | 镀金甲板 |  |  | A ship's deck |
| Calibration | Kalibrierung | Calibración | Calibrage | Kalibrering | 校准 |  |  | |
| Infraction | Verstoß | Infracción | Infraction | Överträdelse | 违规 |  |  | |
| Tension | Spannung | Tensión | Tension | Spänning | 张力 |  |  | |
| Instability | Instabilität | Inestabilidad | Instabilité | Instabilitet | 不稳 |  |  | |
| Vessel | Gefäß | Receptáculo | Réceptacle | Kärl | 容器 |  |  | |
| Scrap | Schrott | Chatarra | Ferraille | Skrot | 废料 |  |  | |
| Overgrowth | Wucherung | Proliferación | Prolifération | Igenväxning | 疯长 |  |  | |
| Hardened | Abhärtung | Endurecimiento | Endurcissement | Härdad | 硬化 |  |  | Same term as the danger marker |
| Wild Glyph | Wilde Glyphe | Glifo salvaje | Glyphe sauvage | Vild glyf | 狂野符文 |  |  | |

## Champions

| English | Gender | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|---|
| Alchemist | Female | Alchemistin | Alquimista | Alchimiste | Alkemist | 炼金术士 |  |  |
| Appraiser | Male | Gutachter | Tasador | Commissaire-priseur | Värderingsman | 鉴定师 |  |  |
| Architect | Female | Architektin | Arquitecta | Architecte | Arkitekt | 建筑师 |  |  |
| Bar Brawler | Male | Kneipenschläger | Camorrista de taberna | Bagarreur de comptoir | Krogbråkare | 酒馆斗士 |  |  |
| Bloodmage | Male | Blutmagier | Mago de sangre | Mage de sang | Blodmagiker | 血法师 |  |  |
| Chronophage | Male | Chronophage | Cronófago | Chronophage | Kronofag | 噬时者 |  |  |
| Cultist | Male | Kultist | Cultista | Cultiste | Kultist | 邪教徒 |  |  |
| Diviner | Female | Wahrsagerin | Adivina | Devineresse | Sierska | 占卜师 |  |  |
| Emissary | Male | Gesandter | Emisario | Émissaire | Sändebud | 使者 |  |  |
| Herald of the Loom | Male | Herold des Webstuhls | Heraldo del telar | Héraut du métier à tisser | Vävstolens härold | 织机传令者 |  |  |
| Hunter | Male | Jäger | Cazador | Chasseur | Jägare | 猎人 |  |  |
| Jester | Female | Närrin | Bufona | Bouffonne | Narr | 弄臣 |  |  |
| Knight | Male | Ritter | Caballero | Chevalier | Riddare | 骑士 |  |  |
| Plague Doctor | Female | Pestärztin | Médica de la peste | Médecin de peste | Pestdoktor | 瘟疫医生 |  |  |
| Sorcerer | Male | Zauberer | Hechicero | Sorcier | Trollkarl | 术士 |  |  |
| Symbiote | Male | Symbiont | Simbionte | Symbiote | Symbiont | 共生体 |  |  |
| Tactician | Female | Taktikerin | Estratega | Tacticienne | Taktiker | 战术家 |  |  |
| Thief | Female | Diebin | Ladrona | Voleuse | Tjuv | 盗贼 |  |  |
| Tidal Corsair | Female | Gezeitenkorsarin | Corsaria de las mareas | Corsaire des marées | Tidvattenskorsar | 潮汐私掠者 |  |  |
| Warlord | Male | Kriegsherr | Señor de la guerra | Seigneur de guerre | Krigsherre | 军阀 |  |  |

## Opponents

Personal names (*Bor*, *Ulfrac*, *Vael*, *Vesper*) stay unchanged.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Almsbearer | Almosenträger | Portador de limosnas | Porteur d'aumônes | Allmosebärare | 施舍者 |  |  | |
| Bor Bulwark | Bor-Bollwerk | Baluarte Bor | Rempart Bor | Bor-bålverket | 博尔壁垒 |  |  | |
| Hold the Line | Die Linie halten | Mantener la línea | Tenir la ligne | Håll ställningarna | 坚守阵线 |  |  | Same as the skill |
| Hue-Eater | Farbfresser | Devoracolores | Mange-teintes | Färgätaren | 噬色者 |  |  | Coinage on *hue* |
| Lotling | Lotling | Lotling | Lotling | Lotling | Lotling |  |  | Kept as a name |
| Militia | Miliz | Milicia | Milice | Milis | 民兵 |  |  | |
| Molten Glass Hound | Schmelzglashund | Sabueso de vidrio fundido | Molosse de verre fondu | Smältglashund | 熔玻猎犬 |  |  | |
| Ossuary Keeper | Beinhauswächter | Guardián del osario | Gardien de l'ossuaire | Benhusväktare | 骨堂守卫 |  |  | |
| Ridge Marksman | Kammschütze | Tirador de la cresta | Tireur des crêtes | Åsskytt | 山脊射手 |  |  | |
| Rubble Breaker | Schuttbrecher | Rompescombros | Brise-gravats | Rasbrytare | 碎石者 |  |  | |
| Salvage Baron | Bergungsbaron | Barón de la chatarra | Baron de la récupération | Bärgningsbaron | 拾荒男爵 |  |  | |
| Scavenger Skirmisher | Plündererplänkler | Escaramuzador carroñero | Tirailleur charognard | Plundrarskärmytslare | 拾荒游击兵 |  |  | |
| Spore Hound | Sporenhund | Sabueso de esporas | Molosse sporifère | Sporhund | 孢子猎犬 |  |  | |
| Sporeback Matron | Sporenrücken-Matrone | Matrona lomoespora | Matrone dos-de-spores | Sporryggsmatrona | 孢背母兽 |  |  | |
| Vinecutter | Rankenschneider | Cortalianas | Coupe-lianes | Rankskärare | 斩藤者 |  |  | |

## Skills

Status and resource names inside skill names follow their own tables.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Acrid Splash | Ätzender Spritzer | Salpicadura acre | Éclaboussure âcre | Frätande stänk | 酸液泼溅 |  |  | |
| Aimed Shot | Gezielter Schuss | Disparo certero | Tir ajusté | Riktat skott | 瞄准射击 |  |  | |
| Arc Lash | Lichtbogenhieb | Latigazo de arco | Fouet d'arc | Ljusbågsslag | 电弧鞭 |  |  | An electric arc |
| Bar Fight | Kneipenschlägerei | Pelea de taberna | Bagarre de comptoir | Krogslagsmål | 酒馆斗殴 |  |  | |
| Bash | Wuchthieb | Porrazo | Cogne | Smäll | 猛击 |  |  | |
| Blood Bolt | Blutgeschoss | Proyectil de sangre | Trait de sang | Blodspil | 血箭 |  |  | |
| Boarding Strike | Enterangriff | Golpe de abordaje | Frappe d'abordage | Äntringshugg | 接舷攻击 |  |  | |
| Brace for Impact | Aufprall abfangen | Prepararse para el impacto | Parer au choc | Stålsättning | 严阵以待 |  |  | |
| Breaching Charge | Durchbruchsansturm | Carga de brecha | Charge de percée | Genombrytningsstöt | 破阵冲锋 |  |  | |
| Break Guard | Deckungsbrecher | Rompeguardia | Brise-garde | Garderbrytare | 破防 |  |  | |
| Burning Bolas | Brennende Bolas | Boleadoras ardientes | Bolas enflammées | Brinnande bolas | 燃烧流星索 |  |  | |
| Cash In | Abkassieren | Hacer caja | Encaisser | Inkassera | 兑现 |  |  | Idiom: each language's word for collecting a payout |
| Cataclysm | Kataklysmus | Cataclismo | Cataclysme | Kataklysm | 浩劫 |  |  | |
| Catalyst Cloud | Katalysatorwolke | Nube catalizadora | Nuage catalyseur | Katalysatormoln | 催化云 |  |  | |
| Center Stage | Im Mittelpunkt | Centro del escenario | Sur le devant de la scène | Mitt på scenen | 万众瞩目 |  |  | |
| Chant | Gesang | Cántico | Psalmodie | Mässande | 吟诵 |  |  | |
| Cinder Sermon | Aschepredigt | Sermón de ceniza | Sermon de cendres | Askpredikan | 余烬布道 |  |  | |
| Cinder Spit | Glutspucke | Escupitajo de brasas | Crachat de braises | Glödspott | 余烬吐息 |  |  | |
| Citation | Vorladung | Citación | Contravention | Stämning | 传票 |  |  | A legal summons or ticket |
| Cornerstone | Grundstein | Piedra angular | Pierre angulaire | Hörnsten | 基石 |  |  | |
| Corsair's Reckoning | Abrechnung der Korsarin | Ajuste de cuentas de la corsaria | Règlement de comptes de la corsaire | Korsarens uppgörelse | 私掠者的清算 |  |  | The Tidal Corsair is female |
| Crush | Zermalmen | Aplastar | Écrasement | Krossa | 碾碎 |  |  | |
| Cut Purse | Beutelschneider | Cortabolsas | Coupe-bourse | Fickstöld | 扒窃 |  |  | Idiom: a pickpocket |
| Cut the Cloth | Zuschnitt | Cortar el paño | Tailler l'étoffe | Skära tyget | 量体裁衣 |  |  | Idiom from tailoring |
| Desecrated Blade | Entweihte Klinge | Hoja profanada | Lame profanée | Vanhelgat blad | 亵渎之刃 |  |  | |
| Devour Blessing | Segen verschlingen | Devorar bendición | Dévorer la bénédiction | Sluka välsignelse | 吞噬祝福 |  |  | |
| Disarm | Entwaffnen | Desarmar | Désarmement | Avväpna | 缴械 |  |  | |
| Dissolving Agent | Lösungsmittel | Agente disolvente | Agent dissolvant | Lösningsmedel | 溶解剂 |  |  | |
| Escapement Kick | Hemmungstritt | Patada de escape | Coup d'échappement | Gångverksspark | 擒纵踢 |  |  | A clock's escapement |
| Expose Fallacy | Trugschluss entlarven | Exponer la falacia | Démasquer le sophisme | Avslöja felslutet | 揭穿谬误 |  |  | |
| Fatal Flaw | Fatale Schwäche | Defecto fatal | Faille fatale | Dödlig brist | 致命缺陷 |  |  | A flaw as a shortcoming, not an error; a pun on the tragic flaw |
| Fateful Glimpse | Schicksalsblick | Vistazo fatídico | Regard fatidique | Ödesblick | 命运一瞥 |  |  | |
| Final Calculation | Letzte Berechnung | Cálculo final | Calcul final | Slutberäkning | 终极演算 |  |  | |
| Flank Cut | Flankenschnitt | Corte de flanco | Taille de flanc | Flankhugg | 侧翼斩 |  |  | |
| Flaw Analysis | Schwächenanalyse | Análisis de defectos | Analyse des failles | Bristanalys | 缺陷分析 |  |  | |
| Flicker Zone | Flimmerzone | Zona parpadeante | Zone vacillante | Flimmerzon | 闪烁区域 |  |  | |
| Foreclosure | Pfändung | Embargo | Forclusion | Utmätning | 查封 |  |  | |
| Full Appraisal | Vollständiges Gutachten | Tasación completa | Expertise complète | Fullständig värdering | 全面鉴定 |  |  | |
| Grafted Flesh | Gepfropftes Fleisch | Carne injertada | Chair greffée | Ympat kött | 嫁接血肉 |  |  | |
| Heap On | Draufpacken | Echar más leña | En rajouter | Ösa på | 变本加厉 |  |  | Idiom for piling more on |
| Hold the Line | Die Linie halten | Mantener la línea | Tenir la ligne | Håll ställningarna | 坚守阵线 |  |  | |
| Ill Omen | Böses Omen | Mal presagio | Mauvais présage | Ont omen | 凶兆 |  |  | |
| Inscribe | Einritzen | Inscribir | Graver | Inrista | 铭刻 |  |  | |
| Inscription Surge | Inschriftwoge | Oleada de inscripciones | Déferlante d'inscriptions | Inskriftsvåg | 铭文涌动 |  |  | |
| Lance Thrust | Lanzenstoß | Embestida de lanza | Coup de lance | Lansstöt | 长枪突刺 |  |  | |
| Lava Zone | Lavazone | Zona de lava | Zone de lave | Lavazon | 熔岩区域 |  |  | |
| Leech Light | Egellicht | Luz sanguijuela | Lumière sangsue | Igelljus | 吸光 |  |  | |
| Levied Sanction | Verhängte Sanktion | Sanción impuesta | Sanction infligée | Utdömd sanktion | 课以制裁 |  |  | |
| Liquid Courage | Angetrunkener Mut | Valor embotellado | Courage en bouteille | Flytande mod | 酒壮怂人胆 |  |  | Idiom: courage from drink |
| March Cadence | Marschtakt | Cadencia de marcha | Cadence de marche | Marschtakt | 行军节拍 |  |  | |
| Miasma | Miasma | Miasma | Miasme | Miasma | 瘴气 |  |  | |
| Outbreak | Ausbruch | Brote | Épidémie | Utbrott | 爆发 |  |  | |
| Pierce Weakness | Schwachstelle durchbohren | Perforar debilidad | Percer la faille | Genomborra svaghet | 洞穿弱点 |  |  | |
| Power Tide | Kraftflut | Marea de poder | Marée de puissance | Kraftflod | 力量之潮 |  |  | |
| Pratfall Sting | Slapstick-Stich | Aguijón de tropiezo | Piqûre de culbute | Snubbelstick | 摔跤一刺 |  |  | A comic fall |
| Prismatic Rain | Prismatischer Regen | Lluvia prismática | Pluie prismatique | Prismatiskt regn | 棱彩之雨 |  |  | |
| Pull the Thread | Am Faden ziehen | Tirar del hilo | Tirer le fil | Dra i tråden | 抽丝 |  |  | |
| Raise the Frame | Das Gerüst errichten | Alzar el armazón | Monter la charpente | Res stommen | 搭建框架 |  |  | |
| Rally the Crew | Die Mannschaft sammeln | Reunir a la tripulación | Rallier l'équipage | Samla besättningen | 鼓舞船员 |  |  | |
| Refutation | Widerlegung | Refutación | Réfutation | Vederläggning | 驳斥 |  |  | |
| Reliquary Ward | Reliquienschutz | Guarda del relicario | Garde du reliquaire | Relikvarieskydd | 圣匣庇护 |  |  | |
| Rending Charge | Reißender Ansturm | Carga desgarradora | Charge déchirante | Slitande anfall | 撕裂冲锋 |  |  | |
| Rite of Severance | Ritus der Abtrennung | Rito de escisión | Rite de rupture | Avskiljningsrit | 断绝仪式 |  |  | |
| Saltwater Shot | Salzwasserschuss | Disparo de agua salada | Tir d'eau salée | Saltvattenskott | 海水射击 |  |  | |
| Septic Lance | Septische Lanze | Lanza séptica | Lance septique | Septisk lans | 腐毒长枪 |  |  | |
| Sharp Rebuttal | Scharfe Erwiderung | Réplica mordaz | Riposte acérée | Skarp replik | 犀利反驳 |  |  | |
| Shield Slam | Schildschlag | Golpe de escudo | Coup de bouclier | Sköldslag | 盾击 |  |  | |
| Signal Strike | Signalschlag | Golpe de señal | Frappe signal | Signalslag | 信号打击 |  |  | |
| Size Up | Abschätzen | Tantear | Jauger | Bedöma | 打量 |  |  | |
| Sizing Cut | Maßschnitt | Corte a medida | Coupe sur mesure | Måttsnitt | 量身斩 |  |  | |
| Slab Toss | Plattenwurf | Lanzamiento de losa | Lancer de dalle | Plattkast | 掷石板 |  |  | |
| Spore Lash | Sporenpeitsche | Latigazo de esporas | Fouet de spores | Sporpiska | 孢子鞭 |  |  | |
| Sporeburst Mend | Sporenheilung | Cura de esporas | Soin sporulé | Sporläkning | 孢爆愈合 |  |  | |
| Spotting Shot | Markierschuss | Disparo de marca | Tir de repérage | Markeringsskott | 标记射击 |  |  | |
| Stab | Stich | Puñalada | Estoc | Stöt | 刺击 |  |  | |
| Symbiotic Overdrive | Symbiotische Überlastung | Sobrecarga simbiótica | Surrégime symbiotique | Symbiotisk överväxel | 共生超载 |  |  | |
| Temporal Sinkhole | Zeitschlund | Sumidero temporal | Gouffre temporel | Tidsslukhål | 时间陷坑 |  |  | |
| Thread Snap | Fadenriss | Rotura del hilo | Fil cassé | Trådbrott | 断丝 |  |  | |
| Tithe of Vitality | Zehnt der Lebenskraft | Diezmo de vitalidad | Dîme de vitalité | Livskraftens tiondel | 生命什一税 |  |  | |
| Transfusion | Transfusion | Transfusión | Transfusion | Transfusion | 输血 |  |  | |
| Unstable Rift | Instabiler Riss | Grieta inestable | Brèche instable | Instabil reva | 不稳裂隙 |  |  | |
| Vault Slam | Sprungschlag | Golpe en salto | Saut écrasant | Hoppslag | 跃击 |  |  | |
| Weight of Law | Gewicht des Gesetzes | Peso de la ley | Poids de la loi | Lagens tyngd | 法律之重 |  |  | |
| Wind the Mainspring | Die Zugfeder aufziehen | Dar cuerda al resorte | Remonter le ressort | Dra upp drivfjädern | 上紧发条 |  |  | |
| Woven Blessing | Gewobener Segen | Bendición tejida | Bénédiction tissée | Vävd välsignelse | 编织祝福 |  |  | |
| Writ of Seizure | Beschlagnahmebefehl | Orden de decomiso | Mandat de saisie | Beslagsorder | 扣押令 |  |  | |
| Zap | Funke | Chispazo | Décharge | Gnista | 电击 |  |  | |

## Passives

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Arcane Instability | Arkane Instabilität | Inestabilidad arcana | Instabilité arcanique | Arkan instabilitet | 奥术不稳 |  |  | |
| Between the Plates | Zwischen den Platten | Entre las placas | Entre les plaques | Mellan plåtarna | 甲缝之间 |  |  | |
| Bloodscent | Blutwitterung | Rastro de sangre | Flair du sang | Blodvittring | 嗅血 |  |  | |
| Calibration | Kalibrierung | Calibración | Calibrage | Kalibrering | 校准 |  |  | |
| Caravan Cadence | Karawanentakt | Cadencia de caravana | Cadence de caravane | Karavantakt | 商队节拍 |  |  | |
| Carrion Bloom | Aasblüte | Flor de carroña | Floraison charognarde | Asblomning | 腐尸之花 |  |  | |
| Chosen Vessel | Auserwähltes Gefäß | Receptáculo elegido | Réceptacle élu | Utvalt kärl | 天选容器 |  |  | |
| Comorbidity | Komorbidität | Comorbilidad | Comorbidité | Komorbiditet | 并发症 |  |  | |
| Contagion Bond | Ansteckungsband | Vínculo de contagio | Lien de contagion | Smittoband | 传染纽带 |  |  | |
| Couched Lance | Eingelegte Lanze | Lanza en ristre | Lance couchée | Fälld lans | 平举骑枪 |  |  | The historical term for a lance lowered to charge |
| Detritivore | Detritusfresser | Detritívoro | Détritivore | Detritivor | 食腐者 |  |  | |
| Double the fun! | Doppelter Spaß! | ¡Doble diversión! | Double plaisir ! | Dubbelt så kul! | 双倍快乐！ |  |  | |
| Field of Study | Fachgebiet | Campo de estudio | Domaine d'étude | Studieområde | 研究领域 |  |  | |
| Foresight | Voraussicht | Previsión | Prévoyance | Förutseende | 远见 |  |  | |
| Fresh Batch | Frische Charge | Hornada fresca | Fournée fraîche | Färsk sats | 新鲜出炉 |  |  | |
| Glamour | Blendwerk | Encanto | Charme | Bländverk | 魅惑 |  |  | |
| Glass Refraction | Glasbrechung | Refracción del cristal | Réfraction du verre | Glasbrytning | 玻璃折射 |  |  | |
| Graft | Pfropfung | Injerto | Greffe | Ympning | 嫁接 |  |  | |
| Gravitic Rot | Gravitationsfäule | Podredumbre gravítica | Pourriture gravitique | Gravitationsröta | 重力腐蚀 |  |  | |
| Hemoclarity | Hämoklarheit | Hemoclaridad | Hémoclarté | Hemoklarhet | 血明 |  |  | |
| Hollow Hunger | Hohler Hunger | Hambre hueca | Faim creuse | Ihålig hunger | 空虚饥饿 |  |  | |
| Living Bloom | Lebende Blüte | Flor viva | Floraison vivante | Levande blomning | 活体之花 |  |  | |
| No Wasted Margin | Kein Spielraum verschenkt | Sin margen desperdiciado | Aucune marge perdue | Ingen marginal till spillo | 物尽其用 |  |  | |
| On the House! | Geht aufs Haus! | ¡Invita la casa! | C'est la maison qui offre ! | Huset bjuder! | 本店请客！ |  |  | |
| Overgrowth | Wucherung | Proliferación | Prolifération | Igenväxning | 疯长 |  |  | |
| Plan ahead | Vorausplanen | Planificar con antelación | Prévoir | Planera i förväg | 未雨绸缪 |  |  | |
| Reactive Plating | Reaktive Panzerung | Blindaje reactivo | Blindage réactif | Reaktivt pansar | 反应装甲 |  |  | |
| Rootfeeder | Wurzelzehrer | Devorarraíces | Mange-racines | Rotätare | 吸根者 |  |  | |
| Shield Wall | Schildwall | Muro de escudos | Mur de boucliers | Sköldborg | 盾墙 |  |  | |
| Spreading Rot | Ausbreitende Fäule | Pudrición rampante | Pourriture rampante | Spridande röta | 蔓延腐烂 |  |  | |
| Standing Record | Gültiges Protokoll | Acta vigente | Registre en vigueur | Gällande protokoll | 在案记录 |  |  | |
| Strength in Numbers | Gemeinsam stark | La unión hace la fuerza | L'union fait la force | Styrka i enighet | 人多力量大 |  |  | Each language's proverb |
| Symbiotic Anchor | Symbiotischer Anker | Ancla simbiótica | Ancre symbiotique | Symbiotiskt ankare | 共生锚 |  |  | |
| Time Tithe | Zeitzehnt | Diezmo del tiempo | Dîme du temps | Tidstiondel | 时间什一税 |  |  | |
| Undertow | Sog | Resaca | Ressac | Underström | 暗流 |  |  | |
| Weft and Warp | Schuss und Kette | Trama y urdimbre | Trame et chaîne | Inslag och varp | 经纬 |  |  | |
| Wretched Conscript | Elender Rekrut | Recluta miserable | Conscrit misérable | Eländig värnpliktig | 可怜的新兵 |  |  | |

## Items

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Briar Staff | Dornenstab | Bastón de zarza | Bâton de ronces | Törnstav | 荆棘法杖 |  |  | |
| Hueless Slippers | Farblose Pantoffeln | Pantuflas descoloridas | Chaussons délavés | Färglösa tofflor | 褪色拖鞋 |  |  | Coinage on *hue* |
| Pew Shield | Kirchenbankschild | Escudo-banco | Bouclier-banc | Kyrkbänkssköld | 长椅盾 |  |  | A church pew |
| Scaled Greaves | Schuppenbeinschienen | Grebas de escamas | Jambières d'écailles | Fjällbenskenor | 鳞甲护胫 |  |  | |
| Seed Lantern | Samenlaterne | Linterna de semillas | Lanterne à graines | Frölykta | 种子灯笼 |  |  | |
| Shard Pike | Splitterpike | Pica de esquirlas | Pique d'éclats | Skärvpik | 碎片长枪 |  |  | |

## Relics

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Ceded Ground | Abgetretener Boden | Terreno cedido | Terrain cédé | Avträdd mark | 让出之地 |  |  | |
| Flintbrace | Feuersteinspange | Brazal de pedernal | Brassard de silex | Flintspänne | 燧石护腕 |  |  | |
| Kiln Brand | Brennofenklinge | Hoja del horno | Lame de four | Ugnsklinga | 窑火之剑 |  |  | *Brand*: a sword |
| Laden Coffer | Volle Truhe | Cofre repleto | Coffre garni | Fylld kista | 满载宝箱 |  |  | |
| Lantern of the Standing Ward | Laterne der stehenden Wacht | Linterna de la guardia firme | Lanterne de la garde fixe | Den stående vaktens lykta | 驻守之灯 |  |  | |
| Mercy Stitch | Gnadenstich | Puntada de piedad | Point de miséricorde | Barmhärtighetsstygn | 慈悲针脚 |  |  | |
| Prism of Small Favors | Prisma der kleinen Gefälligkeiten | Prisma de pequeños favores | Prisme des petites faveurs | Småtjänsternas prisma | 小恩棱镜 |  |  | |
| Quorum Bell | Quorumglocke | Campana del quórum | Cloche du quorum | Kvorumklocka | 法定之钟 |  |  | |
| Remnant-Fed Edge | Restgenährte Klinge | Filo alimentado de restos | Tranchant nourri de restes | Restnärd egg | 噬残之刃 |  |  | |
| Signatory's Seal | Siegel des Unterzeichners | Sello del signatario | Sceau du signataire | Undertecknarens insegel | 签署人印章 |  |  | |
| Sunderplate Nail | Plattenspalter-Nagel | Clavo rompeplacas | Clou fend-plaque | Plåtklyvarspik | 裂甲钉 |  |  | |
| The Answering Boss | Der antwortende Schildbuckel | La bloca que responde | L'umbo qui répond | Den svarande sköldbucklan | 回应之盾心 |  |  | *Boss*: a shield's centre boss |
| The Closed Wound | Die geschlossene Wunde | La herida cerrada | La plaie refermée | Det slutna såret | 愈合之伤 |  |  | |
| The Even Tread | Der gleichmäßige Schritt | El paso firme | Le pas régulier | Det jämna steget | 稳步 |  |  | |
| The Frayed Hour | Die ausgefranste Stunde | La hora deshilachada | L'heure effilochée | Den fransade timmen | 磨损之时 |  |  | |
| The Long Furrow | Die lange Furche | El largo surco | Le long sillon | Den långa fåran | 长垄 |  |  | |
| The Long Second | Die lange Sekunde | El largo segundo | La longue seconde | Den långa sekunden | 漫长一秒 |  |  | |
| The Ossuary Ledger | Hauptbuch des Beinhauses | Libro mayor del osario | Grand livre de l'ossuaire | Benhusets liggare | 骨堂账簿 |  |  | Keeps the *Ledger* word of Iron Ledger |
| The Quiet Mass | Die stille Masse | La masa silenciosa | La masse silencieuse | Den tysta massan | 静默之躯 |  |  | *Mass*: body weight |
| The Sealed Docket | Die versiegelte Akte | El expediente sellado | Le dossier scellé | Den förseglade akten | 密封案卷 |  |  | |
| The Solvent Mark | Das solvente Mal | La marca solvente | La marque solvante | Det solventa märket | 清偿印记 |  |  | Pun on financial and chemical *solvent* |
| The Unguarded Glass | Das ungeschützte Glas | El cristal desprotegido | Le verre sans garde | Det obevakade glaset | 无防之镜 |  |  | |
| Threefold Bite | Dreifacher Biss | Mordisco triple | Morsure triple | Trefaldigt bett | 三重噬咬 |  |  | |
| Understudy's Coat | Mantel der Zweitbesetzung | Abrigo del suplente | Manteau de la doublure | Inhopparens rock | 替角外套 |  |  | |

## Reagents

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Absolving Tablet | Lossprechungstafel | Tablilla de absolución | Tablette d'absolution | Absolutionstavla | 赦罪石板 |  |  | |
| Chaotic Blessing | Chaotischer Segen | Bendición caótica | Bénédiction chaotique | Kaotisk välsignelse | 混沌祝福 |  |  | |
| Fractured Idol | Zerbrochenes Idol | Ídolo fracturado | Idole fracturée | Spräckt idol | 破碎神像 |  |  | |
| Lesser Barrier Brew | Schwacher Barrierentrank | Brebaje menor de barrera | Breuvage mineur de barrière | Mindre barriärbrygd | 次级屏障药剂 |  |  | |
| Lesser Purging Brew | Schwacher Läuterungstrank | Brebaje menor de purga | Breuvage mineur de purge | Mindre reningsbrygd | 次级净化药剂 |  |  | |
| Lesser Restorative Brew | Schwacher Heiltrank | Brebaje menor reconstituyente | Breuvage mineur reconstituant | Mindre läkebrygd | 次级恢复药剂 |  |  | |
| Lesser Tincture | Schwache Tinktur | Tintura menor | Teinture mineure | Mindre tinktur | 次级酊剂 |  |  | |
| Mending Icon | Heilende Ikone | Icono sanador | Icône de guérison | Läkande ikon | 治愈圣像 |  |  | |
| Pilgrim's Waystone | Wegstein des Pilgers | Piedra miliar del peregrino | Borne du pèlerin | Pilgrimens milstolpe | 朝圣者路石 |  |  | |
| Rewinding Cog | Rückdrehendes Zahnrad | Engranaje de retroceso | Rouage rembobineur | Återspolande kugghjul | 倒转齿轮 |  |  | |
| Second Wind Chime | Windspiel der zweiten Luft | Carillón del segundo aire | Carillon du second souffle | Vindspel för andra andningen | 重振风铃 |  |  | Each language's *second wind* idiom, kept with the wind chime |
| Sigil of {attribute} | {Attribut}-Sigille | Sigilo de {atributo} | Sigille de {attribut} | {Attribut}sigill | {属性}符印 |  |  | One per attribute, from the Attributes table; German adds the linking *s* where needed (*Angriffssigille*) |
| Thief's Regret | Reue des Diebes | Remordimiento del ladrón | Remords du voleur | Tjuvens ånger | 盗贼之悔 |  |  | |
| Unbinding Shard | Lösender Splitter | Esquirla liberadora | Éclat déliant | Lösgörande skärva | 解缚碎片 |  |  | |
