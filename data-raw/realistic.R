# Draws the realistic_male and realistic_female diagrams.
#
# Half a body is described by hand-placed points: `x` is the distance from the
# midline and `y` goes down from the top of the head (0) to the soles (800).
# Curves are drawn through the points, each muscle takes the part of the body
# that is not already taken by the muscles listed before it, and the half is
# mirrored. The female body is the male one with other widths.
#
# Needs the polyclip package. Used by data-raw/bdgram_data.R.

pt <- function(...) {
  m <- matrix(c(...), ncol = 2, byrow = TRUE)
  list(x = m[, 1], y = m[, 2])
}

# Closed Catmull-Rom curve through the points
curve_through <- function(p, n = 8) {
  k <- length(p$x)
  at <- function(v, i) v[(i - 1) %% k + 1]
  t <- (seq_len(n) - 1) / n
  one <- function(v) {
    unlist(lapply(seq_len(k), function(i) {
      a <- at(v, i - 1); b <- at(v, i); c <- at(v, i + 1); d <- at(v, i + 2)
      0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t^2 +
               (3 * b - a - 3 * c + d) * t^3)
    }))
  }
  list(x = one(p$x), y = one(p$y))
}

# A tapered finger or toe
capsule <- function(x1, y1, x2, y2, r1, r2) {
  a <- atan2(y2 - y1, x2 - x1)
  s <- seq(pi / 2, 3 * pi / 2, length.out = 9)
  e <- seq(-pi / 2, pi / 2, length.out = 9)
  list(x = c(x1 + r1 * cos(a + s), x2 + r2 * cos(a + e)),
       y = c(y1 + r1 * sin(a + s), y2 + r2 * sin(a + e)))
}

# Outline of half a body ------------------------------------------------------

head_front <- pt(-20, 0,  0, 0,  20, 3,  33, 16,  38, 38,  42, 46,  42, 58,  37, 66,
                33, 80,  22, 95,  10, 102,  0, 103,  -20, 103)

# Seen from the back: no chin, and the hairline at the bottom
head_back <- pt(-20, 0,  0, 0,  20, 3,  33, 16,  38, 38,  42, 46,  42, 58,  37, 66,
                34, 78,  27, 88,  14, 92,  0, 93,  -20, 93)

trunk_half <- pt(-20, 84,  26, 84,  27, 104,  34, 118,  56, 131,  82, 140,  102, 150,
                 104, 180,  94, 208,  89, 240,  80, 278,  74, 308,  76, 338,  86, 372,
                 93, 410,  95, 450,  89, 508,  77, 556,  73, 585,  73, 608,  84, 645,
                 80, 688,  63, 732,  58, 756,  59, 772,  32, 772,  33, 752,  30, 715,
                 22, 670,  22, 635,  28, 606,  28, 585,  23, 556,  14, 500,  6, 445,
                 2, 414,  -20, 408)

foot_front <- pt(36, 752,  57, 752,  62, 768,  74, 786,  78, 797,  66, 803,  46, 804,
                 33, 800,  31, 784)
foot_back  <- pt(36, 752,  57, 752,  61, 772,  70, 790,  70, 800,  54, 804,  36, 803,
                 31, 794,  32, 774)

arm_half <- pt(78, 141,  100, 143,  121, 154,  134, 178,  139, 210,  145, 245,  148, 278,
               157, 304,  169, 332,  175, 365,  174, 398,  174, 412,  153, 416,  147, 392,
               133, 360,  120, 328,  114, 300,  106, 270,  98, 238,  91, 210,  86, 180)

# Palm and fingers. The thumb is on the outer side, as in the anatomical position.
palm <- pt(154, 408,  172, 405,  179, 420,  184, 440,  178, 452,  162, 454,  154, 440)
hand_parts <- list(
  capsule(160, 446, 161, 484, 4.8, 3.6),
  capsule(167, 448, 170, 493, 5, 3.8),
  capsule(174, 447, 179, 489, 5, 3.8),
  capsule(180, 443, 187, 478, 4.8, 3.6),
  capsule(174, 416, 195, 447, 6.5, 4)
)

