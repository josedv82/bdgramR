<!-- badges: start -->
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://www.tidyverse.org/lifecycle/#experimental)
<!-- badges: end -->

# {bdgramR}

![Four human bodies on a dark background, front and back, with each muscle coloured from dark blue to bright yellow](man/images/banner.png)

Draw human body diagrams in R and colour them with your own data.

<img src="man/images/bodygramRlogo.png" align="right" width="150" alt="bdgramR logo" />

If you work in sport science, strength and conditioning or anything close to it, you've seen these: a body outline with the sore hamstring in red. {bdgramR} gives you eleven of them as x/y coordinates, plus a few functions to plot them with ggplot2. I've used soreness in the examples below, but strength, muscle activation or temperature work the same way.

I wrote more about using body diagrams in reports in [this article](https://rpubs.com/Josedv82/body_diagrams_R) and [this repo](https://github.com/josedv82/body_avatars_in_R).

## Installation

{bdgramR} isn't on CRAN. Install it from GitHub:

```r
install.packages("remotes")
remotes::install_github("josedv82/bdgramR")
```

## Colour a body with your data

You need a data frame with a muscle in each row and a number to colour by. These scores are made up:

```r
library(bdgramR)
library(ggplot2)

soreness <- data.frame(
  Muscle = rep(c("Biceps_Femoris", "Gluteus_Maximus", "Rectus_Femoris",
                 "Gastroc_Lateral", "Erector_Spinae", "Deltoideus"), each = 2),
  Side   = c("Left", "Right"),
  score  = c(9, 5, 6, 3, 7, 4, 3, 6, 4, 4, 1, 2)
)

plot_bdgram(soreness, fill = score, by = c("Muscle", "Side"),
            limits = c(0, 10), values = TRUE) +
  labs(title = "Soreness the day after a match", fill = "Soreness")
```

<img src="man/images/soreness.png" width="800" alt="Front and back of a body with the sorest muscles in dark blue and the score written on each" />

You get a ggplot back, so add whatever scales, titles or themes you like. A few things to know:

- Left and right belong to the person in the drawing. In a front view, their right is on your left.
- Misspell a muscle and you get a warning with the name that didn't match.
- If you record whole regions such as `Hamstrings`, use `by = "Group"`.
- `view = "Posterior"` draws the back only.

### Compare days or athletes

Pass the column with the day or the athlete as `facet`. The bodies share one colour scale.

```r
days <- data.frame(day = rep(paste("Day", 1:4), each = nrow(soreness)), soreness)
days$score <- round(days$score * rep(c(1, 0.8, 0.5, 0.2), each = nrow(soreness)))

plot_bdgram(days, fill = score, by = c("Muscle", "Side"), facet = day, ncol = 4,
            model = "realistic_female", view = "Posterior") +
  scale_fill_gradientn(colours = c("#fde3cf", "#f2694e", "#7a1022"), limits = c(0, 10)) +
  labs(fill = "Soreness")
```

<img src="man/images/days.png" width="800" alt="The back of the same body on four days, fading from dark red to pale as soreness drops" />

### Compare left and right

`plot_asymmetry()` colours the stronger side and leaves small differences grey. You choose what counts as small:

```r
strength <- data.frame(
  Muscle  = rep(c("Biceps_Femoris", "Rectus_Femoris", "Gastroc_Lateral", "Gluteus_Maximus",
                  "Pec_Major", "Deltoideus"), each = 2),
  Side    = c("Left", "Right"),
  newtons = c(310, 370, 520, 505, 240, 190, 610, 540, 420, 415, 180, 230)
)

plot_asymmetry(strength, newtons, threshold = 10, values = TRUE) +
  labs(title = "Strength: which side is higher?")
```

<img src="man/images/asymmetry.png" width="800" alt="Front and back of a body with muscles that are stronger on the left in red and on the right in blue, with the percentage" />

It works in percent. For ratings such as soreness, use `type = "difference"`.

There's a longer example in `vignette("soreness")`. To get it, add `build_vignettes = TRUE` when you install.

## Pick a diagram

```r
glimpse_models()
```

<img src="man/images/models.png" width="800" alt="The eleven diagrams side by side with their names" />

The label above each body is the name to pass as `model`. `model_types()` returns the same names as a data frame.

## Look up muscle names

The diagrams don't all have the same detail. `basic_male` has one `Quadriceps` where `original_male` splits it into three muscles, so check the names before you prepare your data:

```r
head(bdgram_muscles("original_male"), 3)

#>   Id      View       Part  Group          Muscle  Side
#> 1  1 Posterior Lower_Body Calves          Soleus Right
#> 2  2 Posterior Lower_Body Calves          Soleus  Left
#> 3  3 Posterior Lower_Body Calves Gastroc_Lateral Right
```

## Build the plot yourself

`bdgramr()` returns the raw coordinates and `geom_bdgramr()` draws them. Keep `group = Id`, or ggplot joins the whole body into one messy shape.

```r
dat <- bdgramr("original_male")

ggplot(dat, aes(x, y, group = Id)) +
  geom_bdgramr(aes(fill = Group), color = "white") +
  scale_fill_viridis_d(option = "mako", begin = 0.2, end = 0.9)
```

<img src="man/images/groups.png" width="800" alt="Front and back of a body with a colour for each muscle group" />

## Coming from version 0.1.0?

The dataset is now `bdgram_data`, and you can drop `data = data` from your calls. The outlines are smoother and the front and back are spaced evenly, so fixed positions for annotations may have moved. I also fixed some muscle names and a few shapes that had left and right swapped. If your code filters on those labels, read the [NEWS](NEWS.md) first.

## Credits

`realistic_male` and `realistic_female` were drawn for this package, as code: see [`data-raw/realistic.R`](data-raw/realistic.R).

The `athletesr` and `thermohuman` diagrams are inspired by the ones in [AthleteSR](https://www.athletesr.com/) and [ThermoHuman](https://thermohuman.com/). Both are very well designed, so I named mine after them.

## What's next

More diagrams, probably. The package is small and I don't expect it to grow much beyond that. If something breaks or you have an idea, [open an issue](https://github.com/josedv82/bdgramR/issues).
