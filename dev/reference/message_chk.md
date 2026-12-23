# Construct Tidyverse Style Message

If `tidy = TRUE` constructs a tidyverse style message by

## Usage

``` r
message_chk(..., n = NULL, tidy = TRUE)
```

## Arguments

- ...:

  Multiple objects that are converted to a string using
  `paste0(..., collapse = '')`.

- n:

  The number to use as n when converting the `sprintf`-like types
  described in `message_chk()`, or `NULL` to leave them as is.

- tidy:

  A flag specifying whether capitalize the first character and add a
  missing period.

## Value

A string of the message.

## Details

- Capitalizing the first character if possible.

- Adding a trailing . if missing.

Also if `n != NULL` replaces the recognized `sprintf`-like types.

## `sprintf`-like types

The following recognized `sprintf`-like types can be used in a message:

- `n`:

  The value of n.

- `s`:

  ” if n == 1 otherwise 's'

- `es`:

  ” if n == 1 otherwise 'es'

- `r`:

  'is' if n == 1 otherwise 'are'

- `ies`:

  'y' if n == 1 otherwise 'ies'

- `y`:

  'y' if n == 1 otherwise 'ie'. Soft-deprecated for `ies`.
  **\[deprecated\]**

- `%`:

  A literal '%'.

A single `n` applies to every type in the message.

The types are replaced in a single left to right pass and a replacement
is never rescanned, so

- `%%` gives a literal '%' that cannot start another type: `%%s` gives
  '%s'.

- A '%' that does not start a recognized type is left as is.

## Examples

``` r
# the types are only replaced if n is supplied
message_chk("there %r %n", " problem director%ies")
#> [1] "There %r %n problem director%ies."
message_chk("there %r %n", " problem director%ies", n = 1)
#> [1] "There is 1 problem directory."
message_chk("There %r %n", " problem director%ies.", n = 3)
#> [1] "There are 3 problem directories."
message_chk("there %r %n problem value%s", n = 1)
#> [1] "There is 1 problem value."
message_chk("there %r %n problem value%s", n = 3)
#> [1] "There are 3 problem values."
message_chk("there %r %n problem class%es", n = 1)
#> [1] "There is 1 problem class."
message_chk("there %r %n problem class%es", n = 3)
#> [1] "There are 3 problem classes."
# %% gives a literal % which does not start another type
message_chk("%n%% of value%s", n = 2)
#> [1] "2% of values."
message_chk("use %%s to pluralize %n value%s", n = 2)
#> [1] "Use %s to pluralize 2 values."
# a % that does not start a recognized type is left as is
message_chk("%n value%s must be > 50%", n = 2)
#> [1] "2 values must be > 50%."
# tidy = FALSE leaves the capitalization and punctuation as is
message_chk("there %r %n problem value%s", n = 2, tidy = FALSE)
#> [1] "there are 2 problem values"
```
