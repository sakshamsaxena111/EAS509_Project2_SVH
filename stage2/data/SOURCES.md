# Data sources

UCI Bike Sharing Dataset — Hadi Fanaee-T (2013). DOI: 10.24432/C5W894.

- Dataset page: https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset
- Official archive: https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip
- Public copy used for selection counts: https://raw.githubusercontent.com/danwild/bike-share-prediction/master/Bike-Sharing-Dataset/day.csv

`train_selection.csv` contains `dteday` (date) and `cnt` (total daily rentals). The first 310 observations (January 1–November 6, 2011) come from the Stage 1 training CSV. The remaining 84 observations (November 7, 2011–January 29, 2012) were transcribed from the public copy listed above.

During Stage 2, we downloaded the official UCI dataset and checked the first 394 daily observations against our training and selection data. All dates and rental counts matched. Our development dataset contains 618 daily observations from January 1, 2011, to September 9, 2012. We kept the final evaluation period separate and did not use it during model selection or calibration.