# Muscles, in order of priority ----------------------------------------------
# `arm = TRUE` marks the shapes that move with the arm in the female body.

m <- function(muscle, points, arm = FALSE) list(muscle = muscle, points = points, arm = arm)

arm_ends <- list(
  m("Wrist", pt(145, 394, 180, 390, 181, 411, 147, 416), TRUE),
  m("Hand", pt(140, 405, 210, 395, 220, 510, 140, 510), TRUE)
)
leg_ends <- list(
  m("Ankle", pt(24, 746, 66, 746, 66, 770, 24, 770)),
  m("Foot", pt(20, 765, 90, 765, 90, 815, 20, 815))
)

front <- c(list(
  m("Head", head_front),
  m("Upper_Trapezius", pt(29, 108, 40, 118, 60, 127, 86, 136, 76, 146, 50, 142, 32, 132)),
  m("Neck", pt(-20, 84, 30, 84, 31, 112, 33, 134, 16, 146, -20, 148)),
  m("Deltoideus", pt(78, 136, 104, 136, 128, 152, 140, 188, 138, 222, 127, 244, 117, 226,
                     108, 198, 95, 170, 80, 152), TRUE),
  m("Pec_Major", pt(-20, 146, 16, 145, 46, 142, 78, 150, 96, 171, 104, 196, 97, 211,
                    76, 226, 46, 231, 16, 224, -20, 219)),
  m("Rectus_Abdominis", pt(-20, 226, 12, 227, 34, 233, 37, 246, 35, 259, 12, 260, -20, 260)),
  m("Rectus_Abdominis", pt(-20, 260, 12, 260, 35, 259, 37, 276, 35, 292, 12, 293, -20, 293)),
  m("Rectus_Abdominis", pt(-20, 293, 12, 293, 35, 292, 36, 310, 34, 327, 12, 328, -20, 328)),
  m("Rectus_Abdominis", pt(-20, 328, 12, 328, 34, 327, 32, 350, 23, 378, 9, 401, -20, 403)),
  m("Oblique", pt(34, 226, 72, 228, 104, 208, 100, 260, 90, 300, 90, 342, 66, 358, 44, 372,
                  28, 384, 33, 345, 38, 290)),
  m("Hip", pt(26, 386, 46, 372, 68, 358, 92, 344, 100, 385, 98, 416, 82, 424, 70, 402,
              50, 392)),
  m("Rectus_Femoris", pt(52, 392, 68, 402, 76, 432, 75, 480, 66, 528, 56, 556, 47, 536,
                         41, 490, 39, 440, 43, 408)),
  m("Vastus_Medialis", pt(36, 470, 42, 505, 49, 540, 52, 560, 42, 573, 28, 572, 14, 552,
                          16, 515, 26, 490)),
  m("Adductor_Longus", pt(-6, 398, 16, 392, 40, 396, 42, 430, 39, 468, 28, 490, 16, 520,
                          -4, 520, -6, 450)),
  m("Vastus_Lateralis", pt(74, 416, 104, 404, 106, 480, 92, 552, 76, 572, 60, 562, 70, 525,
                           78, 480)),
  m("Knee", pt(14, 562, 52, 556, 90, 560, 88, 612, 52, 618, 16, 612)),
  m("Gastroc_Medial", pt(14, 612, 32, 612, 37, 650, 36, 690, 30, 722, 14, 700)),
  m("Shin", pt(31, 610, 48, 614, 52, 640, 48, 690, 44, 730, 43, 752, 26, 752, 32, 715,
               38, 670)),
  m("Tibialis_Anterior", pt(48, 612, 63, 612, 69, 645, 65, 690, 55, 730, 50, 752, 42, 752,
                            46, 700, 52, 650)),
  m("Peroneus_Longus", pt(62, 608, 92, 606, 92, 700, 68, 752, 48, 752, 58, 722, 67, 680,
                          70, 645)),
  m("Biceps_Brachii", pt(100, 200, 116, 224, 130, 242, 138, 262, 138, 285, 130, 304,
                         116, 304, 100, 276, 92, 238, 88, 205), TRUE),
  m("Triceps_Brachii", pt(120, 205, 158, 200, 158, 288, 146, 290, 136, 292, 128, 250), TRUE),
  m("Brachioradialis", pt(138, 284, 156, 280, 180, 320, 190, 370, 180, 400, 164, 396,
                          156, 360, 145, 328, 132, 306), TRUE),
  m("Flexor_Digitorum", pt(100, 290, 136, 300, 160, 340, 168, 400, 138, 405, 104, 330), TRUE)
), leg_ends, arm_ends)

