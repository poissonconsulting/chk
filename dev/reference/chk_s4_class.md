# Check Inherits from S4 Class

Checks inherits from S4 class using

`isS4(x) && methods::is(x, class)`

## Usage

``` r
chk_s4_class(x, class, x_name = NULL)

vld_s4_class(x, class)
```

## Arguments

- x:

  The object to check.

- class:

  A character vector specifying the possible class values.

- x_name:

  A string of the name of object x or NULL.

## Value

The `chk_` function throws an informative error if the test fails or
returns the original object if successful so it can used in pipes.

The `vld_` function returns a flag indicating whether the test was met.

## Functions

- `vld_s4_class()`: Validate Inherits from S4 Class

## Class systems

The class checkers assign each object to a single class system as
follows.

- S4:

  Objects for which [`isS4()`](https://rdrr.io/r/base/isS4.html) is
  `TRUE`. This includes R5 (reference class) objects.

- R6:

  Objects which inherit from the class `'R6'`.

- S7:

  Objects which inherit from the class `'S7_object'`.

- S3:

  All other objects. This includes [base
  objects](https://adv-r.hadley.nz/base-types.html), such as a numeric
  vector, which have no class attribute.

Each class checker accepts objects from the following class systems.

- [`chk_s3_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class.md):

  S3 and S7 (and therefore base objects).

- [`chk_s3_class_strict()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class_strict.md):

  S3 objects with a class attribute (not base objects).

- `chk_s4_class()`:

  S4 (and therefore R5).

- [`chk_r6_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_r6_class.md):

  R6.

- [`chk_s7_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s7_class.md):

  S7.

- [`chk_is()`](https://poissonconsulting.github.io/chk/dev/reference/chk_is.md)
  and
  [`chk_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_class.md):

  All.

## See also

[`methods::is()`](https://rdrr.io/r/methods/is.html)

For more details about the use of this function, please read the article
[`vignette("chk-families")`](https://poissonconsulting.github.io/chk/dev/articles/chk-families.md).

Other id_checkers:
[`chk_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_class.md),
[`chk_data()`](https://poissonconsulting.github.io/chk/dev/reference/chk_data.md),
[`chk_is()`](https://poissonconsulting.github.io/chk/dev/reference/chk_is.md),
[`chk_r6_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_r6_class.md),
[`chk_s3_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class.md),
[`chk_s3_class_strict()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class_strict.md),
[`chk_s7_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s7_class.md)

## Examples

``` r
# chk_s4_class
try(chk_s4_class(1, "numeric"))
#> Error in eval(expr, envir) : 
#>   `1` must inherit from S4 class 'numeric', not S3 class 'numeric'.
chk_s4_class(getClass("MethodDefinition"), "classRepresentation")
# vld_s4_class
vld_s4_class(numeric(0), "numeric")
#> [1] FALSE
vld_s4_class(getClass("MethodDefinition"), "classRepresentation")
#> [1] TRUE
```
