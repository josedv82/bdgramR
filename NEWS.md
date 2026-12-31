# bdgramR 0.3.0

* New diagrams `realistic_male` and `realistic_female`, drawn for this package.
  `realistic_male` is the default in `plot_bdgram()` and `bdgram_muscles()`.
* `plot_bdgram()` has a new look. Higher values are now darker (the most sore
  muscle used to be the lightest), and the front, back, left and right are
  marked. Use `orientation = FALSE` to leave out the marks.
* `plot_bdgram()` can draw one body per day, athlete or any other column with
  `facet`, write the values on the muscles with `values`, and set the ends of
  the colour scale with `limits`.
* New `plot_asymmetry()` shows the difference between the left and right sides.
* `glimpse_models()` has a cleaner look and thinner lines.
* The outlines of the original diagrams are smoother, except `futuristic_male`,
  which is angular on purpose. The back of the head in `thermohuman_female` was
  redrawn to match the front.
* All diagrams have the same space between their views, relative to their
  height. If your code uses fixed coordinates, such as for annotations, check
  their position.

# bdgramR 0.2.0

## New

* `plot_bdgram()` colours a diagram by your own data.
* `bdgram_muscles()` lists the muscles in a diagram.
* `bdgramr()` can keep only some views or sides, with `view` and `side`.
* A vignette, `vignette("soreness")`.

## Changes that can affect your code

* The dataset `data` is now called `bdgram_data`, and you no longer pass it to
  the functions. Calls such as `bdgramr(data = data, model = "original_male")`
  still work, with a warning. Code that uses the dataset directly must use the
  new name.
* An unknown model is now an error. It used to give an empty data frame.
* `glimpse_models()` and `geom_bdgramr()` keep the proportions of the body.
* `geom_bdgramr()` no longer replaces a y scale or theme already in the plot.
* `model_types()` returns a data frame, not a tibble, and doesn't print it twice.
* `Muscle` labels were corrected:

  | Before | Now |
  |---|---|
  | `Deltoids_Front`, `Deltoids_Back` | `Deltoideus` |
  | `Head_Front`, `Head_Back` | `Head` |
  | `Knee_Front`, `Knee_Back` | `Knee` |
  | `Elbow_front` | `Elbow` |
  | `Gluteus_Max` | `Gluteus_Maximus` |
  | `Gastroc_Lateralis`, `Gastroc_Medialis` | `Gastroc_Lateral`, `Gastroc_Medial` |
  | `Pectoral_Mayoris` | `Pec_Major` |
  | `Semitendinous` | `Semitendinosus` |
  | `Vastus_Laterakus` | `Vastus_Lateralis` |
  | `Left_x5F_Knee_x5F_Front` and similar (`multi_view_male`) | `Knee` (`Side` and `View` have the rest) |
  | `Left_x5F_Chest_x5F_Front` and its right side | `Pectoral` |

* `Group` labels are the same in every diagram. `Foream`, `Hamstring`,
  `Abdominal`, `Pectoralis`, `Lower Leg` and `Upper Back` are now `Forearm`,
  `Hamstrings`, `Abdominals`, `Pectoral`, `Lower_Leg` and `Upper_Back`. The
  groups `Back`, `Shoulder`, `Elbow` and `Intercostal` are now part of
  `Upper_Back` or `Lower_Back`, `Arm`, `Arm` and `Trunk`. In the thermohuman
  and `basic_female` diagrams, the abdominals and pectorals moved out of `Trunk`.
* `Part` is always `Upper_Body` or `Lower_Body`, and `Hip` is always
  `Lower_Body`.

## Fixes

* Left and right were swapped in `athletesr` (front ankles and feet, lower
  back) and one forearm of `multi_view_male` was on the wrong side.
* `original_male`: the right soleus and the right front of the neck were in the
  wrong view, and one point of the right oblique was labelled as a calf.
* `thermohuman_female`: the front of the right elbow was in the back view.
* `athletesr` shape 8 is `Pec_Major`, not `Deltoideus`, and `thermohuman_male`
  shape 72 is `Semimembranosus`, not `Semitendinosus`, like their mirror images.
* Four stray points with no `y` were removed from `futuristic_male`. The shapes
  look the same.
* The functions work with their default arguments.
* `geom_bdgramr()` understands `alpha` and `linewidth`.
* dplyr, tidyr and magrittr are no longer needed.

# bdgramR 0.1.0

* First version.