back <- c(list(
  m("Head", head_back),
  m("Neck", pt(-20, 80, 40, 80, 38, 104, 24, 113, 0, 116, -20, 116)),
  m("Trapezius", pt(-20, 112, 14, 112, 32, 104, 44, 120, 66, 132, 90, 139, 84, 152,
                    58, 158, 38, 172, 26, 206, 12, 244, 0, 272, -20, 290)),
  m("Deltoideus", pt(78, 136, 104, 136, 128, 152, 140, 188, 138, 220, 128, 236, 116, 220,
                     104, 194, 90, 172, 74, 156), TRUE),
  m("Infraspinatus", pt(42, 168, 60, 157, 82, 158, 100, 184, 106, 200, 90, 211, 62, 208,
                        38, 202, 32, 190)),
  m("Latissimus_Dorsi", pt(28, 200, 56, 209, 88, 214, 112, 206, 106, 244, 92, 278, 72, 300,
                           48, 316, 26, 336, 12, 330, 8, 290, 14, 245)),
  m("Erector_Spinae", pt(-20, 260, 4, 264, 14, 300, 24, 336, 28, 352, 14, 372, -20, 384)),
  m("Oblique", pt(48, 312, 74, 296, 100, 264, 100, 344, 74, 346, 48, 342, 30, 346, 28, 332)),
  m("Gluteus_Medius", pt(24, 350, 50, 340, 78, 342, 104, 340, 104, 384, 84, 378, 56, 368,
                         32, 364)),
  m("Gluteus_Maximus", pt(-20, 380, 10, 374, 32, 362, 58, 368, 84, 380, 104, 392, 102, 426,
                          80, 440, 44, 452, 14, 448, -20, 438)),
  m("Biceps_Femoris", pt(50, 446, 78, 438, 84, 480, 80, 530, 78, 575, 66, 582, 58, 555,
                         52, 505)),
  m("Semitendinosus", pt(30, 448, 50, 446, 53, 500, 50, 545, 40, 572, 34, 570, 36, 520,
                         32, 480)),
  m("Vastus_Lateralis", pt(78, 436, 110, 420, 108, 520, 92, 572, 77, 578, 80, 530, 85, 480)),
  m("Adductor_Longus", pt(-6, 440, 14, 446, 18, 475, 16, 512, 4, 510, -6, 480)),
  m("Semimembranosus", pt(12, 446, 32, 446, 34, 490, 37, 530, 35, 572, 26, 582, 12, 560,
                          14, 505)),
  m("Knee", pt(14, 560, 52, 552, 90, 562, 90, 604, 52, 610, 14, 604)),
  m("Gastroc_Medial", pt(12, 604, 34, 600, 51, 606, 52, 650, 49, 690, 40, 706, 28, 694,
                         14, 660)),
  m("Gastroc_Lateral", pt(52, 606, 70, 600, 94, 604, 92, 660, 72, 688, 60, 692, 52, 676,
                          53, 640)),
  m("Soleus", pt(14, 670, 94, 660, 90, 752, 14, 752)),
  m("Elbow", pt(114, 284, 131, 278, 146, 289, 148, 308, 133, 318, 117, 306), TRUE),
  m("Triceps_Brachii", pt(80, 200, 156, 200, 162, 296, 130, 300, 98, 300), TRUE),
  m("Extensor_Digitorum", pt(144, 280, 168, 290, 190, 350, 186, 398, 162, 402, 156, 360,
                             142, 326), TRUE),
  m("Flexor_Carpi", pt(98, 290, 136, 300, 158, 350, 168, 402, 136, 406, 102, 330), TRUE)
), leg_ends, arm_ends)

