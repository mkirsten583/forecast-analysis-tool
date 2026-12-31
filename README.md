# Forecast Analysis Tool

Single-page browser tool: add a forecast workbook, review a draft report, sign it off.

- Data and files: Supabase (private, sign-in required)
- Backup and restore: OneDrive, `marc.kirsten/Browser Tools/Forecast Analysis Tool/Backup`
- Hosting: GitHub Pages
- Analysis: Python running in the browser. No AI API is used.

## Set up (once)
1. Public repository `forecast-analysis-tool` holds `index.html`, `README.md`, `forecast-setup.sql`, `icon-180.png`.
2. Settings > Pages > Deploy from a branch > `main` / root.
3. In the Azure app registration used by the other Browser Tools, add the single-page application redirect URI `https://mkirsten583.github.io/forecast-analysis-tool/`.
4. Open the page, sign in, and load `ib_setup.json`.

**Do not add `ib_setup.json`, workbooks or reports to the repository.** The repository is public.
