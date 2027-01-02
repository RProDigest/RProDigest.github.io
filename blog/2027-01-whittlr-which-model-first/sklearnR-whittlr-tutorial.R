# Machine learning in R with sklearnR and whittlr: beginner to advanced
# Mubanga Nsofu
#
# Every example in the slides, in order, then the answers to the exercises.
# Run it from top to bottom: later parts use objects made earlier.

# install.packages(
#   c("remotes", "tidyverse", "palmerpenguins", "e1071")
# )
# remotes::install_github("RProDigest/sklearnR")
# remotes::install_github("RProDigest/whittlr")

# ---- setup
library(tidyverse)
library(palmerpenguins)
library(sklearnR)
library(whittlr)

# ==== Beginner ==============================================================

# ---- data
birds <- penguins |>
  select(species, bill_length_mm:body_mass_g) |>
  drop_na()

birds |> count(species)

# ---- split
X <- birds |> select(-species)
y <- birds |> pull(species)

split <- train_test_split(
  X, y, test_size = 0.25, random_state = 42
)

nrow(split$X_train)
nrow(split$X_test)

# ---- first_model
model <- KNeighborsClassifier$new(n_neighbors = 5)

model$fit(split$X_train, split$y_train)

model$predict(split$X_test) |> head(4)
model$score(split$X_test, split$y_test)

# ---- confusion
pred <- model$predict(split$X_test)

confusion_matrix(split$y_test, pred)

# ---- report
classification_report(split$y_test, pred) |>
  round(2)

# ---- scaler
scaler <- StandardScaler$new()
scaler$fit(split$X_train)

scaler$mean_ |> round(1)
scaler$scale_ |> round(1)

# ---- scaled
Z_train <- scaler$transform(split$X_train)
Z_test  <- scaler$transform(split$X_test)

model$fit(Z_train, split$y_train)
model$score(Z_test, split$y_test)

# ==== Intermediate ==========================================================

# ---- cv
raw <- KNeighborsClassifier$new(n_neighbors = 5)

cross_val_score(
  raw, split$X_train, split$y_train, cv = 5
) |>
  round(2)

# ---- pipeline
scaled <- Pipeline$new(list(
  scale = StandardScaler$new(),
  knn   = KNeighborsClassifier$new(n_neighbors = 5)
))

cross_val_score(
  scaled, split$X_train, split$y_train, cv = 5
) |>
  round(2)

# ---- mixed_data
sexed <- penguins |>
  drop_na(sex) |>
  select(-year)

X <- sexed |> select(-sex)
y <- sexed |> pull(sex)

split <- train_test_split(
  X, y, test_size = 0.25, random_state = 42
)

# ---- columns
numbers <- make_column_selector(dtype_include = "numeric")
labels  <- make_column_selector(dtype_include = "categorical")

model <- Pipeline$new(list(
  prep = ColumnTransformer$new(list(
    list("num", StandardScaler$new(), numbers),
    list("cat", OneHotEncoder$new(), labels)
  )),
  classify = LogisticRegression$new()
))

model$fit(split$X_train, split$y_train)
model$steps_$prep$get_feature_names_out()

# ---- grid
folds <- StratifiedKFold$new(
  5, shuffle = TRUE, random_state = 42
)

search <- GridSearchCV$new(
  model, list(classify__C = 10^(-3:3)), cv = folds
)
search$fit(split$X_train, split$y_train)

search$best_params_$classify__C
search$best_score_ |> round(3)

# ---- grid_table
broom::tidy(search) |>
  select(param_classify__C, mean_test_score, std_test_score) |>
  mutate(across(ends_with("score"), \(x) round(x, 3)))

# ---- r_tools
best <- search$best_estimator_

broom::tidy(best$steps_$classify) |>
  slice_max(abs(estimate), n = 4)

# ---- swap
svc <- model$clone()
svc$set_params(classify = SVC$new())