# Female widths ---------------------------------------------------------------

no_warp <- function(p, arm) p
female_warp <- function(p, arm) {
  if (arm) {
    # Thinner about the line of the arm, and closer to the body
    axis <- stats::approx(c(140, 210, 300, 400, 500), c(100, 114, 136, 162, 174), p$y, rule = 2)$y
    p$x <- axis + (p$x - axis) * 0.8 - 15
    return(p)
  }
  width <- stats::splinefun(
    c(-20, 0, 60, 100, 150, 210, 300, 345, 385, 430, 520, 600, 660, 750, 820),
    c(.92, .92, .9, .74, .84, .85, .83, .94, 1.05, 1.03, .96, .88, .88, .82, .84),
    method = "monoH.FC"
  )
  p$x <- p$x * width(p$y)
  p
}

# Build one view --------------------------------------------------------------

build_half <- function(muscles, head, foot, warp) {
  w <- function(p, arm = FALSE) warp(curve_through(p), arm)
  hand <- lapply(hand_parts, warp, arm = TRUE)
  arm <- polyclip::polyclip(list(w(arm_half, TRUE)), c(list(w(palm, TRUE)), hand),
                            "union", fillA = "nonzero", fillB = "nonzero")
  body <- polyclip::polyclip(list(w(trunk_half)), c(list(w(head), w(foot)), arm),
                             "union", fillA = "nonzero", fillB = "nonzero")
  # Keep to one side of the midline
  half <- list(x = c(0, 400, 400, 0), y = c(-50, -50, 900, 900))

  taken <- NULL
  out <- list()
  for (item in muscles) {
    whole <- item$muscle %in% c("Head", "Neck")
    shape <- polyclip::polyclip(list(w(item$points, item$arm)), body, "intersection",
                                fillA = "nonzero", fillB = "nonzero")
    shape <- polyclip::polyclip(shape, list(half), "intersection")
    if (length(taken)) shape <- polyclip::polyclip(shape, taken, "minus", fillB = "nonzero")
    taken <- if (length(taken)) polyclip::polyclip(taken, shape, "union", fillA = "nonzero",
                                                   fillB = "nonzero") else shape
    # Leave a gap around the shape, and round its corners
    if (whole) shape <- polyclip::polyclip(shape, lapply(shape, function(p) list(x = -p$x, y = p$y)),
                                           "union", fillA = "nonzero", fillB = "nonzero")
    if (whole) shape <- polyclip::polyoffset(polyclip::polyoffset(shape, 0.5), -0.5)
    shape <- polyclip::polyoffset(shape, -2.6, jointype = "round", arctol = 0.05)
    shape <- polyclip::polyoffset(shape, 1.5, jointype = "round", arctol = 0.05)
    area <- vapply(shape, function(p) abs(sum(p$x * c(p$y[-1], p$y[1]) - c(p$x[-1], p$x[1]) * p$y)) / 2, 0)
    if (!length(area)) stop("Nothing left of ", item$muscle)
    out[[length(out) + 1]] <- list(muscle = item$muscle, whole = whole,
                                   shape = shape[[which.max(area)]], lost = sum(area) - max(area))
  }
  out
}

draw_realistic <- function(model, warp) {
  rows <- list()
  id <- 0
  for (view in c("Anterior", "Posterior")) {
    parts <- if (view == "Anterior") build_half(front, head_front, foot_front, warp) else
      build_half(back, head_back, foot_back, warp)
    for (p in parts) {
      for (side in if (p$whole) "None" else c("Right", "Left")) {
        id <- id + 1
        # The person's right is on the left of the image from the front only
        flip <- (side == "Right") == (view == "Anterior")
        sign <- if (side != "None" && flip) -1 else 1
        rows[[id]] <- data.frame(Model = model, Id = id, View = view, Muscle = p$muscle,
                                 Side = side, x = sign * p$shape$x + (view == "Posterior") * 600,
                                 y = p$shape$y)
      }
    }
  }
  do.call(rbind, rows)
}

realistic <- rbind(draw_realistic("realistic_male", no_warp),
                   draw_realistic("realistic_female", female_warp))
