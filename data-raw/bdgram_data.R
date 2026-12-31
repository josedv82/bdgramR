# Builds data/bdgram_data.rda from the original export.
# Run from the package root: Rscript data-raw/bdgram_data.R
#
# Corrects the labels of the original diagrams, smooths their outlines, adds the
# realistic diagrams (realistic.R) and evens out the space between views.

env <- new.env()
load("data-raw/original_data.RData", envir = env)
raw <- env$data

models <- levels(raw$Model)
d <- raw
d[] <- lapply(d, function(col) if (is.factor(col)) as.character(col) else col)
# Four stray points; the shapes they trail are already complete
d <- d[!is.na(d$x) & !is.na(d$y), ]

is_shape <- function(model, ids) d$Model == model & d$Id %in% ids

# Shapes with the wrong label ------------------------------------------------

# The first point of three shapes had different labels to the other points.
# For shapes 1 (a calf in the back view) and 52 (the front of the neck), that
# first point was right and the rest were wrong.
d$View[is_shape("original_male", 1)] <- "Posterior"
d$View[is_shape("original_male", c(47, 52))] <- "Anterior"
d$Part[is_shape("original_male", 47)] <- "Upper_Body"
d$Muscle[is_shape("original_male", 47)] <- "Oblique"

# Left and right swapped. In a front view the person's right is on the left of
# the image; in a back view it is on the right.
swapped <- is_shape("athletesr", c(34:37, 54, 55))
d$Side[swapped] <- ifelse(d$Side[swapped] == "Left", "Right", "Left")
d$Side[is_shape("multi_view_male", 41)] <- "Left"

# The front of the right elbow was labelled as part of the back view.
d$View[is_shape("thermohuman_female", 85)] <- "Anterior"

# Muscles that disagreed with their mirror image.
d$Muscle[is_shape("athletesr", 8)] <- "Pec_Major"
d$Muscle[is_shape("thermohuman_male", 72)] <- "Semimembranosus"

# Outlines -------------------------------------------------------------------

source("data-raw/outlines.R")

# The back of this head was a rough hexagon, so use the front of it instead.
head_from <- d[is_shape("thermohuman_female", 38), ]
head_to <- d[is_shape("thermohuman_female", 84), ]
head_new <- head_to[rep(1, nrow(head_from)), ]
head_new$x <- mean(range(head_to$x)) - (head_from$x - mean(range(head_from$x)))
head_new$y <- head_from$y
d <- rbind(d[!is_shape("thermohuman_female", 84), ], head_new)

d <- by_shape(d, function(s) {
  switch(s$Model[1],
    futuristic_male = s, # angular on purpose
    thermohuman_female = smooth_shape(s, pixel = 2, times = 20),
    smooth_shape(s)
  )
})

source("data-raw/realistic.R")
realistic <- by_shape(realistic, simplify_shape, tolerance = 0.08)
realistic$Part <- realistic$Group <- NA_character_
d <- rbind(d, realistic[names(d)])
models <- c(models, unique(realistic$Model))

d <- space_views(d)
d$x <- round(d$x, 2)
d$y <- round(d$y, 2)

# Muscle names ---------------------------------------------------------------

# "Left_x5F_Upper_x5F_Back_x5F_Back" -> "Upper_Back". Side and View already
# hold the rest.
exported <- grepl("_x5F_", d$Muscle)
m <- gsub("_x5F_", "_", d$Muscle[exported])
m <- sub("^(Left|Right|Front|Back)_", "", m)
m <- ifelse(grepl("Head", m), "Head", sub("_(Left|Right|Front|Back)$", "", m))
d$Muscle[exported] <- m

rename <- c(
  Deltoids_Back     = "Deltoideus",
  Deltoids_Front    = "Deltoideus",
  Head_Back         = "Head",
  Head_Front        = "Head",
  Knee_Back         = "Knee",
  Knee_Front        = "Knee",
  Elbow_front       = "Elbow",
  Gluteus_Max       = "Gluteus_Maximus",
  Gastroc_Lateralis = "Gastroc_Lateral",
  Gastroc_Medialis  = "Gastroc_Medial",
  Pectoral_Mayoris  = "Pec_Major",
  Chest             = "Pectoral",
  Semitendinous     = "Semitendinosus",
  Vastus_Laterakus  = "Vastus_Lateralis"
)
hit <- d$Muscle %in% names(rename)
d$Muscle[hit] <- rename[d$Muscle[hit]]

# Group and Part -------------------------------------------------------------

# Every muscle belongs to one group, and every group to one part of the body,
# whatever the model.
groups <- list(
  Head        = "Head",
  Neck        = c("Neck", "Clavicle"),
  Pectoral    = c("Pec_Major", "Pectoral"),
  Arm         = c("Deltoideus", "Shoulder", "Biceps_Brachii",
                  "Biceps_Brachii_Long_Head", "Biceps_Brachii_Short_Head",
                  "Triceps_Brachii", "Triceps_Lateral", "Triceps_Medial",
                  "Arm", "Elbow"),
  Forearm     = c("Forearm", "Brachioradialis", "Extensor_Digitorum",
                  "Flexor_Digitorum", "Flexor_Carpi", "Wrist"),
  Hand        = "Hand",
  Trunk       = "Intercostal",
  Abdominals  = c("Abdominal", "Oblique", "Rectus_Abdominis"),
  Upper_Back  = c("Upper_Back", "Upper_Trapezius", "Trapezius",
                  "Infraspinatus", "Latissimus_Dorsi"),
  Lower_Back  = c("Lower_Back", "Erector_Spinae"),
  Hip         = c("Hip", "Hip_External"),
  Gluteus     = c("Gluteus_Maximus", "Gluteus_Medius"),
  Groin       = "Adductor_Longus",
  Quadriceps  = c("Quadriceps", "Rectus_Femoris", "Vastus_Lateralis",
                  "Vastus_Medialis"),
  Hamstrings  = c("Hamstring", "Biceps_Femoris", "Semitendinosus",
                  "Semimembranosus"),
  Knee        = "Knee",
  Lower_Leg   = c("Shin", "Tibialis_Anterior", "Peroneus_Longus"),
  Calves      = c("Calf", "Gastroc", "Gastroc_Lateral", "Gastroc_Medial",
                  "Soleus"),
  Foot        = c("Ankle", "Foot")
)
lower <- c("Hip", "Gluteus", "Groin", "Quadriceps", "Hamstrings", "Knee",
           "Lower_Leg", "Calves", "Foot")
group_of <- stats::setNames(rep(names(groups), lengths(groups)), unlist(groups))

unknown <- setdiff(d$Muscle, names(group_of))
if (length(unknown)) stop("No group for: ", paste(unknown, collapse = ", "))
d$Group <- unname(group_of[d$Muscle])
d$Part <- ifelse(d$Group %in% lower, "Lower_Body", "Upper_Body")

# Save -----------------------------------------------------------------------

d$Id     <- as.integer(d$Id)
d$Model  <- factor(d$Model, models)
d$View   <- factor(d$View, c("Anterior", "Posterior", "Left", "Right"))
d$Part   <- factor(d$Part, c("Upper_Body", "Lower_Body"))
d$Group  <- factor(d$Group, names(groups))
d$Muscle <- factor(d$Muscle, names(group_of))
d$Side   <- factor(d$Side, c("Left", "None", "Right"))
rownames(d) <- NULL

bdgram_data <- d
save(bdgram_data, file = "data/bdgram_data.rda", compress = "xz", version = 2)
