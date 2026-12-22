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
| Health | Leben | Vida | Vie | Hälsa |  |  |  | *max Health*: maximales Leben, vida máxima, vie maximale, maximal hälsa |
| Attack | Angriff | Ataque | Attaque | Attack |  |  |  | |
| Defence | Verteidigung | Defensa | Défense | Försvar |  |  |  | |
| Speed | Tempo | Velocidad | Vitesse | Snabbhet |  |  |  | |
| Accuracy | Genauigkeit | Puntería | Précision | Träffsäkerhet |  |  |  | |
| Resistance | Widerstand | Resistencia | Résistance | Motståndskraft |  |  |  | The body's power to shrug off debuffs, not an act of resisting |
| Mysticism | Mystik | Mística | Mysticisme | Mystik |  |  |  | Must stay distinct from Knowledge |
| Knowledge | Wissen | Saber | Savoir | Kunskap |  |  |  | Must stay distinct from Mysticism |
| Critical Chance | Kritische Trefferchance | Probabilidad de crítico | Chance de critique | Kritisk chans |  |  |  | Short form on the inspect grid: Krit. Trefferchance, Prob. de crítico |
| Critical Damage | Kritischer Schaden | Daño crítico | Dégâts critiques | Kritisk skada |  |  |  | |
| critical (hit) | kritischer Treffer | golpe crítico | coup critique | kritisk träff |  |  |  | |
| primary attributes | Primärattribute | atributos principales | attributs principaux | primära attribut |  |  |  | |

### Mechanics

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| buff | Buff | mejora | bonus | buff |  |  |  | |
| debuff | Debuff | penalización | malus | debuff |  |  |  | |
| stack | Stapel | acumulación | cumul | stack |  |  |  | A counted layer of a status or kit resource |
| charge | Ladung | carga | charge | charge |  |  |  | A counted unit of a kit resource (Calibration, Gilded Deck); avoid electrical senses |
| skill | Fertigkeit | habilidad | compétence | förmåga |  |  |  | |
| basic skill | Grundfertigkeit | habilidad básica | compétence de base | grundförmåga |  |  |  | |
| cooldown | Abklingzeit | tiempo de reutilización | temps de recharge | väntetid |  |  |  | Turns until a skill can be used again, a wait, not cooling. Short form: AZ, Reut., Rech., Vänt. |
| turn | Zug | turno | tour | tur |  |  |  | Swedish *tur* also means luck; see Luck |
| turn bar | Zugleiste | barra de turnos | barre de tour | turmätare |  |  |  | |
| zone | Zone | zona | zone | zon |  |  |  | |
| Echo | Echo | Eco | Écho | Eko |  |  |  | |
| passive | Passiv | pasiva | passif | passiv |  |  |  | |
| champion | Champion | campeón | champion | kämpe |  |  |  | |
| relic | Relikt | reliquia | relique | relik |  |  |  | |
| reagent | Reagenz | reactivo | réactif | reagens |  |  |  | |
| graft | Pfropfung | injerto | greffe | ympning |  |  |  | |
| nature | Wesen | temperamento | tempérament | läggning |  |  |  | |
| level | Stufe | nivel | niveau | nivå |  |  |  | |
| experience | Erfahrung | experiencia | expérience | erfarenhet |  |  |  | |
| difficulty | Schwierigkeit | dificultad | difficulté | svårighetsgrad |  |  |  | |
| roster | Kader | plantilla | effectif | trupp |  |  |  | The champions a player owns |
| rank | Rang | rango | rang | rang |  |  |  | |
| stance | Haltung | postura | posture | hållning |  |  |  | The Herald of the Loom's held thread |
| Release | Freilassen | Liberar | Libérer | Släpp |  |  |  | Giving up a champion for currency |
| Ascend | Aufsteigen | Ascender | Élever | Upphöj |  |  |  | Spending a champion on another's bonus |
| Engage | Angehen | Afrontar | Engager | Engagera |  |  |  | Entering a map node; not every node is a fight, so avoid *attack* |
| Prepare | Vorbereitung | Preparación | Préparation | Förberedelse |  |  |  | A pre-fight choice bought with supplies; a noun, paired with Bait |
| Bait | Köder | Cebo | Appât | Bete |  |  |  | A pre-fight choice bought with supplies; a noun, paired with Prepare |

### Rarities

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Common | Gewöhnlich | Común | Commun | Vanlig |  |  |  |
| Uncommon | Ungewöhnlich | Poco común | Peu commun | Ovanlig |  |  |  |
| Rare | Selten | Raro | Rare | Sällsynt |  |  |  |
| Epic | Episch | Épico | Épique | Episk |  |  |  |
| Legendary | Legendär | Legendario | Légendaire | Legendarisk |  |  |  |

### Equipment slots

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Weapon | Waffe | Arma | Arme | Vapen |  |  |  |
| Off-Hand | Nebenhand | Mano secundaria | Main secondaire | Sköldhand |  |  |  |
| Boots | Stiefel | Botas | Bottes | Stövlar |  |  |  |
| Primary (relic slot) | Primär | Primario | Primaire | Primär |  |  |  |
| Secondary (relic slot) | Sekundär | Secundario | Secondaire | Sekundär |  |  |  |
| Tertiary (relic slot) | Tertiär | Terciario | Tertiaire | Tertiär |  |  |  |

### Currencies

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Silver | Silber | Plata | Argent | Silver |  |  |  | |
| Supplies | Vorräte | Suministros | Provisions | Förnödenheter |  |  |  | |
| Tallies | Kerben | Muescas | Encoches | Skåror |  |  |  | Tally marks cut into wood |
| Fortune's Favor | Gunst Fortunas | Favor de la Fortuna | Faveur de la Fortune | Fortunas gunst |  |  |  | |
| Bone | Knochen | Hueso | Os | Ben |  |  |  | Fortune's Favor tier |
| Brass | Messing | Latón | Laiton | Mässing |  |  |  | Fortune's Favor tier |
| Parchment | Pergament | Pergamino | Parchemin | Pergament |  |  |  | Fortune's Favor tier |

