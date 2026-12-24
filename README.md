# ELT proces datasetu Olist (elektronika a IT) pomocou PostgreSQL a DBT

Tento repozitár obsahuje implementáciu ELT procesu s využitím PostgreSQL a DBT, ktorej výsledkom je dátový sklad postavený na architektúre Star Schema. Projekt spracováva dáta z e-commerce platformy **Olist** so zameraním na segment spotrebnej elektroniky a IT produktov. Výsledný analytický model umožňuje sledovať vývoj predajov v čase a vykonávať multidimenzionálnu analýzu kľúčových obchodných metrík.

---

## 1. Úvod a popis zdrojových dát

Dataset Olist zachytáva reálne transakcie brazílskeho online trhoviska, vrátane údajov o zákazníkoch, predajcoch, produktoch, objednávkach, platbách a doručení. V rámci tohto projektu je dátový model vyfiltrovaný na 6 technologických kategórií (`computers_accessories`, `electronics`, `telephony`, `consoles_games`, `audio`, `tablets_printing_image`). Cieľom analýzy je preskúmať:

* sezónnosť a vývoj tržieb v čase,
* výkonnosť jednotlivých kategórií elektroniky a IT produktov,
* preferované platobné metódy a využívanie splátok,
* geografické rozloženie objednávok a čas doručenia podľa štátov,
* nákupné správanie zákazníkov podľa dennej doby a typu dňa (pracovný deň / víkend).

Zdrojové dáta pochádzajú z verejného datasetu [Olist Brazilian E-Commerce na Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) a pozostávajú zo siedmich CSV tabuliek:


* `customers` – údaje o zákazníkoch, ich meste a štáte,
* `sellers` – údaje o predajcoch a ich lokalite,
* `category_translation` – mapovanie názvov kategórií z portugalčiny do angličtiny,
* `products` – katalóg produktov vrátane kategórie a fyzických parametrov,
* `orders` – informácie o objednávkach, ich stave a časových značkách doručenia,
* `order_items` – položky objednávok s cenou produktu a cenou dopravy,
* `order_payments` – detaily o platbách, použitých metódach a počte splátok.

Cieľom ELT procesu bolo tieto surové dáta načítať do databázy, vyčistiť ich, vyfiltrovať relevantný segment a pretransformovať ich do štruktúry vhodnej pre analytické dotazy a vizualizáciu.

---

### 1.1 Dátová architektúra

#### ERD diagram

Zdrojové dáta v surovej vrstve (`dbt_bronze`) sú usporiadané v relačnom modeli, ktorý je znázornený na entitno-relačnom diagrame (ERD):

![Entitno-relačná schéma Olist (vrstva dbt_bronze)](olist_tech_dbt/images/erd_source.png)
*Obrázok 1: Entitno-relačná schéma zdrojových dát Olist (vrstva `dbt_bronze`)*

---

## 2. Dimenzionálny model

V rámci analytickej vrstvy (`dbt_gold`) bola navrhnutá **schéma hviezdy (Star Schema)** podľa Kimballovej metodológie. Ústredným prvkom modelu je faktová tabuľka `fact_sales`, ktorá zachytáva jednotlivé položky objednávok elektroniky a IT produktov spolu s hlavnými finančnými a logistickými metrikami (vrátane analytických oknových funkcií `customer_order_seq` a `category_cumulative_revenue`).

Faktová tabuľka je prepojená s nasledujúcimi 6 dimenziami:

* **`dim_customer`** (SCD Typ 1) – obsahuje údaje o zákazníkoch (identifikátor, mesto, štát).
* **`dim_seller`** (SCD Typ 1) – obsahuje údaje o predajcoch (identifikátor, mesto, štát).
* **`dim_product`** (SCD Typ 1) – obsahuje katalóg vyfiltrovaných produktov z kategórií elektroniky a IT (názov kategórie v angličtine a fyzické parametre produktu).
* **`dim_payment`** (SCD Typ 1) – obsahuje agregované informácie o platbe na úrovni objednávky (hlavná platobná metóda, maximálny počet splátok a celková uhradená suma).
* **`dim_date`** (SCD Typ 0) – obsahuje kalendárne atribúty dátumu objednávky (rok, štvrťrok, mesiac, deň v týždni, príznak víkendu).
* **`dim_time`** (SCD Typ 0) – obsahuje podrobné časové údaje po minútach (hodina, minúta, časť dňa – *Morning, Afternoon, Evening, Night*).

