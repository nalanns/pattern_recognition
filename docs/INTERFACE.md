# Interface contract

`N` images, `C` classes, `R` = resolution chosen in Task 1, `B` = gray levels chosen in Task 2. The sample order is the same everywhere.

| Name | Format |
|---|---|
| `A.y` | N x 1, class index 1 ... C |
| `A.classNames{c}`, `A.labels{c}` | folder name, readable name; classes are in numeric order |
| `A.split.train`, `.val`, `.test` | index vectors; a track is never divided |
| `A.images` | R x R x N `uint8`, values 0 ... B-1 |
| `A.grids(g)` | one region grid: `F` (N x G^2), `rank`, `sel`, `sep`, `sepAll`; `A.chosen` is the selected one |
| `A.X` | N x d, selected region means (feature set `regionMeans`) |
| `A.grad.X` | N x (C-1), gradient region means after LDA (feature set `gradientLDA`) |

`methodInput(A, input, featureSet, idx)` returns the input of a method. Images are normalized (zero mean, unit variance) there, R x R x 1 x N.

Every method has the same two functions, see `getMethod.m`:

    model = train(Xtr, ytr, Xva, yva, params)
    yhat  = predict(model, X)

Result of one method (`runMethod`): `name`, `features`, `params`, `valAcc`, `testAcc`, `trainTime`, `predictTime`, `confusion` (rows = true class), `yhat` (same order as `A.split.test`), `model`.

A new figure is one line in `figureCatalog.m`; the report and the GUI menu then show it.
