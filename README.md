# Project 4: Data Analysis and Pattern Recognition System

MATLAB implementation of the 10-task project outline. Requires the Image Processing Toolbox (`imresize`, `rgb2gray`, `im2uint8`).

## Run

1. Put the GTSRB training images in `data/Train/` (class subfolders `0` ... `42`). If the folder is not there, `main` asks for it.
2. In MATLAB, go to this folder and run `main`.
3. Figures, `report.txt`, `methods.csv` and `results.mat` are written to `results/`.

GUI: `addpath(genpath('src')); patternRecognitionApp`

- Run data analysis, then train one method or all methods.
- Save results writes `results.mat`; Load results opens a `results.mat` from `main` or from the GUI, so results trained on another computer can be viewed without training.

Tests only: `addpath(genpath('src')); addpath('tests'); runTests`

Loaded images are cached in `results/images_cache.mat`; delete it after changing the dataset.

## Structure

| Folder | Contents | Tasks |
|---|---|---|
| `src/data_analysis` | loading, track-based train/validation/test split, entropy, dynamic range, region-mean features, ranking, selection, separability, grid search | 1-5, 7, 8 |
| `src/pattern_recognition` | KNN (accelerated + brute force), Mahalanobis, SVM, Naive Bayes, CNN with backpropagation | 6 |
| `src/ui` | plots, CNN drawing, `patternRecognitionApp` | 9 |
| `tests` | unit tests | 10 |
| `src/finalReport.m` | report and CSV | 10 |

## Interface contract

- Images: cell array of grayscale matrices; after Tasks 1-2 all are `R x R`, values `0 ... B-1`.
- Labels `y`: N x 1 integers `1 ... C`, same order as images; `classNames{c}` is the folder name.
- Split: `split.train`, `split.val`, `split.test` index vectors; whole tracks go to one subset.
- Features `X`: N x d; CNN input `T`: R x R x 1 x N.
- Every method: `model = train(Xtr, ytr, Xva, yva, params)`, `yhat = predict(model, X)` (see `getMethod.m`).

## Settings

Task 1 picks the first resolution whose next doubling adds less than half the entropy gain of the previous doubling. After Task 2, each image is standardized (zero mean, unit variance) before feature extraction and CNN training.

`src/defaultOptions.m`: data folder, split ratios, seed, grid sizes, `requiredAccuracy` (empty = data-driven), methods, CNN layers (`'conv 8 3, pool 2, fc 64'`) and epochs.