### Threads

The Herald of the Loom's thread colours; Spanish and French agree with *hilo* and *fil*.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Silver | Silber | Plateado | Argenté | Silver |  |  |  |
| Golden | Gold | Dorado | Doré | Guld |  |  |  |
| Black | Schwarz | Negro | Noir | Svart |  |  |  |

## Natures

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Arcane | Arkan | Arcano | Arcanique | Arkan |  |  |  |
| Calculating | Berechnend | Calculador | Calculateur | Beräknande |  |  |  |
| Conjurer | Beschwörer | Conjurador | Invocateur | Besvärjare |  |  |  |
| Dexterous | Geschickt | Diestro | Adroit | Smidig |  |  |  |
| Fierce | Wild | Feroz | Féroce | Vild |  |  |  |
| Gluttonous | Gefräßig | Glotón | Glouton | Glupsk |  |  |  |
| Learned | Gelehrt | Erudito | Érudit | Lärd |  |  |  |
| Marksman | Scharfschütze | Tirador | Tireur d'élite | Skarpskytt |  |  |  |
| Reckless | Rücksichtslos | Temerario | Téméraire | Dumdristig |  |  |  |
| Resilient | Widerstandsfähig | Resiliente | Résilient | Motståndskraftig |  |  |  |
| Sturdy | Robust | Robusto | Robuste | Robust |  |  |  |

## Places and screens

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Reclaimed City | Zurückeroberte Stadt | Ciudad Reconquistada | Cité reconquise | Den återtagna staden |  |  |  | Reclaimed by nature and by scavengers |
| Iron Ledger | Eisernes Hauptbuch | Libro Mayor de Hierro | Grand Livre de fer | Järnbandet |  |  |  | *Ledger* is an account book; Swedish names the bound volume |
| Clockwork Spire | Uhrwerkturm | Torre de Relojería | Flèche d'horlogerie | Urverksspiran |  |  |  | |
| Pirate Coves | Piratenbuchten | Calas Piratas | Criques des pirates | Piratvikarna |  |  |  | |
| Jungle | Dschungel | Jungla | Jungle | Djungel |  |  |  | |
| Magic Ruins | Magische Ruinen | Ruinas mágicas | Ruines magiques | Magiska ruiner |  |  |  | |
| Town | Stadt | Ciudad | Ville | Stad |  |  |  | |
| Adventurers Guild | Abenteurergilde | Gremio de Aventureros | Guilde des aventuriers | Äventyrargillet |  |  |  | |
| Recruitment | Rekrutierung | Reclutamiento | Recrutement | Rekrytering |  |  |  | |
| Hollow Ledger | Hohles Hauptbuch | Libro Mayor Hueco | Grand Livre creux | Ihåliga bandet |  |  |  | Keeps the *Ledger* word of Iron Ledger |
| Pity | Garantie | Garantía | Garantie | Garanti |  |  |  | The guaranteed-drop counter |
| Tally Board | Kerbtafel | Tablón de muescas | Tableau des encoches | Skårtavlan |  |  |  | |
| Quest Board | Auftragsbrett | Tablón de misiones | Tableau des quêtes | Uppdragstavlan |  |  |  | |
| Armory | Waffenkammer | Armería | Armurerie | Vapenförråd |  |  |  | |
| Shop | Laden | Tienda | Boutique | Butik |  |  |  | |
| Caravan | Karawane | Caravana | Caravane | Karavan |  |  |  | |
| Rest Stop | Rastplatz | Lugar de descanso | Halte | Viloplats |  |  |  | A place to recover, not a short break |
| Gamble | Glücksspiel | Apuesta | Pari | Chansning |  |  |  | |
| Gauntlet | Feuerprobe | Prueba de fuego | Épreuve du feu | Eldprov |  |  |  | Up to 3 fights in a row with no healing between; name the ordeal, not the running-the-gauntlet punishment |
| Boss | Boss | Jefe | Boss | Boss |  |  |  | |
| Mini-boss | Zwischenboss | Minijefe | Mini-boss | Miniboss |  |  |  | |
| Haul | Beute | Botín | Butin | Byte |  |  |  | |
| Overworld | Weltkarte | Mapa del mundo | Carte du monde | Världskarta |  |  |  | |
| Tutorial | Tutorial | Tutorial | Tutoriel | Handledning |  |  |  | |

### Danger markers

Same form rule as statuses.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|
| Ambush | Hinterhalt | Emboscada | Embuscade | Överrumplad |  |  |  |
| Hardened | Abhärtung | Endurecimiento | Endurcissement | Härdad |  |  |  |
| Harried | Bedrängnis | Acoso | Harcèlement | Ansatt |  |  |  |
| Watched | Beobachtung | Vigilancia | Surveillance | Bevakad |  |  |  |