V projekte je využitá štvorvrstvová Medallion architektúra: **Bronze (`dbt_bronze`) → Silver (`dbt_silver`) → Gold (`dbt_gold`) → Reporting (`dbt_reporting`)**.

Štruktúra hviezdicového modelu je znázornená na diagrame nižšie:

![Hviezdicová schéma Olist (vrstva dbt_gold)](olist_tech_dbt/images/star_schema.png)
*Obrázok 2: Dimenzionálny model – schéma hviezdy (`dbt_gold`)*

---

## 3. ELT proces pomocou DBT

Samotný ELT proces pozostáva z troch po sebe nadväzujúcich krokov: `extrahovanie (Extract)`, `načítanie (Load)` a `transformácia (Transform)`. Zdrojové súbory sú najprv nahraté do surovej vrstvy (`dbt_bronze`) v PostgreSQL a následne sa pomocou nástroja **DBT** postupne čistia, prepájajú a transformujú do hviezdicovej schémy určenej na analytické dotazy a vizualizáciu. Štruktúra vytvoreného DBT projektu vyzerá nasledovne:

```text
olist_tech_dbt/
├── dbt_project.yml              # hlavný konfiguračný súbor projektu a materializácií
├── analyses/
│   └── analytic_queries.sql     # SQL dotazy spúšťané v pgAdmin pre vizualizácie
├── images/                      # exportované grafy z pgAdmin a diagramy (ERD, Star Schema, DAG)
├── ingestion/
│   ├── data/                    # zdrojové CSV súbory datasetu Olist
│   └── ingestion.sql            # SQL skript na vytvorenie schémy dbt_bronze a import dát (\COPY)
└── models/                      # SQL modely pre vrstvy Silver, Gold a Reporting
    ├── sources.yml              # definícia zdrojových tabuliek zo schémy dbt_bronze
    ├── schema.yml               # konfiguračný súbor pre testy kvality dát a popisy modelov
    ├── staging/                 # vrstva Silver – čistenie, filtrovanie a preklad kategórií
    ├── marts/                   # vrstva Gold – 6 dimenzií a faktová tabuľka fact_sales
    └── reporting/               # vrstva Reporting – 5 analytických pohľadov (VIEW)
```

---

### 3.1 Extract (Extrahovanie dát)

Zdrojové dáta vo formáte `.csv` boli stiahnuté z datasetu Olist a umiestnené do priečinka `ingestion/data/`. Ide o sedem súborov (`customers.csv`, `sellers.csv`, `category_translation.csv`, `products.csv`, `orders.csv`, `order_items.csv`, `order_payments.csv`) s hlavičkovým riadkom, kde sú jednotlivé stĺpce oddelené čiarkou (`,`).

---

### 3.2 Load (Načítanie dát)

Zdrojové CSV súbory boli nahraté do databázy PostgreSQL s názvom `olist_tech_dbt` prostredníctvom SQL skriptu `ingestion/ingestion.sql`. Skript vytvorí schému `dbt_bronze`, zdefinuje štruktúru siedmich tabuliek a naplní ich dátami pomocou klientskeho príkazu `\COPY`. Pre každú tabuľku sa používa rovnaký postup načítania:

```sql
\COPY dbt_bronze.products FROM 'data/products.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
```

Skript bol spustený cez `psql` priamo z priečinka `ingestion/`:

```bash
psql -h localhost -U eugenius -d olist_tech_dbt -f ingestion.sql
```

Pri vytváraní tabuliek sú použité dátové typy zodpovedajúce obsahu CSV súborov, napríklad `VARCHAR`, `INT`, `TIMESTAMP` a pre cenové stĺpce `NUMERIC(10, 2)`. Každá tabuľka je pred vytvorením odstránená príkazom `DROP TABLE IF EXISTS ... CASCADE`, čo zabezpečuje jednorazové, opakovane spustiteľné načítanie (full load) celej surovej vrstvy bez vzniku duplicitných záznamov.

---

### 3.3 Transform (Transformácia dát)

V tejto fáze dochádza k čisteniu, štandardizácii, filtrovaniu a spájaniu údajov zo surovej vrstvy (`dbt_bronze`). Výsledkom je analyticky pripravený dimenzionálny model (hviezda), ktorý umožňuje efektívne vyhodnocovanie predaja elektroniky a IT produktov.

