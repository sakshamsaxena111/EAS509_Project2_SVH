# Data sources

UCI Bike Sharing Dataset, Hadi Fanaee-T (2013), DOI: 10.24432/C5W894.
Official dataset: https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset
Official ZIP: https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip

train_selection.csv contains dteday and cnt only. Jan 1-Nov 6 2011: prior Stage 1 training CSV. Nov 7 2011-Jan 29 2012: 84 dated counts transcribed from the following public copy of UCI day.csv:
https://raw.githubusercontent.com/danwild/bike-share-prediction/master/Bike-Sharing-Dataset/day.csv

The official download was unavailable when this package was prepared. Check the included counts against the official file before freeze. The calibration command automatically checks all first 394 values against the official file supplied by the team or downloaded from UCI. It reads through row 618 only. Do not use final outcomes until after the freeze.