## Statuses

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Aegis | Ägis | Égida | Égide | Egid |  |  |  | |
| Anchor | Anker | Ancla | Ancre | Ankare |  |  |  | |
| Attune | Einstimmung | Sintonía | Harmonisation | Avstämning |  |  |  | |
| Barrier | Barriere | Barrera | Barrière | Barriär |  |  |  | |
| Battle Orders | Schlachtbefehle | Órdenes de batalla | Ordres de bataille | Stridsorder |  |  |  | |
| Bleed | Blutung | Sangrado | Saignement | Blödning |  |  |  | |
| Blight | Fäule | Tizón | Flétrissure | Förtvining |  |  |  | |
| Blind | Blendung | Ceguera | Aveuglement | Bländning |  |  |  | |
| Borrowed Time | Geborgte Zeit | Tiempo prestado | Sursis | Lånad tid |  |  |  | |
| Burning | Brand | Quemadura | Brûlure | Brinner |  |  |  | Also for the keyword *Burn*; Swedish *brand* is a fire, not the state of burning |
| Catalyst | Katalysator | Catalizador | Catalyseur | Katalysator |  |  |  | |
| Clarity | Klarheit | Claridad | Clarté | Klarhet |  |  |  | |
| Confound | Verwirrung | Confusión | Confusion | Förvirring |  |  |  | |
| Consigned | Verpfändung | Consignación | Consignation | Överlämnad |  |  |  | |
| Cracked Facet | Gesprungene Facette | Faceta agrietada | Facette fêlée | Sprucken fasett |  |  |  | |
| Daunting Strength | Einschüchternde Kraft | Fuerza intimidante | Force intimidante | Skräckinjagande styrka |  |  |  | |
| Dead Weight | Ballast | Peso muerto | Poids mort | Dödvikt |  |  |  | |
| Deathward | Todesbann | Guarda de muerte | Garde-mort | Dödsvärn |  |  |  | |
| Empower | Stärkung | Potenciación | Puissance | Kraft |  |  |  | |
| Enfeeble | Schwächung | Debilitación | Affaiblissement | Kraftlöshet |  |  |  | |
| Exert | Überanstrengung | Sobreesfuerzo | Surmenage | Överansträngning |  |  |  | |
| Expose Weakness | Offengelegte Schwäche | Debilidad expuesta | Faiblesse exposée | Blottad svaghet |  |  |  | |
| Exposed Facet | Freiliegende Facette | Faceta expuesta | Facette exposée | Blottad fasett |  |  |  | |
| Fatigue | Erschöpfung | Fatiga | Fatigue | Utmattning |  |  |  | |
| Fortify | Befestigung | Fortificación | Fortification | Befästning |  |  |  | |
| Frenzy | Raserei | Frenesí | Frénésie | Raseri |  |  |  | |
| Haste | Eile | Celeridad | Hâte | Brådska |  |  |  | |
| Hemorrhage | Blutsturz | Hemorragia | Hémorragie | Blodstörtning |  |  |  | |
| Hexed | Verhexung | Maleficio | Maléfice | Förhäxning |  |  |  | |
| Insight | Einsicht | Perspicacia | Perspicacité | Insikt |  |  |  | |
| Keen Edge | Scharfe Klinge | Filo agudo | Fil acéré | Vass egg |  |  |  | |
| Lethal Precision | Tödliche Präzision | Precisión letal | Frappe chirurgicale | Dödlig precision |  |  |  | French avoids *Précision* (Accuracy) |
| Luck | Glück | Suerte | Veine | Lycka |  |  |  | French avoids *chance*, Swedish avoids *tur* (turn) |
| Mana Burn | Manabrand | Quemadura de maná | Brûlure de mana | Manabränna |  |  |  | |
| Mirror Coat | Spiegelmantel | Manto espejo | Manteau miroir | Spegelmantel |  |  |  | |
| Momentum | Schwung | Impulso | Élan | Momentum |  |  |  | |
| Opportunist | Opportunismus | Oportunismo | Opportunisme | Opportunism |  |  |  | |
| Overflow | Überlauf | Desbordamiento | Débordement | Överflöde |  |  |  | |
| Phalanx Guard | Phalanxwehr | Guardia de falange | Garde de phalange | Falangvakt |  |  |  | |
| Plague | Seuche | Peste | Peste | Pest |  |  |  | |
| Premonition | Vorahnung | Premonición | Prémonition | Föraning |  |  |  | |
| Refracted | Brechung | Refracción | Réfraction | Brytning |  |  |  | |
| Regeneration | Regeneration | Regeneración | Régénération | Regenerering |  |  |  | |
| Rehearsed | Probe | Ensayo | Répétition | Repetition |  |  |  | A theatre rehearsal |
| Resonance | Resonanz | Resonancia | Résonance | Resonans |  |  |  | |
| Rush | Ansturm | Arrebato | Ruée | Rusning |  |  |  | |
| Sanction | Sanktion | Sanción | Sanction | Sanktion |  |  |  | |
| Sanguine Pact | Blutpakt | Pacto sanguíneo | Pacte sanguin | Blodspakt |  |  |  | |
| Sea Legs | Seefestigkeit | Pie marinero | Pied marin | Sjöben |  |  |  | Each language's own idiom |
| Sequence Lock | Sequenzsperre | Bloqueo de secuencia | Verrou de séquence | Sekvenslås |  |  |  | |
| Severance | Abtrennung | Escisión | Rupture | Avskiljning |  |  |  | |
| Signed Writ | Unterzeichneter Erlass | Orden firmada | Ordonnance signée | Undertecknad skrivelse |  |  |  | |
| Slipstream | Windschatten | Rebufo | Aspiration | Kölvatten |  |  |  | |
| Slow | Verlangsamung | Ralentización | Ralentissement | Långsamhet |  |  |  | |
| Spotlight | Rampenlicht | Foco | Projecteur | Rampljus |  |  |  | |
| Spotted | Markierung | Marca | Repérage | Markering |  |  |  | |
| Steadfast | Standhaftigkeit | Firmeza | Fermeté | Ståndaktighet |  |  |  | |
| Stun | Betäubung | Aturdimiento | Étourdissement | Bedövning |  |  |  | |
| Suppress | Unterdrückung | Supresión | Étouffement | Undertryckning |  |  |  | |
| Temporal Leak | Zeitleck | Fuga temporal | Fuite temporelle | Tidsläcka |  |  |  | |
| True Aim | Zielsicherheit | Ojo certero | Visée parfaite | Säkert sikte |  |  |  | Spanish avoids *Puntería* (Accuracy) |
| Unravel | Auflösung | Deshilado | Effilochage | Upplösning |  |  |  | |
| Vigor | Vitalität | Vigor | Vigueur | Livskraft |  |  |  | |
| Volatile Mixture | Flüchtige Mischung | Mezcla volátil | Mélange volatil | Flyktig blandning |  |  |  | |
| Wanderlust | Fernweh | Ansia viajera | Bougeotte | Reslust |  |  |  | |
| Warped | Verzerrung | Distorsión | Distorsion | Förvrängning |  |  |  | |