#### 3.3.1 Silver vrstva

Vrstva Silver (`models/staging/`) obsahuje 6 staging modelov, ktoré sú v `dbt_project.yml` materializované ako `view`. Ich úlohou je pripraviť surové dáta pre analytickú vrstvu – zjednocujú názvy stĺpcov, odstraňujú nadbytočné medzery (`TRIM`), zjednocujú formátovanie miest (`INITCAP`), prekladajú názvy kategórií z portugalčiny do angličtiny a filtrujú katalóg produktov iba na šesť sledovaných kategórií elektroniky a IT.

Príklad kódu (`models/staging/stg_customers.sql`):

```sql
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    INITCAP(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM {{ source('bronze', 'customers') }}
```

#### 3.3.2 Gold vrstva

Priečinok `models/marts/` tvorí analytické jadro dátového skladu a zahŕňa **6 dimenzií** a **faktovú tabuľku `fact_sales`**. Všetky modely tejto vrstvy sú materializované ako `table`, takže pri každom spustení `dbt build` sa kompletne prebudujú z aktuálnych dát bez vytvárania duplicitných záznamov.

Dimenzie `dim_customer`, `dim_seller`, `dim_product` a `dim_payment` dopĺňajú popisný kontext a sú navrhnuté ako **SCD Typ 1** (uchovávajú aktuálny stav záznamov).

Príklad kódu (`models/marts/dim_product.sql`):

```sql
SELECT
    product_id,
    category_name_english,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM {{ ref('stg_products') }}
```

Kalendárna dimenzia `dim_date` a časová dimenzia `dim_time` sú klasifikované ako **SCD Typ 0**, pretože dátumy a minútové intervaly dňa predstavujú statické, nemenné atribúty. V prípade potreby sledovať historické zmeny odvodených príznakov (napr. zmeny sviatkov) by bolo možné klasifikáciu prehodnotiť na SCD Typ 1 alebo 2. Dimenzia `dim_date` sa generuje dynamicky cez `GENERATE_SERIES` na základe rozsahu objednávok a okrem dňa, mesiaca a roka obsahuje aj štvrťrok, deň v týždni a príznak víkendu (`is_weekend`).

Príklad kódu (`models/marts/dim_date.sql`):

```sql
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT AS date_id,
    d::DATE AS full_date,
    EXTRACT(year FROM d)::INT AS year,
    EXTRACT(quarter FROM d)::INT AS quarter,
    EXTRACT(month FROM d)::INT AS month,
    EXTRACT(day FROM d)::INT AS day,
    EXTRACT(isodow FROM d)::INT AS day_of_week,
    CASE WHEN EXTRACT(isodow FROM d) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend
FROM GENERATE_SERIES(
    (SELECT MIN(order_purchase_timestamp)::DATE FROM {{ ref('stg_orders') }}),
    (SELECT MAX(order_purchase_timestamp)::DATE FROM {{ ref('stg_orders') }}),
    INTERVAL '1 day'
) AS gs(d)
```

Faktová tabuľka `fact_sales` prepája položky objednávok s jednotlivými dimenziami a obsahuje kľúčové finančné a logistické metriky (`price`, `freight_value`, `total_item_value`, `delivery_days`). Zároveň sú v nej implementované dve analytické oknové funkcie:
* `customer_order_seq` (`ROW_NUMBER()`) – určuje poradové číslo nákupu daného zákazníka,
* `category_cumulative_revenue` (`SUM(...) OVER`) – počíta kumulatívne tržby v rámci každej kategórie v čase.

Príklad kódu (`models/marts/fact_sales.sql`):

```sql
SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    o.customer_id,
    oi.seller_id,
    o.order_id AS payment_order_id,
    TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')::INT AS date_id,
    TO_CHAR(o.order_purchase_timestamp, 'HH24MI')::INT AS time_id,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0 AS delivery_days,
    ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_purchase_timestamp) AS customer_order_seq,
    SUM(oi.price) OVER (PARTITION BY p.category_name_english ORDER BY o.order_purchase_timestamp) AS category_cumulative_revenue
FROM {{ ref('stg_order_items') }} oi
JOIN {{ ref('stg_orders') }} o ON oi.order_id = o.order_id
JOIN {{ ref('dim_product') }} p ON oi.product_id = p.product_id
```

