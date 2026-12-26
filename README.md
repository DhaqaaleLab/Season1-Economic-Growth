# Episode 1: Why are some countries rich and others poor?

**Qaybta 1aad: Maxay waddamada qaar u yihiin hodan, qaarna faqiir?**

📺 Watch the video: [Why are some countries rich and others poor?](https://youtu.be/Ylmb3audaL4)

## Files

| Folder | What is inside |
|--------|----------------|
| `dofiles/ep01_income_differences.do` | Main lab: income gaps across countries, Figures 1–5 (Penn World Table) |
| `dofiles/ep01_somalia_data.do` | Extra: Somalia vs its neighbours, Figure 6 (World Bank data, needs internet) |
| `figures/` | The figures used in the video |
| `slides/` | Lecture slides (PDF) |
| `data/` | Put the data files here (see below) |

## Data you need

1. Go to https://www.rug.nl/ggdc/productivity/pwt/ and download **PWT 11.0 in Stata format**.
2. Save it in the `data` folder with the name `pwt110.dta`.
3. The Somalia do-file downloads World Bank data by itself (internet needed).

## Run

1. Open `dofiles/ep01_income_differences.do` in Stata.
2. Change the `cd` line to your own `ep01` folder.
3. Run the whole file. Figures are saved in `figures/`.

Each block of the do-file has a short note saying what it does and what result to expect.