## Kit resources

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Steel | Stahl | Acero | Acier | Stål |  |  |  | Tidal Corsair stack; its slot tooltips (*Steel Stack*, *Sea Stack*, *Empty Stack*) join the resource and *stack* |
| Sea | See | Mar | Mer | Hav |  |  |  | Tidal Corsair stack |
| The Gilded Deck | Vergoldetes Deck | Cubierta dorada | Pont doré | Förgyllda däcket |  |  |  | A ship's deck |
| Calibration | Kalibrierung | Calibración | Calibrage | Kalibrering |  |  |  | |
| Infraction | Verstoß | Infracción | Infraction | Överträdelse |  |  |  | |
| Tension | Spannung | Tensión | Tension | Spänning |  |  |  | |
| Instability | Instabilität | Inestabilidad | Instabilité | Instabilitet |  |  |  | |
| Vessel | Gefäß | Receptáculo | Réceptacle | Kärl |  |  |  | |
| Scrap | Schrott | Chatarra | Ferraille | Skrot |  |  |  | |
| Overgrowth | Wucherung | Proliferación | Prolifération | Igenväxning |  |  |  | |
| Hardened | Abhärtung | Endurecimiento | Endurcissement | Härdad |  |  |  | Same term as the danger marker |
| Wild Glyph | Wilde Glyphe | Glifo salvaje | Glyphe sauvage | Vild glyf |  |  |  | |

## Champions

| English | Gender | German | Spanish | French | Swedish | Chinese | Korean | Russian |
|---|---|---|---|---|---|---|---|---|
| Alchemist | Female | Alchemistin | Alquimista | Alchimiste | Alkemist |  |  |  |
| Appraiser | Male | Gutachter | Tasador | Commissaire-priseur | Värderingsman |  |  |  |
| Architect | Female | Architektin | Arquitecta | Architecte | Arkitekt |  |  |  |
| Bar Brawler | Male | Kneipenschläger | Camorrista de taberna | Bagarreur de comptoir | Krogbråkare |  |  |  |
| Bloodmage | Male | Blutmagier | Mago de sangre | Mage de sang | Blodmagiker |  |  |  |
| Chronophage | Male | Chronophage | Cronófago | Chronophage | Kronofag |  |  |  |
| Cultist | Male | Kultist | Cultista | Cultiste | Kultist |  |  |  |
| Diviner | Female | Wahrsagerin | Adivina | Devineresse | Sierska |  |  |  |
| Emissary | Male | Gesandter | Emisario | Émissaire | Sändebud |  |  |  |
| Herald of the Loom | Male | Herold des Webstuhls | Heraldo del telar | Héraut du métier à tisser | Vävstolens härold |  |  |  |
| Hunter | Male | Jäger | Cazador | Chasseur | Jägare |  |  |  |
| Jester | Female | Närrin | Bufona | Bouffonne | Narr |  |  |  |
| Knight | Male | Ritter | Caballero | Chevalier | Riddare |  |  |  |
| Plague Doctor | Female | Pestärztin | Médica de la peste | Médecin de peste | Pestdoktor |  |  |  |
| Sorcerer | Male | Zauberer | Hechicero | Sorcier | Trollkarl |  |  |  |
| Symbiote | Male | Symbiont | Simbionte | Symbiote | Symbiont |  |  |  |
| Tactician | Female | Taktikerin | Estratega | Tacticienne | Taktiker |  |  |  |
| Thief | Female | Diebin | Ladrona | Voleuse | Tjuv |  |  |  |
| Tidal Corsair | Female | Gezeitenkorsarin | Corsaria de las mareas | Corsaire des marées | Tidvattenskorsar |  |  |  |
| Warlord | Male | Kriegsherr | Señor de la guerra | Seigneur de guerre | Krigsherre |  |  |  |

## Opponents

Personal names (*Bor*, *Ulfrac*, *Vael*, *Vesper*) stay unchanged.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Almsbearer | Almosenträger | Portador de limosnas | Porteur d'aumônes | Allmosebärare |  |  |  | |
| Bor Bulwark | Bor-Bollwerk | Baluarte Bor | Rempart Bor | Bor-bålverket |  |  |  | |
| Hold the Line | Die Linie halten | Mantener la línea | Tenir la ligne | Håll ställningarna |  |  |  | Same as the skill |
| Hue-Eater | Farbfresser | Devoracolores | Mange-teintes | Färgätaren |  |  |  | Coinage on *hue* |
| Lotling | Lotling | Lotling | Lotling | Lotling |  |  |  | Kept as a name |
| Militia | Miliz | Milicia | Milice | Milis |  |  |  | |
| Molten Glass Hound | Schmelzglashund | Sabueso de vidrio fundido | Molosse de verre fondu | Smältglashund |  |  |  | |
| Ossuary Keeper | Beinhauswächter | Guardián del osario | Gardien de l'ossuaire | Benhusväktare |  |  |  | |
| Ridge Marksman | Kammschütze | Tirador de la cresta | Tireur des crêtes | Åsskytt |  |  |  | |
| Rubble Breaker | Schuttbrecher | Rompescombros | Brise-gravats | Rasbrytare |  |  |  | |
| Salvage Baron | Bergungsbaron | Barón de la chatarra | Baron de la récupération | Bärgningsbaron |  |  |  | |
| Scavenger Skirmisher | Plündererplänkler | Escaramuzador carroñero | Tirailleur charognard | Plundrarskärmytslare |  |  |  | |
| Spore Hound | Sporenhund | Sabueso de esporas | Molosse sporifère | Sporhund |  |  |  | |
| Sporeback Matron | Sporenrücken-Matrone | Matrona lomoespora | Matrone dos-de-spores | Sporryggsmatrona |  |  |  | |
| Vinecutter | Rankenschneider | Cortalianas | Coupe-lianes | Rankskärare |  |  |  | |