cross_val_score(
  svc, split$X_train, split$y_train, cv = folds
) |>
  mean() |>
  round(3)

# ==== Advanced ==============================================================

# ---- screen
screen <- LazyClassifier$new(cv = folds, random_state = 42)

screen$fit(split$X_train, split$y_train)

leaderboard(screen, n = 5) |>
  select(model, score = balanced_accuracy, near_best)

# ---- near
leaderboard(screen) |>
  count(near_best)

# ---- quick
leaderboard(screen) |>
  filter(near_best) |>
  arrange(seconds) |>
  select(rank, model, score = balanced_accuracy,
         seconds) |>
  head(5)

# ---- failures
screen$failures_ |>
  as_tibble() |>
  pull(model)

# ---- tune
svc <- whittle(screen, n = 15)$SVC

tuned <- GridSearchCV$new(
  svc,
  list(model__C = c(0.1, 1, 10, 100),
       model__gamma = c(0.001, 0.01, 0.1, 1)),
  cv = folds
)
tuned$fit(split$X_train, split$y_train)

tuned$best_params_ |> unlist()
tuned$best_score_ |> round(3)

# ---- holdout
holdout_scores(
  screen, split$X_test, split$y_test, n = 3
) |>
  select(model, accuracy)

tuned$score(split$X_test, split$y_test)

# ---- groups
plants <- as_tibble(CO2) |>
  mutate(Plant = as.character(Plant))
X <- plants |> select(Plant, Type, Treatment, conc)
y <- plants |> pull(uptake)

forest <- LazyRegressor$new(
  cv = 4, models = "RandomForestRegressor",
  random_state = 42
)

forest$fit(X, y)
leaderboard(forest, n = 1)$r2 |> round(2)

forest$fit(X, y, groups = plants$Plant)
leaderboard(forest, n = 1)$r2 |> round(2)

# ---- time
TimeSeriesSplit$new(n_splits = 3)$split(1:8) |>
  map_chr(\(fold) str_c(
    "train ", str_flatten(fold$train, " "),
    " | test ", str_flatten(fold$test, " ")
  ))

# ---- clusters
measures <- birds |> select(-species)

groups <- Pipeline$new(list(
  scale  = StandardScaler$new(),
  kmeans = KMeans$new(3, n_init = 10, random_state = 42)
))
groups$fit(measures)

birds |>
  mutate(cluster = groups$predict(measures)) |>
  count(species, cluster)

# ==== Answers to the exercises ==============================================

# ---- answer_1
# A tree splits one column at a time, so the units do not matter.
split <- train_test_split(
  birds |> select(-species), birds |> pull(species),
  test_size = 0.25, random_state = 42
)
tree <- DecisionTreeClassifier$new(random_state = 42)
tree$fit(split$X_train, split$y_train)
tree$score(split$X_test, split$y_test)

tree$fit(Z_train, split$y_train)
tree$score(Z_test, split$y_test)

# ---- answer_2
split <- train_test_split(
  sexed |> select(-body_mass_g), sexed |> pull(body_mass_g),
  test_size = 0.25, random_state = 42
)
mass <- Pipeline$new(list(
  prep = ColumnTransformer$new(list(
    list("num", StandardScaler$new(), numbers),
    list("cat", OneHotEncoder$new(), labels)
  )),
  fit = Ridge$new()
))
mass_search <- GridSearchCV$new(
  mass, list(fit__alpha = 10^(-2:3)),
  cv = KFold$new(5, shuffle = TRUE, random_state = 42)
)
mass_search$fit(split$X_train, split$y_train)
mass_search$best_params_$fit__alpha
mass_search$best_score_ |> round(3)

# ---- answer_3
mass_screen <- LazyRegressor$new(random_state = 42)
mass_screen$fit(split$X_train, split$y_train)

leaderboard(mass_screen, n = 5) |>
  select(model, r2, rmse, near_best)

holdout_scores(mass_screen, split$X_test, split$y_test, n = 3)