---

### 3.4 Spúšťanie DBT a dátové testy

Príkazy DBT boli spúšťané z koreňového priečinka projektu `olist_tech_dbt` vo vlastnom Anaconda prostredí (`olist_dbt`) pre databázu PostgreSQL `olist_tech_dbt`:

```bash
conda activate olist_dbt
dbt debug      # overenie konfigurácie a pripojenia k databáze
dbt build      # vytvorenie všetkých modelov + spustenie definovaných testov
dbt test       # spustenie iba dátových testov bez prebudovania modelov
```

V súbore `dbt_project.yml` sú modely `staging` materializované ako `view`, `marts` ako `table` a `reporting` ako `view`. Príkaz `dbt build` automaticky vyrieši poradie závislostí medzi vrstvami a pri opakovanom spustení prepočíta tabuľkové modely v Gold vrstve bez vytvárania duplicít.

Na overenie kvality dát a referenčnej integrity hviezdicovej schémy boli v súbore `models/schema.yml` definované automatické testy (`unique`, `not_null`, `relationships`). Tieto testy kontrolujú integritu na úrovni DBT a nevytvárajú fyzické obmedzenia `PRIMARY KEY` alebo `FOREIGN KEY` priamo v PostgreSQL.

Príklad definície testov v `models/schema.yml`:

```yaml
version: 2

models:
  - name: dim_product
    description: "Dimenzia produktov (SCD Typ 1)."
    columns:
      - name: product_id
        data_tests:
          - unique
          - not_null

  - name: fact_sales
    description: "Faktová tabuľka predaja elektroniky a IT produktov."
    columns:
      - name: order_id
        data_tests:
          - not_null
      - name: product_id
        data_tests:
          - not_null
          - relationships:
              arguments:
                to: ref('dim_product')
                field: product_id
```

---

### 3.5 Graf závislostí a dbt dokumentácia

Interaktívna dokumentácia k celému projektu DBT bola vygenerovaná a spustená lokálne pomocou príkazov:

```bash
dbt docs generate
dbt docs serve
```

Graf závislostí (Lineage Graph) prehľadne zobrazuje pôvod dát a prepojenia medzi jednotlivými modelmi naprieč všetkými vrstvami architektúry – od surových zdrojových tabuliek (`dbt_bronze`), cez staging modely (`dbt_silver`), dimenzie a faktovú tabuľku (`dbt_gold`), až po analytické pohľady (`dbt_reporting`).

![Graf závislostí (dbt Lineage DAG)](olist_tech_dbt/images/dbt-dag.png)
*Obrázok 3: Graf závislostí (Lineage Graph) pre implementovaný projekt*

---

## 4. Analytické reporty a vizualizácia dát v pgAdmin

V rámci projektu bolo implementovaných päť dbt reportingových modelov v priečinku `models/reporting/`, ktoré sa pri spustení `dbt build` materializujú ako databázové pohľady (`VIEW`) v schéme `dbt_reporting`. Jednotlivé dotazy boli spustené v **Query Tool** v prostredí pgAdmin, následne vizualizované pomocou nástroja **Graph Visualiser** a vyexportované ako obrázky do priečinka `images/`.

### Graf 1: Mesačný vývoj tržieb a sezónnosť (`rpt_monthly_sales`)

Táto vizualizácia sleduje vývoj celkových tržieb a počtu objednávok v jednotlivých mesiacoch. Z grafu je viditeľný stabilný rast od začiatku roka 2017, výrazný sezónny nárast v novembri 2017 (efekt Black Friday) s miernym poklesom v decembri a dosiahnutie maxima tržieb vo februári až marci 2018 (približne 140–150 tis.), po ktorom sa mesačné tržby stabilizovali na úrovni 80–100 tis.

```sql
SELECT year_month, total_revenue, total_orders
FROM dbt_reporting.rpt_monthly_sales
ORDER BY year, month;
```

![Mesačný vývoj tržieb](olist_tech_dbt/images/chart_monthly_sales.png)
*Obrázok 4: Vývoj tržieb elektroniky a IT produktov podľa mesiacov*

---

### Graf 2: Výkonnosť kategórií elektroniky a IT (`rpt_category_performance`)

Tento report porovnáva šesť sledovaných technologických kategórií na základe celkových tržieb, počtu predaných položiek a ich podielu na celkovom obrate. Umožňuje identifikovať najziskovejšie segmenty sortimentu.

