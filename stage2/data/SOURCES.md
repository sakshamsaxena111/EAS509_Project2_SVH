# Data sources

UCI Bike Sharing Dataset — Hadi Fanaee-T (2013). DOI: 10.24432/C5W894.

- Dataset page: https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset
- Official archive: https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip
- Public copy used for selection counts: https://raw.githubusercontent.com/danwild/bike-share-prediction/master/Bike-Sharing-Dataset/day.csv

`train_selection.csv` contains `dteday` (date) and `cnt` (total daily rentals). The first 310 observations (January 1–November 6, 2011) come from the Stage 1 training CSV. The remaining 84 observations (November 7, 2011–January 29, 2012) were transcribed from the public copy listed above.

Verification against the official UCI archive is pending. The calibration script checks all first 394 dates and counts against the official `day.csv` and reads only the first 618 observations, ending September 9, 2012. Final evaluation observations are not part of the Stage 2 data file.
