 <!-- badges: start -->
  [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
  [![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://www.tidyverse.org/lifecycle/#experimental)
  <!-- badges: end -->


# {bdgramR}
A collection of body diagram visualizations in R


<img src="man/images/bodygramRlogo.png" align="right" width="300" />
  
  
***
  
  
### 1) What is {bdgramR}?

An R package that provides raw **x,y** coordinates to draw human body diagrams in R. This type of visualizations are commonly used in Sport Science, Strength and Conditioning and other health related areas to report visual information about muscle / joint related metrics such as muscle soreness, muscle activation, strength, temperature, etc...

For more information on how body diagrams can be used in R please visit [this article](https://rpubs.com/Josedv82/body_diagrams_R) and this [github repo](https://github.com/josedv82/body_avatars_in_R) where I wrote about some ideas to add visualizations to reports and integrate with other packages for more functionality.

### 2) Installation

```r
# Not currently on CRAN. Install the development version from GitHub:
install.packages("remotes")
remotes::install_github("josedv82/bdgramR")
```

### 3) Usage

#### Colour a body by your own data with `plot_bdgram()`

Give it a data frame with one row per muscle and the column to colour by:

```r
library(bdgramR)
library(ggplot2)

soreness <- data.frame(
  Muscle = c("Biceps_Femoris", "Biceps_Femoris", "Rectus_Femoris", "Gluteus_Maximus"),
  Side   = c("Left", "Right", "Left", "Right"),
  score  = c(8, 3, 4, 5)
)

plot_bdgram(soreness, fill = score, by = c("Muscle", "Side"), model = "original_male") +
  scale_fill_gradient(low = "#fee8c8", high = "#b30000", limits = c(0, 10))
```

<img src="man/images/soreness.png" width="600" />

You can also match on `Group` for whole regions, or draw one side of the body with `view = "Posterior"`. Names that don't match the diagram give a warning. `vignette("soreness")` has a longer example (install with `build_vignettes = TRUE` to have it).

`Side` is the side of the person, not of the image: in a front view, their right is on the left of the image.

#### See the available diagrams with `glimpse_models()`

`model_types()` lists their names.

```r
glimpse_models(color = "brown", fill = "orange")
```

<img src="man/images/glimpse_output.png" width="800" />

#### Find the muscle names with `bdgram_muscles()`

```r
head(bdgram_muscles("original_male"), 3)

  Id      View       Part  Group          Muscle  Side
1  1 Posterior Lower_Body Calves          Soleus Right
2  2 Posterior Lower_Body Calves          Soleus  Left
3  3 Posterior Lower_Body Calves Gastroc_Lateral Right
```

#### Get the raw x/y coordinates with `bdgramr()` and draw them with `geom_bdgramr()`

```r
dat <- bdgramr("original_male")

ggplot(dat, aes(x, y, group = Id)) +
  geom_bdgramr(aes(fill = Muscle), color = "cyan") +
  ggtitle("bdgramR: original_male diagram")
```

<img src="man/images/Picture2.png" width="600" />

#### Updating from version 0.1.0

The dataset is now called `bdgram_data` and you no longer pass it to the functions. Some muscle names and left/right labels were corrected, so check [NEWS](NEWS.md) if your code uses them.

### 4) Acknowledgment

I'd like to credit two known sources of inspiration for some of the body diagrams in this package.

Two of the available body diagrams are inspired on [athleteSR](https://www.athletesr.com/) and [Thermohuman](https://thermohuman.com/) as  the body diagrams they use on their software are very well designed. In this case, I have named them after the actual software.

### 5) Future Development

{bdgramR} is a small package and likely not much more development needed besides adding some more body diagram types. However, the package is currently under development and I welcome any feedback to improve or issues you may come across when using it.