```sql
SELECT category_name_english, total_revenue
FROM dbt_reporting.rpt_category_performance
ORDER BY total_revenue DESC;
```
Z výsledkov vyplýva, že najväčší podiel na celkových tržbách v segmente elektroniky generujú hlavné kategórie počítačového príslušenstva a elektroniky (computers_accessories, electronics), zatiaľ čo špecializované kategórie tvoria menšiu časť obratu.

![Výkonnosť kategórií](olist_tech_dbt/images/chart_category_performance.png)
*Obrázok 5: Celkové tržby podľa kategórií elektroniky a IT*

---

### Graf 3: Popularita platobných metód (`rpt_payment_methods`)

Vizualizácia zobrazuje rozdelenie objednávok podľa primárnej platobnej metódy. Report zároveň umožňuje sledovať priemernú hodnotu objednávky a priemerný počet splátok pri jednotlivých spôsoboch úhrady.

```sql
SELECT primary_payment_type, total_orders
FROM dbt_reporting.rpt_payment_methods
ORDER BY total_orders DESC;
```
Z grafu je zrejmé, že zákazníci pri nákupe elektroniky výrazne uprednostňujú platbu kreditnou kartou (credit_card), pričom možnosť rozdelenia platby na splátky sa aktívne využíva najmä pri drahších produktoch.

![Platobné metódy](olist_tech_dbt/images/chart_payment_methods.png)
*Obrázok 6: Rozdelenie objednávok podľa platobnej metódy*

---

### Graf 4: Geografické rozloženie objednávok a doručenie (`rpt_state_delivery_performance`)

Tento pohľad analyzuje desať brazílskych štátov s najvyšším počtom objednávok a zároveň hodnotí priemerné náklady na dopravu a priemerný čas doručenia v dňoch.

```sql
SELECT customer_state, total_orders, avg_delivery_days
FROM dbt_reporting.rpt_state_delivery_performance
ORDER BY total_orders DESC
LIMIT 10;
```
Najväčší objem objednávok pochádza z ekonomicky najsilnejších štátov na čele so São Paulom (SP), kde je zároveň najnižšia priemerná doba aj cena doručenia v porovnaní so vzdialenejšími regiónmi.

![Top 10 štátov podľa objednávok](olist_tech_dbt/images/chart_state_delivery.png)
*Obrázok 7: Top 10 štátov podľa počtu objednávok*

---

### Graf 5: Nákupná aktivita podľa dennej doby (`rpt_sales_by_part_of_day`)

Vizualizácia ukazuje, v ktorých častiach dňa (*Morning, Afternoon, Evening, Night*) a v aký typ dňa (pracovný deň vs. víkend) zákazníci najčastejšie vytvárajú objednávky.

```sql
SELECT part_of_day || ' (' || day_type || ')' AS period, total_orders
FROM dbt_reporting.rpt_sales_by_part_of_day
ORDER BY
    CASE part_of_day
        WHEN 'Morning' THEN 1
        WHEN 'Afternoon' THEN 2
        WHEN 'Evening' THEN 3
        ELSE 4
    END,
    day_type;
```
Nákupná aktivita dosahuje najvyššie hodnoty počas pracovných dní v popoludňajších a večerných hodinách (Afternoon, Evening), zatiaľ čo počas noci a cez víkendy je počet vytvorených objednávok viditeľne nižší.

![Aktivita podľa dennej doby](olist_tech_dbt/images/chart_part_of_day.png)
*Obrázok 8: Počet objednávok podľa časti dňa a typu dňa*

---

## 5. Vyhlásenie o používaní AI pri vytváraní projektu

Pri vypracovaní tohto projektu bol využitý nástroj generatívnej umelej inteligencie (**Gemini Helium**) ako pomocný asistent na:
* návrh DDL modelov na základe navrhnutej hviezdicovej schémy (Star Schema),
* kontrolu a overovanie jednotlivých fáz ELT procesu (Bronze, Silver, Gold, Reporting),
* konzultáciu, optimalizáciu a ladenie SQL dotazov a analytických pohľadov.

Všetky vygenerované a upravené časti kódu boli následne manuálne skontrolované, spustené a otestované v lokálnom prostredí PostgreSQL a dbt.

---

**Autor:** Evgenii Kabatin
