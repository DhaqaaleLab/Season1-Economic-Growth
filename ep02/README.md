# Episode 2: Measuring Growth – The Power of Compounding

**Qaybta 2aad: Cabbirka kobaca – awoodda isku-darka (compounding)**

📺 📺 Video: https://youtu.be/937Mkj1VrPI

## Files

| Folder | What is inside |
|--------|----------------|
| `dofiles/ep02_measuring_growth.do` | The Stata lab: compounding, exact vs log growth, rgdpna vs rgdpe, average growth and the rule of 70, persistence, Somalia (6 figures) |
| `figures/` | The figures used in the video |
| `slides/` | Lecture slides (PDF) |
| `data/` | Data files (see below) |

## Data you need

1. Download **Penn World Table 11.0 in Stata format** from https://www.rug.nl/ggdc/productivity/pwt/ and save it in `data` as `pwt110.dta`.
2. `data/wdi_somalia_neighbours.dta` (World Bank WDI, Somalia and neighbours) is included. You can also recreate it with the Episode 1 do-file `ep01_somalia_data.do`.

## Run

1. Open `dofiles/ep02_measuring_growth.do` in Stata and change the `cd` line to your own `ep02` folder.
2. Run the whole file (6 figures are saved in `figures/`).
3. To run part of the file, highlight a **whole section** (from one `*---` header to the next) and press Ctrl+D. Sections that start with `preserve` must be run from `preserve` to `restore` in one go.

Each block of the do-file has a short note saying what it does and what result to expect.