## Skills

Status and resource names inside skill names follow their own tables.

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Acrid Splash | Ätzender Spritzer | Salpicadura acre | Éclaboussure âcre | Frätande stänk |  |  |  | |
| Aimed Shot | Gezielter Schuss | Disparo certero | Tir ajusté | Riktat skott |  |  |  | |
| Arc Lash | Lichtbogenhieb | Latigazo de arco | Fouet d'arc | Ljusbågsslag |  |  |  | An electric arc |
| Bar Fight | Kneipenschlägerei | Pelea de taberna | Bagarre de comptoir | Krogslagsmål |  |  |  | |
| Bash | Wuchthieb | Porrazo | Cogne | Smäll |  |  |  | |
| Blood Bolt | Blutgeschoss | Proyectil de sangre | Trait de sang | Blodspil |  |  |  | |
| Boarding Strike | Enterangriff | Golpe de abordaje | Frappe d'abordage | Äntringshugg |  |  |  | |
| Brace for Impact | Aufprall abfangen | Prepararse para el impacto | Parer au choc | Stålsättning |  |  |  | |
| Breaching Charge | Durchbruchsansturm | Carga de brecha | Charge de percée | Genombrytningsstöt |  |  |  | |
| Break Guard | Deckungsbrecher | Rompeguardia | Brise-garde | Garderbrytare |  |  |  | |
| Burning Bolas | Brennende Bolas | Boleadoras ardientes | Bolas enflammées | Brinnande bolas |  |  |  | |
| Cash In | Abkassieren | Hacer caja | Encaisser | Inkassera |  |  |  | Idiom: each language's word for collecting a payout |
| Cataclysm | Kataklysmus | Cataclismo | Cataclysme | Kataklysm |  |  |  | |
| Catalyst Cloud | Katalysatorwolke | Nube catalizadora | Nuage catalyseur | Katalysatormoln |  |  |  | |
| Center Stage | Im Mittelpunkt | Centro del escenario | Sur le devant de la scène | Mitt på scenen |  |  |  | |
| Chant | Gesang | Cántico | Psalmodie | Mässande |  |  |  | |
| Cinder Sermon | Aschepredigt | Sermón de ceniza | Sermon de cendres | Askpredikan |  |  |  | |
| Cinder Spit | Glutspucke | Escupitajo de brasas | Crachat de braises | Glödspott |  |  |  | |
| Citation | Vorladung | Citación | Contravention | Stämning |  |  |  | A legal summons or ticket |
| Cornerstone | Grundstein | Piedra angular | Pierre angulaire | Hörnsten |  |  |  | |
| Corsair's Reckoning | Abrechnung der Korsarin | Ajuste de cuentas de la corsaria | Règlement de comptes de la corsaire | Korsarens uppgörelse |  |  |  | The Tidal Corsair is female |
| Crush | Zermalmen | Aplastar | Écrasement | Krossa |  |  |  | |
| Cut Purse | Beutelschneider | Cortabolsas | Coupe-bourse | Fickstöld |  |  |  | Idiom: a pickpocket |
| Cut the Cloth | Zuschnitt | Cortar el paño | Tailler l'étoffe | Skära tyget |  |  |  | Idiom from tailoring |
| Desecrated Blade | Entweihte Klinge | Hoja profanada | Lame profanée | Vanhelgat blad |  |  |  | |
| Devour Blessing | Segen verschlingen | Devorar bendición | Dévorer la bénédiction | Sluka välsignelse |  |  |  | |
| Disarm | Entwaffnen | Desarmar | Désarmement | Avväpna |  |  |  | |
| Dissolving Agent | Lösungsmittel | Agente disolvente | Agent dissolvant | Lösningsmedel |  |  |  | |
| Escapement Kick | Hemmungstritt | Patada de escape | Coup d'échappement | Gångverksspark |  |  |  | A clock's escapement |
| Expose Fallacy | Trugschluss entlarven | Exponer la falacia | Démasquer le sophisme | Avslöja felslutet |  |  |  | |
| Fatal Flaw | Fatale Schwäche | Defecto fatal | Faille fatale | Dödlig brist |  |  |  | A flaw as a shortcoming, not an error; a pun on the tragic flaw |
| Fateful Glimpse | Schicksalsblick | Vistazo fatídico | Regard fatidique | Ödesblick |  |  |  | |
| Final Calculation | Letzte Berechnung | Cálculo final | Calcul final | Slutberäkning |  |  |  | |
| Flank Cut | Flankenschnitt | Corte de flanco | Taille de flanc | Flankhugg |  |  |  | |
| Flaw Analysis | Schwächenanalyse | Análisis de defectos | Analyse des failles | Bristanalys |  |  |  | |
| Flicker Zone | Flimmerzone | Zona parpadeante | Zone vacillante | Flimmerzon |  |  |  | |
| Foreclosure | Pfändung | Embargo | Forclusion | Utmätning |  |  |  | |
| Full Appraisal | Vollständiges Gutachten | Tasación completa | Expertise complète | Fullständig värdering |  |  |  | |
| Grafted Flesh | Gepfropftes Fleisch | Carne injertada | Chair greffée | Ympat kött |  |  |  | |
| Heap On | Draufpacken | Echar más leña | En rajouter | Ösa på |  |  |  | Idiom for piling more on |
| Hold the Line | Die Linie halten | Mantener la línea | Tenir la ligne | Håll ställningarna |  |  |  | |
| Ill Omen | Böses Omen | Mal presagio | Mauvais présage | Ont omen |  |  |  | |
| Inscribe | Einritzen | Inscribir | Graver | Inrista |  |  |  | |
| Inscription Surge | Inschriftwoge | Oleada de inscripciones | Déferlante d'inscriptions | Inskriftsvåg |  |  |  | |
| Lance Thrust | Lanzenstoß | Embestida de lanza | Coup de lance | Lansstöt |  |  |  | |
| Lava Zone | Lavazone | Zona de lava | Zone de lave | Lavazon |  |  |  | |
| Leech Light | Egellicht | Luz sanguijuela | Lumière sangsue | Igelljus |  |  |  | |
| Levied Sanction | Verhängte Sanktion | Sanción impuesta | Sanction infligée | Utdömd sanktion |  |  |  | |
| Liquid Courage | Angetrunkener Mut | Valor embotellado | Courage en bouteille | Flytande mod |  |  |  | Idiom: courage from drink |
| March Cadence | Marschtakt | Cadencia de marcha | Cadence de marche | Marschtakt |  |  |  | |
| Miasma | Miasma | Miasma | Miasme | Miasma |  |  |  | |
| Outbreak | Ausbruch | Brote | Épidémie | Utbrott |  |  |  | |
| Pierce Weakness | Schwachstelle durchbohren | Perforar debilidad | Percer la faille | Genomborra svaghet |  |  |  | |
| Power Tide | Kraftflut | Marea de poder | Marée de puissance | Kraftflod |  |  |  | |
| Pratfall Sting | Slapstick-Stich | Aguijón de tropiezo | Piqûre de culbute | Snubbelstick |  |  |  | A comic fall |
| Prismatic Rain | Prismatischer Regen | Lluvia prismática | Pluie prismatique | Prismatiskt regn |  |  |  | |
| Pull the Thread | Am Faden ziehen | Tirar del hilo | Tirer le fil | Dra i tråden |  |  |  | |
| Raise the Frame | Das Gerüst errichten | Alzar el armazón | Monter la charpente | Res stommen |  |  |  | |
| Rally the Crew | Die Mannschaft sammeln | Reunir a la tripulación | Rallier l'équipage | Samla besättningen |  |  |  | |
| Refutation | Widerlegung | Refutación | Réfutation | Vederläggning |  |  |  | |
| Reliquary Ward | Reliquienschutz | Guarda del relicario | Garde du reliquaire | Relikvarieskydd |  |  |  | |
| Rending Charge | Reißender Ansturm | Carga desgarradora | Charge déchirante | Slitande anfall |  |  |  | |
| Rite of Severance | Ritus der Abtrennung | Rito de escisión | Rite de rupture | Avskiljningsrit |  |  |  | |
| Saltwater Shot | Salzwasserschuss | Disparo de agua salada | Tir d'eau salée | Saltvattenskott |  |  |  | |
| Septic Lance | Septische Lanze | Lanza séptica | Lance septique | Septisk lans |  |  |  | |
| Sharp Rebuttal | Scharfe Erwiderung | Réplica mordaz | Riposte acérée | Skarp replik |  |  |  | |
| Shield Slam | Schildschlag | Golpe de escudo | Coup de bouclier | Sköldslag |  |  |  | |
| Signal Strike | Signalschlag | Golpe de señal | Frappe signal | Signalslag |  |  |  | |
| Size Up | Abschätzen | Tantear | Jauger | Bedöma |  |  |  | |
| Sizing Cut | Maßschnitt | Corte a medida | Coupe sur mesure | Måttsnitt |  |  |  | |
| Slab Toss | Plattenwurf | Lanzamiento de losa | Lancer de dalle | Plattkast |  |  |  | |
| Spore Lash | Sporenpeitsche | Latigazo de esporas | Fouet de spores | Sporpiska |  |  |  | |
| Sporeburst Mend | Sporenheilung | Cura de esporas | Soin sporulé | Sporläkning |  |  |  | |
| Spotting Shot | Markierschuss | Disparo de marca | Tir de repérage | Markeringsskott |  |  |  | |
| Stab | Stich | Puñalada | Estoc | Stöt |  |  |  | |
| Symbiotic Overdrive | Symbiotische Überlastung | Sobrecarga simbiótica | Surrégime symbiotique | Symbiotisk överväxel |  |  |  | |
| Temporal Sinkhole | Zeitschlund | Sumidero temporal | Gouffre temporel | Tidsslukhål |  |  |  | |
| Thread Snap | Fadenriss | Rotura del hilo | Fil cassé | Trådbrott |  |  |  | |
| Tithe of Vitality | Zehnt der Lebenskraft | Diezmo de vitalidad | Dîme de vitalité | Livskraftens tiondel |  |  |  | |
| Transfusion | Transfusion | Transfusión | Transfusion | Transfusion |  |  |  | |
| Unstable Rift | Instabiler Riss | Grieta inestable | Brèche instable | Instabil reva |  |  |  | |
| Vault Slam | Sprungschlag | Golpe en salto | Saut écrasant | Hoppslag |  |  |  | |
| Weight of Law | Gewicht des Gesetzes | Peso de la ley | Poids de la loi | Lagens tyngd |  |  |  | |
| Wind the Mainspring | Die Zugfeder aufziehen | Dar cuerda al resorte | Remonter le ressort | Dra upp drivfjädern |  |  |  | |
| Woven Blessing | Gewobener Segen | Bendición tejida | Bénédiction tissée | Vävd välsignelse |  |  |  | |
| Writ of Seizure | Beschlagnahmebefehl | Orden de decomiso | Mandat de saisie | Beslagsorder |  |  |  | |
| Zap | Funke | Chispazo | Décharge | Gnista |  |  |  | |

