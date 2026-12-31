# Draws the images of the README into man/images.
# Run from the package root with the package installed.
#
# The examples are run from the README itself, so that the images are what the
# code there draws. Only the banner has its own code.

library(bdgramR)
library(ggplot2)

# Banner ----------------------------------------------------------------------

background <- "#101826"
heat <- c("#2c3a58", "#74406f", "#cf4a5c", "#fb8b45", "#ffe08a")

# Made-up numbers from 0 to 10
load_male <- c(
  Deltoideus = 6, Pec_Major = 8, Rectus_Abdominis = 5, Oblique = 3, Biceps_Brachii = 7,
  Triceps_Brachii = 8, Brachioradialis = 4, Flexor_Digitorum = 3, Extensor_Digitorum = 3,
  Flexor_Carpi = 2, Trapezius = 6, Upper_Trapezius = 5, Infraspinatus = 7,
  Latissimus_Dorsi = 9, Erector_Spinae = 6, Gluteus_Maximus = 5, Gluteus_Medius = 3,
  Hip = 2, Rectus_Femoris = 4, Vastus_Lateralis = 3, Vastus_Medialis = 5,
  Adductor_Longus = 2, Biceps_Femoris = 4, Semitendinosus = 3, Semimembranosus = 2,
  Gastroc_Medial = 3, Gastroc_Lateral = 4, Soleus = 2, Tibialis_Anterior = 2, Shin = 1,
  Peroneus_Longus = 1
)
load_female <- c(
  Deltoideus = 3, Pec_Major = 2, Rectus_Abdominis = 6, Oblique = 5, Biceps_Brachii = 2,
  Triceps_Brachii = 2, Brachioradialis = 1, Flexor_Digitorum = 1, Extensor_Digitorum = 1,
  Flexor_Carpi = 1, Trapezius = 2, Upper_Trapezius = 2, Infraspinatus = 2,
  Latissimus_Dorsi = 3, Erector_Spinae = 6, Gluteus_Maximus = 9, Gluteus_Medius = 7,
  Hip = 5, Rectus_Femoris = 9, Vastus_Lateralis = 7, Vastus_Medialis = 8,
  Adductor_Longus = 5, Biceps_Femoris = 8, Semitendinosus = 7, Semimembranosus = 6,
  Gastroc_Medial = 7, Gastroc_Lateral = 6, Soleus = 5, Tibialis_Anterior = 4, Shin = 2,
  Peroneus_Longus = 3
)

male <- bdgramr("realistic_male")
male$load <- load_male[as.character(male$Muscle)]
female <- bdgramr("realistic_female")
female$load <- load_female[as.character(female$Muscle)]
female$x <- female$x + max(male$x) + 110
female$Id <- female$Id + max(male$Id)
bodies <- rbind(male, female)
bodies$x <- bodies$x + 980

banner <- ggplot(bodies, aes(x, y, group = Id, fill = load)) +
  geom_bdgramr(colour = background, linewidth = 0.25) +
  scale_fill_gradientn(colours = heat, na.value = "#222f47", guide = "none") +
  annotate("text", x = 0, y = 265, label = "bdgramR", hjust = 0, size = 17,
           fontface = "bold", colour = "white") +
  annotate("text", x = 6, y = 440, hjust = 0, size = 6, colour = "#c3cede", lineheight = 1.15,
           label = "Human body diagrams\nfor R and ggplot2") +
  annotate("tile", x = 6 + (seq_len(60) - 0.5) * 6, y = 565, width = 6.3, height = 16,
           fill = grDevices::colorRampPalette(heat)(60)) +
  coord_fixed(xlim = c(-60, max(bodies$x) + 60), ylim = c(870, -70), expand = FALSE) +
  theme(plot.background = element_rect(fill = background, colour = NA),
        plot.margin = margin(0, 0, 0, 0))
ggsave("man/images/banner.png", banner, width = 12,
       height = 12 * 940 / (max(bodies$x) + 120), dpi = 200, bg = background)

# Examples --------------------------------------------------------------------

lines <- readLines("README.md")
fence <- grepl("^```", lines)
code <- lines[cumsum(fence) %% 2 == 1 & !fence & !grepl("remotes", lines)]

env <- new.env(parent = globalenv())
plots <- list()
for (expr in as.list(parse(text = code))) {
  result <- withVisible(eval(expr, env))
  if (result$visible && inherits(result$value, "ggplot")) plots <- c(plots, list(result$value))
}

sizes <- list(
  soreness = c(6.8, 5), days = c(8, 4), asymmetry = c(7, 5), models = c(9, 5.4),
  groups = c(7.2, 5)
)
stopifnot(length(plots) == length(sizes))
for (i in seq_along(sizes)) {
  ggsave(file.path("man/images", paste0(names(sizes)[i], ".png")), plots[[i]],
         width = sizes[[i]][1], height = sizes[[i]][2], dpi = 200, bg = "white")
}
