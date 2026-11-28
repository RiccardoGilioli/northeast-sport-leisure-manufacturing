# Sport and leisure manufacturing in Italy's North-East

A firm-level picture of the North-East's manufacturing for sport and leisure (*Manifattura per lo sport e il tempo libero*, MSTL): which companies make up the sector, where they are, and how their revenues and margins changed between 2022 and 2024.

Analysis carried out during my internship at **Fondazione Nord Est**.

## What the analysis does

- **Defining the sector.** Firms are extracted by ATECO code and kept only if they were active at the time of extraction, have unconsolidated accounts, and report non-zero revenues in all three years from 2022 to 2024. Sectors that mix sport and non-sport products, such as footwear (ATECO 15.20.10) and apparel, are screened firm by firm. Only producers of sports footwear and sportswear are kept, and the inclusion and exclusion choices are documented in `Code/markdown.Rmd`.
- **Performance.** The analysis covers the distribution of revenues and of EBITDA/sales by year and by quantile, and the sector's composition and aggregate balance sheets by ATECO code.
- **Geography.** Firms are counted by region and province, and registered offices are geocoded with OpenStreetMap through `tidygeocoder` to map where the companies are located. Treviso and Vicenza alone host more than half of the firms.

<p align="center"><img src="Plot/V2 Localizzazione imprese.png" width="600" alt="Location of sport and leisure manufacturers in the North-East"></p>

## Repository structure

```
├── Code/
│   ├── markdown.Rmd     # main notebook: cleaning, sector selection, analysis, plots
│   ├── script 1.R       # first version of the cleaning script
│   └── posizione.R      # geocoding of registered offices
├── Plot/                # charts and maps (aggregate results only)
└── Analisi mstl.Rproj
```

## Data

The analysis uses firm-level balance-sheet data (company names, tax codes, addresses and financial statements) extracted from a commercial company database. **That data is licensed and covers individual companies, so it is not included in this repository.** The `data/` folder is excluded through `.gitignore`. The code expects it at `data/1603 mstl.xls`.

## Author

Riccardo Gilioli