## Passives

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Arcane Instability | Arkane Instabilität | Inestabilidad arcana | Instabilité arcanique | Arkan instabilitet |  |  |  | |
| Between the Plates | Zwischen den Platten | Entre las placas | Entre les plaques | Mellan plåtarna |  |  |  | |
| Bloodscent | Blutwitterung | Rastro de sangre | Flair du sang | Blodvittring |  |  |  | |
| Calibration | Kalibrierung | Calibración | Calibrage | Kalibrering |  |  |  | |
| Caravan Cadence | Karawanentakt | Cadencia de caravana | Cadence de caravane | Karavantakt |  |  |  | |
| Carrion Bloom | Aasblüte | Flor de carroña | Floraison charognarde | Asblomning |  |  |  | |
| Chosen Vessel | Auserwähltes Gefäß | Receptáculo elegido | Réceptacle élu | Utvalt kärl |  |  |  | |
| Comorbidity | Komorbidität | Comorbilidad | Comorbidité | Komorbiditet |  |  |  | |
| Contagion Bond | Ansteckungsband | Vínculo de contagio | Lien de contagion | Smittoband |  |  |  | |
| Couched Lance | Eingelegte Lanze | Lanza en ristre | Lance couchée | Fälld lans |  |  |  | The historical term for a lance lowered to charge |
| Detritivore | Detritusfresser | Detritívoro | Détritivore | Detritivor |  |  |  | |
| Double the fun! | Doppelter Spaß! | ¡Doble diversión! | Double plaisir ! | Dubbelt så kul! |  |  |  | |
| Field of Study | Fachgebiet | Campo de estudio | Domaine d'étude | Studieområde |  |  |  | |
| Foresight | Voraussicht | Previsión | Prévoyance | Förutseende |  |  |  | |
| Fresh Batch | Frische Charge | Hornada fresca | Fournée fraîche | Färsk sats |  |  |  | |
| Glamour | Blendwerk | Encanto | Charme | Bländverk |  |  |  | |
| Glass Refraction | Glasbrechung | Refracción del cristal | Réfraction du verre | Glasbrytning |  |  |  | |
| Graft | Pfropfung | Injerto | Greffe | Ympning |  |  |  | |
| Gravitic Rot | Gravitationsfäule | Podredumbre gravítica | Pourriture gravitique | Gravitationsröta |  |  |  | |
| Hemoclarity | Hämoklarheit | Hemoclaridad | Hémoclarté | Hemoklarhet |  |  |  | |
| Hollow Hunger | Hohler Hunger | Hambre hueca | Faim creuse | Ihålig hunger |  |  |  | |
| Living Bloom | Lebende Blüte | Flor viva | Floraison vivante | Levande blomning |  |  |  | |
| No Wasted Margin | Kein Spielraum verschenkt | Sin margen desperdiciado | Aucune marge perdue | Ingen marginal till spillo |  |  |  | |
| On the House! | Geht aufs Haus! | ¡Invita la casa! | C'est la maison qui offre ! | Huset bjuder! |  |  |  | |
| Overgrowth | Wucherung | Proliferación | Prolifération | Igenväxning |  |  |  | |
| Plan ahead | Vorausplanen | Planificar con antelación | Prévoir | Planera i förväg |  |  |  | |
| Reactive Plating | Reaktive Panzerung | Blindaje reactivo | Blindage réactif | Reaktivt pansar |  |  |  | |
| Rootfeeder | Wurzelzehrer | Devorarraíces | Mange-racines | Rotätare |  |  |  | |
| Shield Wall | Schildwall | Muro de escudos | Mur de boucliers | Sköldborg |  |  |  | |
| Spreading Rot | Ausbreitende Fäule | Pudrición rampante | Pourriture rampante | Spridande röta |  |  |  | |
| Standing Record | Gültiges Protokoll | Acta vigente | Registre en vigueur | Gällande protokoll |  |  |  | |
| Strength in Numbers | Gemeinsam stark | La unión hace la fuerza | L'union fait la force | Styrka i enighet |  |  |  | Each language's proverb |
| Symbiotic Anchor | Symbiotischer Anker | Ancla simbiótica | Ancre symbiotique | Symbiotiskt ankare |  |  |  | |
| Time Tithe | Zeitzehnt | Diezmo del tiempo | Dîme du temps | Tidstiondel |  |  |  | |
| Undertow | Sog | Resaca | Ressac | Underström |  |  |  | |
| Weft and Warp | Schuss und Kette | Trama y urdimbre | Trame et chaîne | Inslag och varp |  |  |  | |
| Wretched Conscript | Elender Rekrut | Recluta miserable | Conscrit misérable | Eländig värnpliktig |  |  |  | |

