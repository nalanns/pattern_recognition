# Project 4: Data Analysis and Pattern Recognition System

MATLAB implementation of the 10-task project outline, tested on the GTSRB traffic signs (43 classes, 39209 images).
Only the Image Processing Toolbox is needed (`imresize`, `rgb2gray`, `im2uint8`). All classifiers, LDA, k-means and backpropagation are written in this repository.

## Run

1. Put the GTSRB training images in `data/Train/` (class folders `0` ... `42`). If the folder is somewhere else, `main` asks for it once and remembers it in `data/dataset_path.txt`.
2. In MATLAB, go to this folder and run `main`.
3. The report with all figures opens in the browser: `results/report.html` (Turkish and English).

GUI: `addpath(genpath('src')); patternRecognitionApp`, then button 1, then button 2. **Load results** opens a `results.mat` made by `main`, so nothing has to be trained again.

Optional: with the official test set in `data/Test/` and `data/Test.csv` (or `data/official_test.zip`), `main` also measures the trained models on these 12630 images.

Tests only: `addpath(genpath('src')); addpath('tests'); runTests; runIntegrationTest`

`results/images_cache.mat` holds the loaded images; delete it after changing the dataset.

## Tasks

| Task | Where | What it does |
|---|---|---|
| 1 | `entropyAnalysis`, `plateauResolution` | Mean entropy at 4x4, 8x8, ... up to the original size. Selected: first resolution whose next doubling adds less than 0.1 bit. Images are never enlarged. |
| 2 | `dynamicRange` | Occupied bins and entropy per image for 256 ... 2 bins. Selected: smallest bin count that recognizes as well as 256 levels (one standard error). |
| 3 | `extractFeatures` | Mean of 4x4 (or finer) regions. |
| 4 | `rankFeatures` | 1NN accuracy of every feature alone, and mutual information. |
| 5 | `selectFeatures` | Accuracy for the top k features and for forward selection; smallest subset within one standard error of the best. |
| 6 | `src/pattern_recognition` | KNN with ordered search, Mahalanobis, linear SVM, Gaussian Naive Bayes, CNN. |
| 7 | `separability` | Share of distinct quantized vectors that belong to one class, with collision examples. |
| 8 | `gridSearch`, `gradientSearch` | Finer grids while the required accuracy is not reached; then region means of edge-direction maps, compressed with LDA. |
| 9 | `src/ui` | `patternRecognitionApp` and all figures (`figureCatalog`). |
| 10 | `finalReport`, `tests` | Report, CSV, unit tests, integration test. |

## Settings

Everything is in `src/interfaces/defaultOptions.m`. The interface between the modules is described in `docs/INTERFACE.md`.

## Rules that must stay

- The split is by track: all frames of one physical sign are in one subset. A random split puts nearly identical frames into training and test and makes the accuracy look higher than it is.
- The test set is not used for any choice (resolution, gray levels, features, parameters, epochs).
