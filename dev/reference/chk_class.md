# Check Type

Checks inherits from class using

`inherits(x, class)`

## Usage

``` r
chk_class(x, class, x_name = NULL)

vld_class(x, class)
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

- `vld_class()`: Validate Inherits from Class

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

- [`chk_s4_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s4_class.md):

  S4 (and therefore R5).

- [`chk_r6_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_r6_class.md):

  R6.

- [`chk_s7_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s7_class.md):

  S7.

- [`chk_is()`](https://poissonconsulting.github.io/chk/dev/reference/chk_is.md)
  and `chk_class()`:

  All.

## See also

[`inherits()`](https://rdrr.io/r/base/class.html)

For more details about the use of this function, please read the article
[`vignette("chk-families")`](https://poissonconsulting.github.io/chk/dev/articles/chk-families.md).

Other id_checkers:
[`chk_data()`](https://poissonconsulting.github.io/chk/dev/reference/chk_data.md),
[`chk_is()`](https://poissonconsulting.github.io/chk/dev/reference/chk_is.md),
[`chk_r6_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_r6_class.md),
[`chk_s3_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class.md),
[`chk_s3_class_strict()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class_strict.md),
[`chk_s4_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s4_class.md),
[`chk_s7_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s7_class.md)

## Examples

``` r
# chk_class
chk_class(1, "numeric")
try(chk_class(getClass("MethodDefinition"), "classRepresentation"))
# vld_class
vld_class(numeric(0), "numeric")
#> [1] TRUE
vld_class(getClass("MethodDefinition"), "classRepresentation")
#> [1] TRUE
```