## Items

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Briar Staff | Dornenstab | Bastón de zarza | Bâton de ronces | Törnstav |  |  |  | |
| Hueless Slippers | Farblose Pantoffeln | Pantuflas descoloridas | Chaussons délavés | Färglösa tofflor |  |  |  | Coinage on *hue* |
| Pew Shield | Kirchenbankschild | Escudo-banco | Bouclier-banc | Kyrkbänkssköld |  |  |  | A church pew |
| Scaled Greaves | Schuppenbeinschienen | Grebas de escamas | Jambières d'écailles | Fjällbenskenor |  |  |  | |
| Seed Lantern | Samenlaterne | Linterna de semillas | Lanterne à graines | Frölykta |  |  |  | |
| Shard Pike | Splitterpike | Pica de esquirlas | Pique d'éclats | Skärvpik |  |  |  | |

## Relics

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Ceded Ground | Abgetretener Boden | Terreno cedido | Terrain cédé | Avträdd mark |  |  |  | |
| Flintbrace | Feuersteinspange | Brazal de pedernal | Brassard de silex | Flintspänne |  |  |  | |
| Kiln Brand | Brennofenklinge | Hoja del horno | Lame de four | Ugnsklinga |  |  |  | *Brand*: a sword |
| Laden Coffer | Volle Truhe | Cofre repleto | Coffre garni | Fylld kista |  |  |  | |
| Lantern of the Standing Ward | Laterne der stehenden Wacht | Linterna de la guardia firme | Lanterne de la garde fixe | Den stående vaktens lykta |  |  |  | |
| Mercy Stitch | Gnadenstich | Puntada de piedad | Point de miséricorde | Barmhärtighetsstygn |  |  |  | |
| Prism of Small Favors | Prisma der kleinen Gefälligkeiten | Prisma de pequeños favores | Prisme des petites faveurs | Småtjänsternas prisma |  |  |  | |
| Quorum Bell | Quorumglocke | Campana del quórum | Cloche du quorum | Kvorumklocka |  |  |  | |
| Remnant-Fed Edge | Restgenährte Klinge | Filo alimentado de restos | Tranchant nourri de restes | Restnärd egg |  |  |  | |
| Signatory's Seal | Siegel des Unterzeichners | Sello del signatario | Sceau du signataire | Undertecknarens insegel |  |  |  | |
| Sunderplate Nail | Plattenspalter-Nagel | Clavo rompeplacas | Clou fend-plaque | Plåtklyvarspik |  |  |  | |
| The Answering Boss | Der antwortende Schildbuckel | La bloca que responde | L'umbo qui répond | Den svarande sköldbucklan |  |  |  | *Boss*: a shield's centre boss |
| The Closed Wound | Die geschlossene Wunde | La herida cerrada | La plaie refermée | Det slutna såret |  |  |  | |
| The Even Tread | Der gleichmäßige Schritt | El paso firme | Le pas régulier | Det jämna steget |  |  |  | |
| The Frayed Hour | Die ausgefranste Stunde | La hora deshilachada | L'heure effilochée | Den fransade timmen |  |  |  | |
| The Long Furrow | Die lange Furche | El largo surco | Le long sillon | Den långa fåran |  |  |  | |
| The Long Second | Die lange Sekunde | El largo segundo | La longue seconde | Den långa sekunden |  |  |  | |
| The Ossuary Ledger | Hauptbuch des Beinhauses | Libro mayor del osario | Grand livre de l'ossuaire | Benhusets liggare |  |  |  | Keeps the *Ledger* word of Iron Ledger |
| The Quiet Mass | Die stille Masse | La masa silenciosa | La masse silencieuse | Den tysta massan |  |  |  | *Mass*: body weight |
| The Sealed Docket | Die versiegelte Akte | El expediente sellado | Le dossier scellé | Den förseglade akten |  |  |  | |
| The Solvent Mark | Das solvente Mal | La marca solvente | La marque solvante | Det solventa märket |  |  |  | Pun on financial and chemical *solvent* |
| The Unguarded Glass | Das ungeschützte Glas | El cristal desprotegido | Le verre sans garde | Det obevakade glaset |  |  |  | |
| Threefold Bite | Dreifacher Biss | Mordisco triple | Morsure triple | Trefaldigt bett |  |  |  | |
| Understudy's Coat | Mantel der Zweitbesetzung | Abrigo del suplente | Manteau de la doublure | Inhopparens rock |  |  |  | |

