# Check Inherits from S7 Class

Checks inherits from S7 class using

`inherits(x, "S7_object") && inherits(x, class)`

## Usage

``` r
chk_s7_class(x, class, x_name = NULL)

vld_s7_class(x, class)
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

## Details

All S7 objects inherit from the class `'S7_object'`, so
`chk_s7_class(x, "S7_object")` checks that `x` is an S7 object of any
class.

S7 is self-describing, so an S7 class generator (as returned by
[`S7::new_class()`](https://rconsortium.github.io/S7/reference/new_class.html))
is itself an S7 object, of class `'S7_class'`. It is not an object of
the class it generates.

`class` is a character vector of class names matching those in
`class(x)`. S7 qualifies class names with the package they are defined
in, so an S7 class defined in package `foo` is matched by
`'foo::ClassName'` and not by `'ClassName'`. S7 class objects are not
accepted as `class`.

## Functions

- `vld_s7_class()`: Validate Inherits from S7 Class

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

- `chk_s7_class()`:

  S7.

- [`chk_is()`](https://poissonconsulting.github.io/chk/dev/reference/chk_is.md)
  and
  [`chk_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_class.md):

  All.

## See also

[`inherits()`](https://rdrr.io/r/base/class.html)

For more details about the use of this function, please read the article
[`vignette("chk-families")`](https://poissonconsulting.github.io/chk/dev/articles/chk-families.md).

Other id_checkers:
[`chk_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_class.md),
[`chk_data()`](https://poissonconsulting.github.io/chk/dev/reference/chk_data.md),
[`chk_is()`](https://poissonconsulting.github.io/chk/dev/reference/chk_is.md),
[`chk_r6_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_r6_class.md),
[`chk_s3_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class.md),
[`chk_s3_class_strict()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s3_class_strict.md),
[`chk_s4_class()`](https://poissonconsulting.github.io/chk/dev/reference/chk_s4_class.md)

## Examples

``` r
# chk_s7_class
Foo <- S7::new_class("Foo", package = "mypkg")
chk_s7_class(Foo(), "mypkg::Foo")
try(chk_s7_class(1, "numeric"))
#> Error in eval(expr, envir) : 
#>   `1` must inherit from S7 class 'numeric', not S3 class 'numeric'.
# vld_s7_class
Foo <- S7::new_class("Foo", package = "mypkg")
vld_s7_class(Foo(), "mypkg::Foo")
#> [1] TRUE
vld_s7_class(1, "numeric")
#> [1] FALSE
```