## Reagents

| English | German | Spanish | French | Swedish | Chinese | Korean | Russian | Context |
|---|---|---|---|---|---|---|---|---|
| Absolving Tablet | Lossprechungstafel | Tablilla de absolución | Tablette d'absolution | Absolutionstavla |  |  |  | |
| Chaotic Blessing | Chaotischer Segen | Bendición caótica | Bénédiction chaotique | Kaotisk välsignelse |  |  |  | |
| Fractured Idol | Zerbrochenes Idol | Ídolo fracturado | Idole fracturée | Spräckt idol |  |  |  | |
| Lesser Barrier Brew | Schwacher Barrierentrank | Brebaje menor de barrera | Breuvage mineur de barrière | Mindre barriärbrygd |  |  |  | |
| Lesser Purging Brew | Schwacher Läuterungstrank | Brebaje menor de purga | Breuvage mineur de purge | Mindre reningsbrygd |  |  |  | |
| Lesser Restorative Brew | Schwacher Heiltrank | Brebaje menor reconstituyente | Breuvage mineur reconstituant | Mindre läkebrygd |  |  |  | |
| Lesser Tincture | Schwache Tinktur | Tintura menor | Teinture mineure | Mindre tinktur |  |  |  | |
| Mending Icon | Heilende Ikone | Icono sanador | Icône de guérison | Läkande ikon |  |  |  | |
| Pilgrim's Waystone | Wegstein des Pilgers | Piedra miliar del peregrino | Borne du pèlerin | Pilgrimens milstolpe |  |  |  | |
| Rewinding Cog | Rückdrehendes Zahnrad | Engranaje de retroceso | Rouage rembobineur | Återspolande kugghjul |  |  |  | |
| Second Wind Chime | Windspiel der zweiten Luft | Carillón del segundo aire | Carillon du second souffle | Vindspel för andra andningen |  |  |  | Each language's *second wind* idiom, kept with the wind chime |
| Sigil of {attribute} | {Attribut}-Sigille | Sigilo de {atributo} | Sigille de {attribut} | {Attribut}sigill |  |  |  | One per attribute, from the Attributes table; German adds the linking *s* where needed (*Angriffssigille*) |
| Thief's Regret | Reue des Diebes | Remordimiento del ladrón | Remords du voleur | Tjuvens ånger |  |  |  | |
| Unbinding Shard | Lösender Splitter | Esquirla liberadora | Éclat déliant | Lösgörande skärva |  |  |  | |
